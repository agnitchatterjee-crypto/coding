# Skill: Human Gate (Human-in-the-Loop Checkpoint)

## When to use
Every agent must call this skill at every human gate point defined in `CLAUDE.md`.

---

## What a human gate does
1. Pauses the Claude Code workflow completely.
2. Presents the human with the artefact to review.
3. Waits for an explicit approval signal before continuing.
4. Records the gate name, timestamp, and approval in a gate log.

---

## Gate invocation pattern

When Claude Code reaches a human gate, it must:

### 1. Print the gate banner
```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
⏸  HUMAN GATE: <gate_name>
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Please review the artefact(s) listed below.
Reply with one of:
  • APPROVED   — proceed to the next step
  • REJECTED   — stop; I will describe what needs to change
  • EDIT <...> — I will describe a specific change; apply it then re-present
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

### 2. List the artefact(s) to review
Show file name, size, and a short summary of what was produced.

### 3. Stop and wait
Do not execute the next step. Do not infer approval. Do not continue.

---

## Approved responses Claude Code will accept

| User input | Action |
|------------|--------|
| `APPROVED` / `approved` / `yes` / `ok` / `looks good` / `proceed` | Record gate as passed; continue |
| `REJECTED` / `rejected` / `no` / `stop` | Record gate as failed; surface changes requested |
| `EDIT <description>` | Apply the described change; re-present artefact; re-invoke gate |

---

## Gate log
Append to `gate_log.md` in the project root:
```markdown
| Gate | Status | Timestamp (UTC) | Notes |
|------|--------|-----------------|-------|
| <gate_name> | APPROVED | <ISO timestamp> | <user comment if any> |
```

Create `gate_log.md` on first write if it does not exist.

---

## Gate names reference

| Gate name | After which step |
|-----------|-----------------|
| `connection_validation_complete` | All connection + permission checks pass |
| `source_code_analysis_approved` | `source_code_analysis.md` produced |
| `source_perf_analysis_approved` | `source_performance_analysis.md` produced |
| `mapping_approved` | `source_target_mapping.md` produced |
| `specs_approved` | `specs.md` produced |
| `dbt_project_structure_approved` | dbt project scaffold generated |
| `unit_tests_approved` | `dbt_ut_audit_result_*.md` produced |
| `feature_branch_approved` | Feature branch pushed |
| `pr_to_develop_raised` | PR created against develop branch |

---

## Hard rules
- **Never proceed past a gate without an approval signal.** This is the most important rule.
- Never treat silence or timeout as approval.
- Never mark a gate as `APPROVED` on behalf of the user.
- If `REJECTED`: record the reason in `gate_log.md`, stop the workflow, explain what must change.
