"""
check_role_permissions.py
Verify the SQL Server login defined in src_connection.txt has all grants needed
to extract migration metadata.

Usage:
    python tools/check_role_permissions.py --config src_connection.txt

Output:  JSON array of {"check": str, "passed": bool, "detail": str}
Exit 0 = all passed, Exit 1 = one or more failed.
"""

import argparse
import json
import sys
from pathlib import Path


PERMISSION_CHECKS = [
    {
        "name": "VIEW_DATABASE_STATE",
        "sql": "SELECT HAS_PERMS_BY_NAME(NULL, 'DATABASE', 'VIEW DATABASE STATE')",
        "description": "Required to read DMVs (sys.dm_exec_*)"
    },
    {
        "name": "SELECT on INFORMATION_SCHEMA",
        "sql": ("SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES "
                "WHERE TABLE_TYPE = 'BASE TABLE'"),
        "description": "Required to enumerate tables"
    },
    {
        "name": "SELECT on sys.objects",
        "sql": "SELECT COUNT(*) FROM sys.objects WHERE type IN ('P','FN','IF','TF','V','U')",
        "description": "Required to enumerate SPs, functions, views"
    },
    {
        "name": "SELECT on sys.sql_modules",
        "sql": "SELECT COUNT(*) FROM sys.sql_modules",
        "description": "Required to read SP / function source code"
    },
    {
        "name": "SELECT on sys.indexes",
        "sql": "SELECT COUNT(*) FROM sys.indexes",
        "description": "Required to enumerate indexes"
    },
    {
        "name": "SELECT on sys.synonyms",
        "sql": "SELECT COUNT(*) FROM sys.synonyms",
        "description": "Required to enumerate synonyms"
    },
    {
        "name": "SELECT on sys.sequences",
        "sql": "SELECT COUNT(*) FROM sys.sequences",
        "description": "Required to enumerate sequences"
    },
    {
        "name": "SELECT on sys.columns",
        "sql": "SELECT COUNT(*) FROM sys.columns",
        "description": "Required for column-level metadata"
    },
]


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


def run_checks(cfg: dict) -> list[dict]:
    try:
        import pyodbc  # type: ignore
    except ImportError:
        return [{"check": "pyodbc_import", "passed": False,
                 "detail": "pyodbc not installed. Run: pip install pyodbc"}]

    conn_str = (
        f"DRIVER={{{cfg.get('driver', 'ODBC Driver 18 for SQL Server')}}};"
        f"SERVER={cfg['server']},{cfg.get('port', 1433)};"
        f"DATABASE={cfg['database']};"
        f"UID={cfg['username']};"
        f"PWD={cfg['password']};"
        "TrustServerCertificate=yes;"
    )

    results = []
    try:
        conn = pyodbc.connect(conn_str, timeout=10)
    except Exception as exc:
        return [{"check": "connection", "passed": False, "detail": str(exc)}]

    for check in PERMISSION_CHECKS:
        try:
            cursor = conn.cursor()
            cursor.execute(check["sql"])
            row = cursor.fetchone()
            # For HAS_PERMS_BY_NAME: 1 = has permission
            if "HAS_PERMS_BY_NAME" in check["sql"]:
                passed = bool(row and row[0] == 1)
                detail = check["description"] if passed else f"DENIED -- {check['description']}"
            else:
                passed = True  # no exception = select succeeded
                detail = f"OK -- {check['description']}"
            results.append({"check": check["name"], "passed": passed, "detail": detail})
        except Exception as exc:
            results.append({"check": check["name"], "passed": False,
                            "detail": f"{check['description']} -- Error: {str(exc)}"})
    conn.close()
    return results


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--config", required=True)
    args = parser.parse_args()

    if not Path(args.config).exists():
        print(json.dumps([{"check": "file_exists", "passed": False,
                           "detail": f"Not found: {args.config}"}]))
        sys.exit(1)

    cfg = read_config(args.config)
    results = run_checks(cfg)
    print(json.dumps(results, indent=2))

    all_passed = all(r["passed"] for r in results)
    sys.exit(0 if all_passed else 1)


if __name__ == "__main__":
    main()
