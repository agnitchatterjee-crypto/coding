"""
sample_data_creation.py
Generate CSV sample data for dbt seed files based on bronze model schemas.

Usage:
    python tools/sample_data_creation.py \
        --bronze_dir dbt_project/models/bronze \
        --output     dbt_project/seeds/

Reads every .sql file in --bronze_dir, parses the column list from the SELECT,
and writes a <model_name>.csv with 10 synthetic rows into --output.
"""

import argparse
import csv
import os
import random
import re
import string
from datetime import date, timedelta
from pathlib import Path


# ---------------------------------------------------------------------------
# Type → synthetic value generators
# ---------------------------------------------------------------------------

_COUNTER: dict[str, int] = {}


def _seq(name: str) -> int:
    _COUNTER[name] = _COUNTER.get(name, 0) + 1
    return _COUNTER[name]


def rand_str(length: int = 8) -> str:
    return "".join(random.choices(string.ascii_uppercase + string.digits, k=length))


def rand_int(lo: int = 1, hi: int = 99999) -> int:
    return random.randint(lo, hi)


def rand_float() -> float:
    return round(random.uniform(0.01, 99999.99), 2)


def rand_date() -> str:
    base = date(2020, 1, 1)
    return (base + timedelta(days=random.randint(0, 1500))).isoformat()


def rand_bool() -> str:
    return random.choice(["TRUE", "FALSE"])


TYPE_GENERATORS = {
    "id":        lambda col: _seq(col),
    "key":       lambda col: _seq(col),
    "date":      lambda col: rand_date(),
    "time":      lambda col: rand_date(),
    "flag":      lambda col: rand_bool(),
    "amount":    lambda col: rand_float(),
    "price":     lambda col: rand_float(),
    "qty":       lambda col: rand_int(1, 9999),
    "quantity":  lambda col: rand_int(1, 9999),
    "count":     lambda col: rand_int(0, 9999),
    "num":       lambda col: rand_int(),
    "int":       lambda col: rand_int(),
    "default":   lambda col: rand_str(10),
}


def pick_generator(col_name: str):
    col_lower = col_name.lower()
    for keyword, gen in TYPE_GENERATORS.items():
        if keyword in col_lower:
            return gen
    return TYPE_GENERATORS["default"]


# ---------------------------------------------------------------------------
# Parse columns from a dbt bronze model SQL file
# ---------------------------------------------------------------------------

SELECT_RE = re.compile(
    r"select\s+(.*?)\s+from\b",
    re.IGNORECASE | re.DOTALL,
)
ALIAS_RE = re.compile(r"(?:as\s+)?(\w+)\s*$", re.IGNORECASE)


def extract_columns(sql: str) -> list[str]:
    m = SELECT_RE.search(sql)
    if not m:
        return []
    select_clause = m.group(1).strip()
    # Split on commas not inside parentheses
    depth = 0
    parts = []
    current = []
    for ch in select_clause:
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
        if ch == "," and depth == 0:
            parts.append("".join(current).strip())
            current = []
        else:
            current.append(ch)
    if current:
        parts.append("".join(current).strip())

    columns = []
    for part in parts:
        part = part.strip().rstrip(",")
        alias_m = ALIAS_RE.search(part)
        if alias_m:
            columns.append(alias_m.group(1))
        else:
            # plain column reference — grab last word
            col = part.split(".")[-1].strip("[]`\"")
            columns.append(col)
    return [c for c in columns if c]


# ---------------------------------------------------------------------------
# Generate CSV
# ---------------------------------------------------------------------------

def generate_csv(model_name: str, columns: list[str], rows: int = 10) -> list[list]:
    data = [columns]
    for _ in range(rows):
        row = [pick_generator(col)(col) for col in columns]
        data.append(row)
    return data


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--bronze_dir", required=True)
    parser.add_argument("--output",     required=True)
    parser.add_argument("--rows",       type=int, default=10)
    args = parser.parse_args()

    output_dir = Path(args.output)
    output_dir.mkdir(parents=True, exist_ok=True)

    sql_files = list(Path(args.bronze_dir).rglob("*.sql"))
    if not sql_files:
        print(f"No .sql files found under {args.bronze_dir}")
        return

    for sql_file in sql_files:
        model_name = sql_file.stem
        sql = sql_file.read_text()
        columns = extract_columns(sql)
        if not columns:
            print(f"  SKIP {model_name} — could not parse column list")
            continue

        # Reset counters per model
        _COUNTER.clear()
        data = generate_csv(model_name, columns, args.rows)
        csv_path = output_dir / f"{model_name}.csv"
        with open(csv_path, "w", newline="") as f:
            writer = csv.writer(f)
            writer.writerows(data)
        print(f"  {csv_path} — {len(columns)} columns, {args.rows} rows")

    print(f"\nDone. {len(sql_files)} models processed → {output_dir}")


if __name__ == "__main__":
    main()
