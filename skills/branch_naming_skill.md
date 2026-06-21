# Skill: Branch Naming Convention

## When to use
Load this skill before computing any branch name in the devops agent.

---

## Pattern
```
feature_<agent_name>_<llm_name>_<ddmmyyyy>_<hh24mmss>
```

## Rules
1. All lowercase, only letters, digits, and underscores. No hyphens, no slashes.
2. `<agent_name>` — the name of the agent performing the work (e.g. `data_engineer`, `devops`).
3. `<llm_name>` — value of env var `LLM_NAME`; if unset, use `unknown`.
   Strip dots and hyphens: `claude-sonnet-4-6` → `claude_sonnet_4_6`.
4. `<ddmmyyyy>` — current UTC date as 8-digit string, e.g. `20062026`.
5. `<hh24mmss>` — current UTC time as 6-digit string, e.g. `143022`.

## Example
```
feature_devops_claude_sonnet_4_6_20062026_143022
```

## How to compute in Python
```python
import os, re
from datetime import datetime, timezone

agent_name = "devops"
llm_raw    = os.environ.get("LLM_NAME", "unknown")
llm_name   = re.sub(r"[^a-z0-9]", "_", llm_raw.lower())
now        = datetime.now(timezone.utc)
date_str   = now.strftime("%d%m%Y")
time_str   = now.strftime("%H%M%S")

branch = f"feature_{agent_name}_{llm_name}_{date_str}_{time_str}"
```

## Hard rules
- Never reuse a branch name from a previous run. The timestamp guarantees uniqueness.
- Never create a branch named `main`, `master`, `develop`, or `release/*`.
