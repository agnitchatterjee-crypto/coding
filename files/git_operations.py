"""
git_operations.py
Reusable Git operations: create branch, commit & push, create PR.

Usage:
    python tools/git_operations.py --config repo_connection.txt --action create_branch \
        --source main --target develop

    python tools/git_operations.py --config repo_connection.txt --action commit_push \
        --branch feature_devops_... --message "feat: ..."

    python tools/git_operations.py --config repo_connection.txt --action create_pr \
        --source feature_devops_... --target develop \
        --title "feat: migration" --body pr_body.md

Exit 0 = success, Exit 1 = failure.
"""

import argparse
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen


# ---------------------------------------------------------------------------
# Config reader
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


def inject_token(url: str, token: str) -> str:
    if url.startswith("https://") and token and not token.startswith("ssh-"):
        host = url.split("//", 1)[1].split("/")[0]
        return url.replace(f"https://{host}", f"https://oauth2:{token}@{host}")
    return url


def run(cmd: list[str], cwd: str = None, env: dict = None) -> tuple[int, str, str]:
    result = subprocess.run(
        cmd, capture_output=True, text=True, cwd=cwd,
        env={**os.environ, **(env or {})}
    )
    return result.returncode, result.stdout.strip(), result.stderr.strip()


def get_workdir() -> Path:
    return Path(tempfile.gettempdir()) / "claude_code_migration_repo"


def ensure_clone(cfg: dict, workdir: Path) -> bool:
    token = cfg.get("token_or_ssh_key", "")
    url = inject_token(cfg["repo_url"], token)

    if workdir.exists() and (workdir / ".git").exists():
        return True

    if workdir.exists():
        shutil.rmtree(workdir)

    code, out, err = run(["git", "clone", "--depth=1", url, str(workdir)])
    if code != 0:
        print(f"ERROR cloning: {err or out}", file=sys.stderr)
        return False
    return True


def checkout_remote_branch(workdir: Path, branch: str) -> tuple[int, str, str]:
    code, out, err = run(["git", "fetch", "origin", branch], cwd=str(workdir))
    if code != 0:
        return code, out, err
    return run(["git", "checkout", "-B", branch, f"origin/{branch}"], cwd=str(workdir))


# Fields whose values must never appear in git history
_SECRET_FIELDS = {"password", "token_or_ssh_key", "private_key", "secret"}
_REDACTED = "<REDACTED_USE_ENV_VAR>"


def redact_credentials(workdir: Path) -> None:
    """Walk every .txt file in workdir and replace secret field values."""
    for txt_file in workdir.rglob("*.txt"):
        try:
            lines = txt_file.read_text(encoding="utf-8").splitlines()
            new_lines = []
            changed = False
            for line in lines:
                stripped = line.strip()
                if stripped.startswith("#") or "=" not in stripped:
                    new_lines.append(line)
                    continue
                key, _, _ = stripped.partition("=")
                if key.strip().lower() in _SECRET_FIELDS:
                    new_lines.append(f"{key.strip()}={_REDACTED}")
                    changed = True
                else:
                    new_lines.append(line)
            if changed:
                txt_file.write_text("\n".join(new_lines) + "\n", encoding="utf-8")
                print(f"  Redacted credentials in {txt_file.name}")
        except Exception as exc:
            print(f"  WARN: could not redact {txt_file}: {exc}", file=sys.stderr)


def sync_project_root(project_root: Path, workdir: Path) -> None:
    workdir.mkdir(parents=True, exist_ok=True)

    for item in list(workdir.iterdir()):
        if item.name == ".git":
            continue
        if item.is_dir():
            shutil.rmtree(item)
        else:
            item.unlink()

    ignore = shutil.ignore_patterns(
        ".git",
        "__pycache__",
        ".pytest_cache",
        ".mypy_cache",
        ".ruff_cache",
        ".venv",
        "*.pyc",
    )

    for item in project_root.iterdir():
        if item.name == ".git":
            continue
        destination = workdir / item.name
        if item.is_dir():
            shutil.copytree(item, destination, dirs_exist_ok=True, ignore=ignore)
        else:
            shutil.copy2(item, destination)


# ---------------------------------------------------------------------------
# Actions
# ---------------------------------------------------------------------------

def create_branch(cfg: dict, source: str, target: str) -> bool:
    workdir = get_workdir()

    if not ensure_clone(cfg, workdir):
        return False

    code, out, err = run(["git", "fetch", "--all", "--prune"], cwd=str(workdir))
    if code != 0:
        print(f"ERROR fetching: {err or out}", file=sys.stderr)
        return False

    # Check if target already exists remotely
    token = cfg.get("token_or_ssh_key", "")
    url = inject_token(cfg["repo_url"], token)
    code, out, err = run(["git", "ls-remote", "--heads", url, f"refs/heads/{target}"])
    if out.strip():
        print(f"Branch '{target}' already exists remotely — skipping creation.")
        return True

    # Create from source
    code, out, err = checkout_remote_branch(workdir, source)
    if code != 0:
        print(f"ERROR checking out source branch: {err or out}", file=sys.stderr)
        return False

    code, out, err = run(["git", "checkout", "-b", target], cwd=str(workdir))
    if code != 0:
        print(f"ERROR creating branch: {err}", file=sys.stderr)
        return False

    code, out, err = run(["git", "push", "-u", "origin", target], cwd=str(workdir))
    if code != 0:
        print(f"ERROR pushing branch: {err}", file=sys.stderr)
        return False

    print(f"Branch '{target}' created from '{source}' and pushed.")
    return True


def commit_push(cfg: dict, branch: str, message: str) -> bool:
    workdir = get_workdir()

    if not ensure_clone(cfg, workdir):
        return False

    code, out, err = checkout_remote_branch(workdir, branch)
    if code != 0:
        print(f"ERROR checking out branch: {err or out}", file=sys.stderr)
        return False

    # Copy all project files into workdir (except .git)
    project_root = Path(".").resolve()
    sync_project_root(project_root, workdir)

    # Redact secrets from connection files before committing
    redact_credentials(workdir)

    run(["git", "config", "user.email", "migration-agent@ci.local"], cwd=str(workdir))
    run(["git", "config", "user.name",  "Migration Agent"], cwd=str(workdir))
    run(["git", "add", "-A"], cwd=str(workdir))

    code, out, err = run(["git", "commit", "-m", message], cwd=str(workdir))
    if code != 0 and "nothing to commit" not in out + err:
        print(f"ERROR committing: {err}", file=sys.stderr)
        return False

    code, out, err = run(["git", "push", "origin", branch], cwd=str(workdir))
    if code != 0:
        print(f"ERROR pushing: {err}", file=sys.stderr)
        return False

    print(f"Committed and pushed to branch '{branch}'.")
    return True


def create_pr(cfg: dict, source: str, target: str, title: str, body_file: str) -> bool:
    provider = cfg.get("provider", "github").lower()
    token = cfg.get("token_or_ssh_key", "")
    repo_url = cfg["repo_url"].rstrip("/").removesuffix(".git")

    body = Path(body_file).read_text() if Path(body_file).exists() else ""

    if provider == "github":
        # Extract owner/repo from URL
        parts = repo_url.split("github.com/", 1)
        if len(parts) < 2:
            print("ERROR: Cannot parse GitHub owner/repo from URL", file=sys.stderr)
            return False
        owner_repo = parts[1]
        api_url = f"https://api.github.com/repos/{owner_repo}/pulls"
        payload = {
            "title": title,
            "body": body,
            "head": source,
            "base": target,
        }

        request = Request(
            api_url,
            data=json.dumps(payload).encode("utf-8"),
            headers={
                "Authorization": f"Bearer {token}",
                "Accept": "application/vnd.github+json",
                "Content-Type": "application/json",
                "X-GitHub-Api-Version": "2022-11-28",
                "User-Agent": "migration-agent",
            },
            method="POST",
        )

        try:
            with urlopen(request, timeout=30) as response:
                response_body = response.read().decode("utf-8")
            resp = json.loads(response_body) if response_body else {}
        except HTTPError as exc:
            response_body = exc.read().decode("utf-8", errors="replace")
            resp = json.loads(response_body) if response_body else {"message": str(exc)}
        except URLError as exc:
            print(f"ERROR creating PR: {exc}", file=sys.stderr)
            return False

        pr_url = resp.get("html_url", "")
        if pr_url:
            print(f"PR created: {pr_url}")
            return True

        print(f"ERROR creating PR: {resp.get('message', 'unknown error')}", file=sys.stderr)
        return False

    elif provider in ("gitlab", "ado"):
        print(f"PR creation for {provider} — implement using provider API. "
              f"Payload: source={source}, target={target}, title={title}")
        return True  # placeholder

    else:
        print(f"Unknown provider: {provider}", file=sys.stderr)
        return False


# ---------------------------------------------------------------------------
# Entry
# ---------------------------------------------------------------------------

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--config",  required=True)
    parser.add_argument("--action",  required=True,
                        choices=["create_branch", "commit_push", "create_pr"])
    parser.add_argument("--source",  default="")
    parser.add_argument("--target",  default="")
    parser.add_argument("--branch",  default="")
    parser.add_argument("--message", default="")
    parser.add_argument("--title",   default="")
    parser.add_argument("--body",    default="pr_body.md")
    args = parser.parse_args()

    cfg = read_config(args.config)

    if args.action == "create_branch":
        ok = create_branch(cfg, args.source, args.target)
    elif args.action == "commit_push":
        ok = commit_push(cfg, args.branch, args.message)
    elif args.action == "create_pr":
        ok = create_pr(cfg, args.source, args.target, args.title, args.body)
    else:
        ok = False

    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
