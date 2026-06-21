"""Static analysis of SQL Server stored procedures and functions."""

import argparse
import json
import re
from datetime import datetime
from pathlib import Path

RULES = [
	{"id": "C001", "name": "Deprecated SET NOCOUNT OFF", "severity": "LOW", "pattern": r"\bSET\s+NOCOUNT\s+OFF\b", "description": "SET NOCOUNT OFF sends row-count messages for every DML statement, increasing network traffic.", "recommendation": "Use SET NOCOUNT ON at the top of every SP."},
	{"id": "C002", "name": "SELECT *", "severity": "MEDIUM", "pattern": r"\bSELECT\s+\*", "description": "SELECT * fetches all columns and breaks when schema changes.", "recommendation": "Enumerate only required columns explicitly."},
	{"id": "C003", "name": "Implicit conversion (CONVERT missing)", "severity": "MEDIUM", "pattern": r"WHERE\s+\w+\s*=\s*N?'", "description": "Comparing a column to a string literal may cause implicit type conversion and prevent index use if the column type differs.", "recommendation": "Ensure data types match; add explicit CAST/CONVERT where needed."},
	{"id": "C004", "name": "CURSOR usage", "severity": "HIGH", "pattern": r"\bDECLARE\s+\w+\s+CURSOR\b", "description": "Cursors process rows one at a time and are slow at scale.", "recommendation": "Rewrite as set-based SQL. In dbt, model as an incremental or window-function approach."},
	{"id": "C005", "name": "Dynamic SQL via EXEC with string concat", "severity": "HIGH", "pattern": r"\bEXEC\s*\(\s*@", "description": "Dynamic SQL via EXEC() with string concatenation is a SQL injection risk and is hard to migrate to dbt.", "recommendation": "Use sp_executesql with parameterised statements. Consider whether this logic can be converted to static dbt SQL."},
	{"id": "C006", "name": "Missing error handling (no TRY/CATCH)", "severity": "MEDIUM", "pattern": None, "description": "No TRY…CATCH block found. Errors will propagate silently.", "recommendation": "Wrap DML in BEGIN TRY / BEGIN CATCH for safe error propagation."},
	{"id": "C007", "name": "Non-sargable LIKE with leading wildcard", "severity": "MEDIUM", "pattern": r"LIKE\s+N?'%", "description": "LIKE '%value' prevents index seek and causes full table scans.", "recommendation": "Rewrite to use full-text search or restructure predicate."},
	{"id": "C008", "name": "sp_ prefix on user object", "severity": "LOW", "pattern": r"CREATE\s+(PROCEDURE|PROC)\s+(\[?\w+\]?\.)?\[?sp_", "description": "Objects prefixed sp_ clash with system procedure resolution order.", "recommendation": "Rename with a business prefix (e.g. usp_, proc_)."},
	{"id": "C009", "name": "GOTO statement", "severity": "LOW", "pattern": r"\bGOTO\b", "description": "GOTO creates unstructured control flow that is hard to translate.", "recommendation": "Refactor using structured IF/WHILE/TRY blocks."},
	{"id": "C010", "name": "Temporary table (#table)", "severity": "MEDIUM", "pattern": r"#\w+", "description": "Temp tables are session-scoped and have no direct dbt equivalent.", "recommendation": "Convert to CTEs or ephemeral dbt models."},
]


def analyse_object(obj: dict, obj_type: str) -> list[dict]:
	name = f"{obj.get('schema_name', 'dbo')}.{obj.get('procedure_name') or obj.get('function_name', '?')}"
	definition = obj.get("procedure_definition") or obj.get("function_definition") or ""
	issues = []
	for rule in RULES:
		if rule["pattern"] is None:
			if "TRY" not in definition.upper():
				issues.append({"object": name, "type": obj_type, "rule_id": rule["id"], "rule_name": rule["name"], "severity": rule["severity"], "description": rule["description"], "recommendation": rule["recommendation"], "line": "N/A"})
		else:
			for m in re.finditer(rule["pattern"], definition, re.IGNORECASE):
				issues.append({"object": name, "type": obj_type, "rule_id": rule["id"], "rule_name": rule["name"], "severity": rule["severity"], "description": rule["description"], "recommendation": rule["recommendation"], "line": definition[: m.start()].count("\n") + 1})
	return issues


def build_report(all_issues: list[dict]) -> str:
	high = [i for i in all_issues if i["severity"] == "HIGH"]
	med = [i for i in all_issues if i["severity"] == "MEDIUM"]
	low = [i for i in all_issues if i["severity"] == "LOW"]
	lines = ["# Source Code Analysis Report", f"\n_Generated: {datetime.utcnow().isoformat()} UTC_\n", "## Executive Summary\n", "| Severity | Count |", "|----------|-------|", f"| HIGH     | {len(high)} |", f"| MEDIUM   | {len(med)} |", f"| LOW      | {len(low)} |", f"| **Total**| **{len(all_issues)}** |", "\n---\n", "## Issue Detail\n", "| Object | Type | Rule | Severity | Line | Description | Recommendation |", "|--------|------|------|----------|------|-------------|----------------|"]
	for i in all_issues:
		lines.append(f"| {i['object']} | {i['type']} | {i['rule_id']} {i['rule_name']} | {i['severity']} | {i['line']} | {i['description']} | {i['recommendation']} |")
	lines += ["\n---\n", "## Issues by Rule\n"]
	rule_map: dict[str, list] = {}
	for i in all_issues:
		rule_map.setdefault(i["rule_id"], []).append(i)
	for rule_id, items in sorted(rule_map.items()):
		r = items[0]
		lines.append(f"### {rule_id} — {r['rule_name']} ({r['severity']})\n")
		lines.append(f"**Description:** {r['description']}  ")
		lines.append(f"**Recommendation:** {r['recommendation']}\n")
		lines.append("Affected objects:")
		for item in items:
			lines.append(f"- `{item['object']}` (line {item['line']})")
		lines.append("")
	return "\n".join(lines)


def main():
	parser = argparse.ArgumentParser()
	parser.add_argument("--sp", required=True)
	parser.add_argument("--fn", required=True)
	parser.add_argument("--output", required=True)
	args = parser.parse_args()
	sp_data = json.loads(Path(args.sp).read_text()) if Path(args.sp).exists() else []
	fn_data = json.loads(Path(args.fn).read_text()) if Path(args.fn).exists() else []
	all_issues = []
	for obj in sp_data:
		all_issues.extend(analyse_object(obj, "stored_procedure"))
	for obj in fn_data:
		all_issues.extend(analyse_object(obj, "function"))
	Path(args.output).write_text(build_report(all_issues))
	print(f"Wrote {args.output} ({len(all_issues)} issues across {len(sp_data)} SPs and {len(fn_data)} functions)")


if __name__ == "__main__":
	main()
