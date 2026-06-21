"""
information_fetch_sql_server.py
Extract all migration-relevant artefacts from a SQL Server database.

Usage:
    python tools/information_fetch_sql_server.py \
        --config src_connection.txt \
        --output artifacts/source_inventory/

Writes one JSON file per artefact type into --output directory:
    tables.json, views.json, stored_procedures.json, functions.json,
    schemas.json, synonyms.json, sequences.json, indexes.json
"""

import argparse
import json
import sys
from pathlib import Path
from datetime import datetime


# ---------------------------------------------------------------------------
# SQL queries
# ---------------------------------------------------------------------------

QUERIES = {
    "schemas": """
        SELECT
            s.schema_id,
            s.name AS schema_name,
            p.name AS owner
        FROM sys.schemas s
        JOIN sys.database_principals p ON s.principal_id = p.principal_id
        ORDER BY s.name
    """,

    "tables": """
        SELECT
            t.object_id,
            s.name AS schema_name,
            t.name AS table_name,
            t.create_date,
            t.modify_date,
            (SELECT COUNT(*) FROM sys.columns c WHERE c.object_id = t.object_id) AS column_count,
            (SELECT COUNT(*) FROM sys.indexes i
             WHERE i.object_id = t.object_id AND i.is_primary_key = 1) AS has_pk
        FROM sys.tables t
        JOIN sys.schemas s ON t.schema_id = s.schema_id
        ORDER BY s.name, t.name
    """,

    "table_columns": """
        SELECT
            s.name AS schema_name,
            t.name AS table_name,
            c.column_id,
            c.name AS column_name,
            tp.name AS data_type,
            c.max_length,
            c.precision,
            c.scale,
            c.is_nullable,
            c.is_identity,
            OBJECT_DEFINITION(c.default_object_id) AS default_value
        FROM sys.columns c
        JOIN sys.tables t ON c.object_id = t.object_id
        JOIN sys.schemas s ON t.schema_id = s.schema_id
        JOIN sys.types tp ON c.user_type_id = tp.user_type_id
        ORDER BY s.name, t.name, c.column_id
    """,

    "views": """
        SELECT
            v.object_id,
            s.name AS schema_name,
            v.name AS view_name,
            v.create_date,
            v.modify_date,
            m.definition AS view_definition
        FROM sys.views v
        JOIN sys.schemas s ON v.schema_id = s.schema_id
        JOIN sys.sql_modules m ON v.object_id = m.object_id
        ORDER BY s.name, v.name
    """,

    "stored_procedures": """
        SELECT
            p.object_id,
            s.name AS schema_name,
            p.name AS procedure_name,
            p.create_date,
            p.modify_date,
            m.definition AS procedure_definition,
            (SELECT COUNT(*) FROM sys.parameters pm WHERE pm.object_id = p.object_id) AS param_count
        FROM sys.procedures p
        JOIN sys.schemas s ON p.schema_id = s.schema_id
        JOIN sys.sql_modules m ON p.object_id = m.object_id
        WHERE p.is_ms_shipped = 0
        ORDER BY s.name, p.name
    """,

    "functions": """
        SELECT
            o.object_id,
            s.name AS schema_name,
            o.name AS function_name,
            o.type_desc AS function_type,
            o.create_date,
            o.modify_date,
            m.definition AS function_definition
        FROM sys.objects o
        JOIN sys.schemas s ON o.schema_id = s.schema_id
        JOIN sys.sql_modules m ON o.object_id = m.object_id
        WHERE o.type IN ('FN', 'IF', 'TF')
          AND o.is_ms_shipped = 0
        ORDER BY s.name, o.name
    """,

    "synonyms": """
        SELECT
            s2.name AS schema_name,
            sy.name AS synonym_name,
            sy.base_object_name,
            sy.create_date,
            sy.modify_date
        FROM sys.synonyms sy
        JOIN sys.schemas s2 ON sy.schema_id = s2.schema_id
        ORDER BY s2.name, sy.name
    """,

    "sequences": """
        SELECT
            s.name AS schema_name,
            sq.name AS sequence_name,
            CONVERT(nvarchar(128), tp.name) AS data_type,
            CONVERT(nvarchar(100), sq.start_value) AS start_value,
            CONVERT(nvarchar(100), sq.increment) AS increment,
            CONVERT(nvarchar(100), sq.minimum_value) AS minimum_value,
            CONVERT(nvarchar(100), sq.maximum_value) AS maximum_value,
            CONVERT(nvarchar(10), sq.is_cycling) AS is_cycling,
            CONVERT(nvarchar(100), sq.current_value) AS current_value
        FROM sys.sequences sq
        JOIN sys.schemas s ON sq.schema_id = s.schema_id
        JOIN sys.types tp ON sq.user_type_id = tp.user_type_id
        ORDER BY s.name, sq.name
    """,

    "indexes": """
        SELECT
            s.name AS schema_name,
            t.name AS table_name,
            i.name AS index_name,
            i.type_desc AS index_type,
            i.is_unique,
            i.is_primary_key,
            i.is_unique_constraint,
            STRING_AGG(c.name, ', ') WITHIN GROUP (ORDER BY ic.key_ordinal) AS key_columns
        FROM sys.indexes i
        JOIN sys.tables t ON i.object_id = t.object_id
        JOIN sys.schemas s ON t.schema_id = s.schema_id
        JOIN sys.index_columns ic ON i.object_id = ic.object_id
            AND i.index_id = ic.index_id
            AND ic.is_included_column = 0
        JOIN sys.columns c ON ic.object_id = c.object_id
            AND ic.column_id = c.column_id
        GROUP BY s.name, t.name, i.name, i.type_desc,
                 i.is_unique, i.is_primary_key, i.is_unique_constraint
        ORDER BY s.name, t.name, i.name
    """,
}


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def read_config(path: str) -> dict:
    cfg = {}
    for line in Path(path).read_text().splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        if "=" in line:
            key, _, val = line.partition("=")
            cfg[key.strip()] = val.split("#")[0].strip()
    return cfg


def rows_to_dicts(cursor) -> list[dict]:
    cols = [d[0] for d in cursor.description]
    results = []
    for row in cursor.fetchall():
        record = {}
        for col, val in zip(cols, row):
            if hasattr(val, "isoformat"):
                record[col] = val.isoformat()
            else:
                record[col] = val
        results.append(record)
    return results


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--config", required=True)
    parser.add_argument("--output", required=True)
    args = parser.parse_args()

    output_dir = Path(args.output)
    output_dir.mkdir(parents=True, exist_ok=True)

    cfg = read_config(args.config)

    try:
        import pyodbc  # type: ignore
    except ImportError:
        print("ERROR: pyodbc not installed. Run: pip install pyodbc", file=sys.stderr)
        sys.exit(1)

    conn_str = (
        f"DRIVER={{{cfg.get('driver', 'ODBC Driver 18 for SQL Server')}}};"
        f"SERVER={cfg['server']},{cfg.get('port', 1433)};"
        f"DATABASE={cfg['database']};"
        f"UID={cfg['username']};"
        f"PWD={cfg['password']};"
        "TrustServerCertificate=yes;"
    )

    print(f"[{datetime.utcnow().isoformat()}] Connecting to SQL Server...")
    try:
        conn = pyodbc.connect(conn_str, timeout=30)
    except Exception as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        sys.exit(1)

    summary = {}
    for artefact, query in QUERIES.items():
        print(f"  Fetching {artefact}...", end=" ", flush=True)
        try:
            cursor = conn.cursor()
            cursor.execute(query)
            data = rows_to_dicts(cursor)
            out_path = output_dir / f"{artefact}.json"
            out_path.write_text(json.dumps(data, indent=2, default=str))
            summary[artefact] = len(data)
            print(f"{len(data)} records -> {out_path}")
        except Exception as exc:
            print(f"WARN: {exc}", file=sys.stderr)
            summary[artefact] = f"ERROR: {exc}"

    conn.close()

    # Write manifest
    manifest = {
        "extracted_at": datetime.utcnow().isoformat(),
        "source": cfg.get("server"),
        "database": cfg.get("database"),
        "artefacts": summary,
    }
    manifest_path = output_dir / "manifest.json"
    manifest_path.write_text(json.dumps(manifest, indent=2))
    print(f"\n[{datetime.utcnow().isoformat()}] Extraction complete. Manifest: {manifest_path}")
    print(json.dumps(manifest, indent=2))


if __name__ == "__main__":
    main()