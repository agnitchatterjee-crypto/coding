"""
validate_connection.py
Generic connection validator for SQL Server, Snowflake, and Git.

Usage:
    python tools/validate_connection.py --type sql_server --config src_connection.txt
    python tools/validate_connection.py --type snowflake  --config tgt_connection.txt
    python tools/validate_connection.py --type git        --config repo_connection.txt

Exit codes:
    0  all checks passed
    1  connection failed or required field missing
"""

import argparse
import json
import sys
from pathlib import Path


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def read_config(path: str) -> dict:
    """Parse key=value lines, strip whitespace and inline comments."""
    cfg = {}
    for line in Path(path).read_text().splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        if "=" in line:
            key, _, val = line.partition("=")
            cfg[key.strip()] = val.split("#")[0].strip()
    return cfg


def require_fields(cfg: dict, fields: list[str]) -> list[str]:
    """Return list of missing or empty fields."""
    return [f for f in fields if not cfg.get(f)]


def print_result(check: str, passed: bool, detail: str = ""):
    status = "PASS" if passed else "FAIL"
    record = {"check": check, "passed": passed, "detail": detail}
    print(json.dumps(record))
    return passed


# ---------------------------------------------------------------------------
# SQL Server
# ---------------------------------------------------------------------------

def validate_sql_server(cfg: dict) -> bool:
    required = ["server", "port", "database", "username", "password", "driver"]
    missing = require_fields(cfg, required)
    if missing:
        print_result("field_check", False, f"Missing fields: {', '.join(missing)}")
        return False
    print_result("field_check", True)

    try:
        import pyodbc  # type: ignore
        conn_str = (
            f"DRIVER={{{cfg['driver']}}};"
            f"SERVER={cfg['server']},{cfg['port']};"
            f"DATABASE={cfg['database']};"
            f"UID={cfg['username']};"
            f"PWD={cfg['password']};"
            "TrustServerCertificate=yes;"
        )
        conn = pyodbc.connect(conn_str, timeout=10)
        cursor = conn.cursor()
        cursor.execute("SELECT @@VERSION")
        version = cursor.fetchone()[0].split("\n")[0]
        conn.close()
        print_result("connectivity", True, version)
        return True
    except Exception as exc:
        print_result("connectivity", False, str(exc))
        return False


# ---------------------------------------------------------------------------
# Snowflake
# ---------------------------------------------------------------------------

def validate_snowflake(cfg: dict) -> bool:
    required = ["account", "warehouse", "database", "schema", "username", "password", "role"]
    missing = require_fields(cfg, required)
    if missing:
        print_result("field_check", False, f"Missing fields: {', '.join(missing)}")
        return False
    print_result("field_check", True)

    try:
        import snowflake.connector  # type: ignore
        conn = snowflake.connector.connect(
            account=cfg["account"],
            user=cfg["username"],
            password=cfg["password"],
            warehouse=cfg["warehouse"],
            database=cfg["database"],
            schema=cfg["schema"],
            role=cfg["role"],
            login_timeout=15,
        )
        cursor = conn.cursor()
        cursor.execute("SELECT CURRENT_VERSION()")
        version = cursor.fetchone()[0]
        conn.close()
        print_result("connectivity", True, f"Snowflake {version}")
        return True
    except Exception as exc:
        print_result("connectivity", False, str(exc))
        return False


# ---------------------------------------------------------------------------
# Git
# ---------------------------------------------------------------------------

def validate_git(cfg: dict) -> bool:
    required = ["repo_url", "branch", "provider"]
    missing = require_fields(cfg, required)
    if missing:
        print_result("field_check", False, f"Missing fields: {', '.join(missing)}")
        return False
    if not cfg.get("token_or_ssh_key"):
        print_result("field_check", False, "Missing field: token_or_ssh_key")
        return False
    print_result("field_check", True)

    try:
        import subprocess
        token = cfg["token_or_ssh_key"]
        url = cfg["repo_url"]
        # Inject token into HTTPS URL if applicable
        if url.startswith("https://") and token and not token.startswith("ssh-"):
            host = url.split("//", 1)[1].split("/")[0]
            url = url.replace(f"https://{host}", f"https://oauth2:{token}@{host}")

        result = subprocess.run(
            ["git", "ls-remote", "--heads", url],
            capture_output=True, text=True, timeout=20
        )
        if result.returncode != 0:
            print_result("connectivity", False, result.stderr.strip())
            return False

        branches = [line.split("\t")[1].replace("refs/heads/", "")
                    for line in result.stdout.splitlines() if line]
        detail = f"Reachable. Branches found: {len(branches)}"
        print_result("connectivity", True, detail)
        return True
    except Exception as exc:
        print_result("connectivity", False, str(exc))
        return False


# ---------------------------------------------------------------------------
# Entry point
# ---------------------------------------------------------------------------

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--type", required=True, choices=["sql_server", "snowflake", "git"])
    parser.add_argument("--config", required=True)
    args = parser.parse_args()

    if not Path(args.config).exists():
        print(json.dumps({"check": "file_exists", "passed": False,
                          "detail": f"Config file not found: {args.config}"}))
        sys.exit(1)

    cfg = read_config(args.config)

    dispatch = {
        "sql_server": validate_sql_server,
        "snowflake": validate_snowflake,
        "git": validate_git,
    }
    passed = dispatch[args.type](cfg)
    sys.exit(0 if passed else 1)


if __name__ == "__main__":
    main()
