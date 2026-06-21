# SQL Server → Snowflake / dbt Migration Framework

## Overview
This project automates the end-to-end migration of SQL Server artefacts to a Snowflake-backed dbt
project. All work terminates when the generated dbt code is pushed to the `develop` branch via a
feature branch and a pull request is raised.

## Agents defined in this project
Each agent lives in `agents/<name>.md`. Claude Code must read the relevant agent file before
executing any step in that phase.

| Agent | File | Responsibility |
|---|---|---|
| connection_validator | agents/connection_validator.md | Validate src / tgt / repo connections and SQL Server role permissions |
| data_engineer | agents/data_engineer.md | Extract metadata, analyse source code & performance, build dbt project, run unit tests |
| documentation | agents/documentation.md | Produce source-to-target mapping and specs.md |
| devops | agents/devops.md | Git branching, commit, push, PR creation |

## Reusable tools (Python scripts)
All tools live in `tools/`. They are invoked via `python tools/<script>.py` with arguments.

| Tool | Purpose |
|---|---|
| validate_connection.py | Generic connection tester (SQL Server, Snowflake, Git) |
| check_role_permissions.py | Verify SQL Server login has metadata-read grants |
| information_fetch_sql_server.py | Pull all artefact metadata from SQL Server |
| sql_server_code_analysis.py | Static analysis of SPs and functions |
| sql_server_perf_analysis.py | Performance anti-pattern scan of SPs and functions |
| sample_data_creation.py | Generate CSV sample rows from bronze table schemas |
| git_operations.py | Create branches, commit, push, open PRs |

## Reusable templates
All templates live in `templates/`.

| Template | Purpose |
|---|---|
| src_connection.txt | Source connection file format |
| tgt_connection.txt | Target connection file format |
| repo_connection.txt | Repo connection file format |
| SPECS_TEMPLATE.md | dbt project specification format |
| src_tgt_mapping_template.md | Source-to-target mapping format |

## Reusable skills
All skills live in `skills/`.

| Skill | Purpose |
|---|---|
| dbt_project_skill.md | Rules for generating a compliant dbt project from specs.md |
| dbt_unit_test_skill.md | Rules for writing dbt unit tests and populating audit MD |
| branch_naming_skill.md | Naming convention for feature branches |
| human_gate_skill.md | Standard pattern for all human-in-the-loop checkpoints |

## Execution order
Claude Code must follow this sequence and **never skip a human gate**.

```
Phase 1 — Validate
  1.  Read agents/connection_validator.md
  2.  Validate src_connection.txt   → tools/validate_connection.py
  3.  Validate tgt_connection.txt   → tools/validate_connection.py
  4.  Validate repo_connection.txt  → tools/validate_connection.py
  5.  Check SQL Server role         → tools/check_role_permissions.py
  ⏸  HUMAN GATE — fix and retry if any check fails

Phase 2 — Extract & Analyse
  6.  Read agents/data_engineer.md
  7.  Fetch all SQL Server artefacts → tools/information_fetch_sql_server.py
  8.  Code analysis                  → tools/sql_server_code_analysis.py  → source_code_analysis.md
  9.  Performance analysis           → tools/sql_server_perf_analysis.py  → source_performance_analysis.md
  ⏸  HUMAN GATE — validate source_code_analysis.md
  ⏸  HUMAN GATE — validate source_performance_analysis.md

Phase 3 — Design
  10. Read agents/documentation.md
  11. Produce source-to-target mapping (templates/src_tgt_mapping_template.md)
  ⏸  HUMAN GATE — validate mapping
  12. Produce specs.md (templates/SPECS_TEMPLATE.md)
  ⏸  HUMAN GATE — validate specs.md

Phase 4 — Build
  13. Read agents/data_engineer.md + skills/dbt_project_skill.md
  14. Generate dbt project from approved specs.md
  ⏸  HUMAN GATE — validate dbt project structure
  15. Generate sample data → tools/sample_data_creation.py
  16. Run unit tests (skills/dbt_unit_test_skill.md) → dbt_ut_audit_result_*.md
  ⏸  HUMAN GATE — validate unit test results

Phase 5 — Push
  17. Read agents/devops.md + skills/branch_naming_skill.md
  18. Create develop branch from main
  19. Create feature branch from develop
  20. Commit with structured message
  ⏸  HUMAN GATE — validate feature branch
  21. Create PR to develop branch
  ⏸  HUMAN GATE — final approval
```

## Hard rules
- **Never infer missing connection fields.** Ask the user and help edit the relevant `.txt` file.
- **Never proceed past a human gate without explicit user confirmation.**
- **Never skip the permission check.** If SQL Server login lacks metadata grants, stop and raise.
- All output `.md` files are written to the project root unless stated otherwise.
