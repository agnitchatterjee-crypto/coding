"""
sql_server_perf_analysis.py
Performance anti-pattern analysis of SQL Server stored procedures and functions.
Produces source_performance_analysis.md.

Usage:
    python tools/sql_server_perf_analysis.py \
        --sp  artefacts/stored_procedures.json \
        --fn  artefacts/functions.json \
        --output source_performance_analysis.md
"""

import argparse
import json
import re
import sys
from datetime import datetime
from pathlib import Path


PERF_RULES = [
    {
        "id": "P001",
        "name": "NOLOCK / dirty reads",
        "severity": "MEDIUM",
        "pattern": r"\bNOLOCK\b|\bWITH\s*\(\s*NOLOCK\s*\)",
        "description": "NOLOCK can return uncommitted / phantom rows. Dangerous for reporting.",
        "recommended_fix": "Use READ COMMITTED SNAPSHOT ISOLATION at the database level instead.",
    },
    {
        "id": "P002",
        "name": "Row-by-row WHILE loop over result set",
        "severity": "HIGH",
        "pattern": r"WHILE\s+@@FETCH_STATUS\s*=\s*0|WHILE\s+EXISTS\s*\(",
        "description": "Row-by-row processing via WHILE is orders of magnitude slower than set-based SQL.",
        "recommended_fix": "Rewrite as a single set-based statement or window function.",
    },
    {
        "id": "P003",
        "name": "Scalar UDF in WHERE / SELECT",
        "severity": "HIGH",
        "pattern": r"dbo\.\w+\s*\(",
        "description": "Scalar UDFs called per-row prevent parallelism and degrade query plans.",
        "recommended_fix": "Inline the logic as a derived column or convert to an inline TVF.",
    },
    {
        "id": "P004",
        "name": "SELECT INTO #temp inside loop",
        "severity": "HIGH",
        "pattern": r"SELECT\s+.+\s+INTO\s+#\w+",
        "description": "Creating temp tables inside loops causes repeated allocation overhead.",
        "recommended_fix": "Create the temp table once outside the loop; use INSERT inside.",
    },
    {
        "id": "P005",
        "name": "ORDER BY in subquery / CTE (no TOP/FETCH)",
        "severity": "LOW",
        "pattern": r"\(\s*SELECT\s+(?:(?!TOP|FETCH).)+ORDER\s+BY",
        "description": "ORDER BY in a subquery without TOP/FETCH is ignored by the optimizer "
                       "and misleads the reader.",
        "recommended_fix": "Remove the ORDER BY from the subquery; apply it only to the outermost query.",
    },
    {
        "id": "P006",
        "name": "Implicit transaction (no explicit BEGIN/COMMIT)",
        "severity": "MEDIUM",
        "pattern": None,  # absence check
        "description": "DML outside an explicit transaction runs in autocommit mode, "
                       "causing many small transactions and potential log contention.",
        "recommended_fix": "Wrap batch DML in explicit BEGIN TRANSACTION / COMMIT TRANSACTION.",
    },
    {
        "id": "P007",
        "name": "DISTINCT used as a JOIN fix",
        "severity": "MEDIUM",
        "pattern": r"\bSELECT\s+DISTINCT\b",
        "description": "Frequent DISTINCT usage often hides a cartesian/fan-out join problem.",
        "recommended_fix": "Review join cardinality; use GROUP BY only where aggregation is intended.",
    },
    {
        "id": "P008",
        "name": "Function applied to indexed column in WHERE",
        "severity": "HIGH",
        "pattern": r"WHERE\s+\w+\s*\(\s*\[?\w+\]?\s*\)\s*[=<>]",
        "description": "Wrapping an indexed column in a function prevents index seek.",
        "recommended_fix": "Rewrite predicate to isolate the column: WHERE col >= X AND col < Y.",
    },
    {
        "id": "P009",
        "name": "CROSS JOIN (possible accidental cartesian)",
        "severity": "HIGH",
        "pattern": r"\bCROSS\s+JOIN\b",
        "description": "CROSS JOINs produce the cartesian product — often unintentional.",
        "recommended_fix": "Verify intent. If joining a single-row config table, add a comment. "
                           "Otherwise replace with an appropriate join type.",
    },
    {
        "id": "P010",
        "name": "Excessive OR conditions (index unfriendly)",
        "severity": "MEDIUM",
        "pattern": r"(?:OR\s+\w+\s*[=<>]){3,}",
        "description": "Three or more OR predicates on different columns block index seeks.",
        "recommended_fix": "Rewrite as UNION ALL or use an IN list where possible.",
    },
]


def read_config_not_used():
    pass  # placeholder to keep module importable


def analyse_object(obj: dict, obj_type: str) -> list[dict]:
    name = (f"{obj.get('schema_name', 'dbo')}."
            f"{obj.get('procedure_name') or obj.get('function_name', '?')}")
    definition = obj.get("procedure_definition") or obj.get("function_definition") or ""
    issues = []

    has_explicit_txn = bool(re.search(r"\bBEGIN\s+TRANSACTION\b", definition, re.IGNORECASE))
    has_dml = bool(re.search(r"\b(INSERT|UPDATE|DELETE|MERGE)\b", definition, re.IGNORECASE))

    for rule in PERF_RULES:
        if rule["pattern"] is None:
            # P006 — absence of explicit transaction when DML is present
            if has_dml and not has_explicit_txn:
                issues.append({
                    "object": name,
                    "type": obj_type,
                    "rule_id": rule["id"],
                    "rule_name": rule["name"],
                    "severity": rule["severity"],
                    "description": rule["description"],
                    "recommended_fix": rule["recommended_fix"],
                    "line": "N/A",
                })
        else:
            for m in re.finditer(rule["pattern"], definition, re.IGNORECASE | re.DOTALL):
                line_no = definition[: m.start()].count("\n") + 1
                issues.append({
                    "object": name,
                    "type": obj_type,
                    "rule_id": rule["id"],
                    "rule_name": rule["name"],
                    "severity": rule["severity"],
                    "description": rule["description"],
                    "recommended_fix": rule["recommended_fix"],
                    "line": line_no,
                })
    return issues


def build_report(all_issues: list[dict]) -> str:
    high = [i for i in all_issues if i["severity"] == "HIGH"]
    med  = [i for i in all_issues if i["severity"] == "MEDIUM"]
    low  = [i for i in all_issues if i["severity"] == "LOW"]

    lines = [
        "# Source Performance Analysis Report",
        f"\n_Generated: {datetime.utcnow().isoformat()} UTC_\n",
        "## Executive Summary\n",
        "| Severity | Count |",
        "|----------|-------|",
        f"| HIGH     | {len(high)} |",
        f"| MEDIUM   | {len(med)} |",
        f"| LOW      | {len(low)} |",
        f"| **Total**| **{len(all_issues)}** |",
        "\n---\n",
        "## Issue Detail\n",
        "| Object | Type | Rule | Severity | Line | Description | Recommended Fix |",
        "|--------|------|------|----------|------|-------------|-----------------|",
    ]
    for i in all_issues:
        lines.append(
            f"| {i['object']} | {i['type']} | {i['rule_id']} {i['rule_name']} "
            f"| {i['severity']} | {i['line']} | {i['description']} | {i['recommended_fix']} |"
        )

    lines += ["\n---\n", "## Issues by Rule\n"]
    rule_map: dict[str, list] = {}
    for i in all_issues:
        rule_map.setdefault(i["rule_id"], []).append(i)
    for rule_id, items in sorted(rule_map.items()):
        r = items[0]
        lines.append(f"### {rule_id} — {r['rule_name']} ({r['severity']})\n")
        lines.append(f"**Description:** {r['description']}  ")
        lines.append(f"**Recommended fix:** {r['recommended_fix']}\n")
        lines.append("Affected objects:")
        for item in items:
            lines.append(f"- `{item['object']}` (line {item['line']})")
        lines.append("")

    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--sp",     required=True)
    parser.add_argument("--fn",     required=True)
    parser.add_argument("--output", required=True)
    args = parser.parse_args()

    sp_data = json.loads(Path(args.sp).read_text()) if Path(args.sp).exists() else []
    fn_data = json.loads(Path(args.fn).read_text()) if Path(args.fn).exists() else []

    all_issues: list[dict] = []
    for obj in sp_data:
        all_issues.extend(analyse_object(obj, "stored_procedure"))
    for obj in fn_data:
        all_issues.extend(analyse_object(obj, "function"))

    report = build_report(all_issues)
    Path(args.output).write_text(report)
    print(f"Wrote {args.output} ({len(all_issues)} issues)")


if __name__ == "__main__":
    main()
