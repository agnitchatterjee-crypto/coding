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
  16a. Provision audit tables in Snowflake (one-time per environment):
       Run analyses/audit_ddl.sql directly against Snowflake to create:
         - AUDIT.DBT_BATCH_RUN_LOG  (one row per dbt invocation)
         - AUDIT.RJCT_CTRL          (one row per data-quality violation)
  16b. Run unit tests (skills/dbt_unit_test_skill.md) → dbt_ut_audit_result_*.md
       dbt run-start hook  → inserts STARTED row into AUDIT.DBT_BATCH_RUN_LOG
       dbt test            → is_null generic tests write violations to AUDIT.RJCT_CTRL
       dbt run-end hook    → updates row with STATUS, model/test counts, failure JSON
  ⏸  HUMAN GATE — validate unit test results
  ⏸  HUMAN GATE — inspect AUDIT.DBT_BATCH_RUN_LOG and AUDIT.RJCT_CTRL in Snowflake

Phase 5 — Push
  17. Read agents/devops.md + skills/branch_naming_skill.md
  18. Create develop branch from main
  19. Create feature branch from develop
  20. Commit with structured message
  ⏸  HUMAN GATE — validate feature branch
  21. Create PR to develop branch
  ⏸  HUMAN GATE — final approval

Phase 6 — Document (runs after PR #21 is approved and merged to develop)
  22. Read agents/documentation.md
  23. Produce final migration summary → migration_summary_<ddmmyyyy>.md

        The summary must tell the complete end-to-end story of the migration.
        Every artefact listed must include: file path (relative to project root),
        how it was created (tool / agent / manual), and a one-line purpose.

        Required sections (in order):

        ### 1. Executive Summary
          - Source system (SQL Server instance, database, schema)
          - Target system (Snowflake account, database, schemas: RAW/BRONZE/SILVER/GOLD)
          - Migration run date and duration
          - Agent roster and LLM used per agent
          - Overall outcome (PASS / FAIL) with one-sentence verdict

        ### 2. Phase-by-Phase Achievement Log
          For every phase (1–5) list:
          - What was done
          - Which agent executed it
          - Which tool or skill was used
          - Output artefact(s) produced (with file path links)
          - Human gate outcome (APPROVED / N/A)

          | Phase | Description | Agent | Tool / Skill | Output artefact | Gate |
          |-------|-------------|-------|--------------|-----------------|------|
          | 1 — Validate | Connection + role checks | connection_validator | validate_connection.py, check_role_permissions.py | (none persisted) | APPROVED |
          | 2 — Extract & Analyse | Metadata fetch, code + perf analysis | data_engineer | information_fetch_sql_server.py, sql_server_code_analysis.py, sql_server_perf_analysis.py | source_code_analysis.md, source_performance_analysis.md | APPROVED |
          | 3 — Design | Mapping + specs | documentation | (agent reasoning) | src_tgt_mapping.md, specs.md | APPROVED |
          | 4 — Build | dbt project generation + unit tests | data_engineer | dbt_project_skill.md, dbt_unit_test_skill.md, sample_data_creation.py | DBT_PROJECT/** (all models, tests, seeds), dbt_ut_audit_result_*.md | APPROVED |
          | 5 — Push | Branch, commit, PR | devops | git_operations.py, branch_naming_skill.md | feature branch, PR | APPROVED |

        ### 3. Source Artefacts Inventory
          List every SQL Server object extracted, with:
          - Object name and type (table / SP / function / view)
          - Row count (if table)
          - Source schema
          - How extracted (information_fetch_sql_server.py)
          - Corresponding dbt model(s) it maps to

        ### 4. dbt Project Artefact Map
          For every file inside DBT_PROJECT/ that was created or modified, list:
          - Relative path
          - Layer (RAW / BRONZE / SILVER / GOLD / macro / test / seed / skill / tool / config)
          - Created by (agent + tool/skill name)
          - Purpose

          Minimum coverage:
          - All models (models/bronze/*, models/silver/*, models/gold/*)
          - All schema.yml files
          - All singular test SQL files (tests/*.sql)
          - All seed CSV files (seeds/*.csv)
          - All macros (macros/*.sql)
          - dbt_project.yml, profiles.yml (note: gitignored), packages.yml
          - All tools (tools/*.py)
          - All skills (skills/*.md)
          - All agent files (agents/*.md)
          - All templates (templates/*)
          - Source SQL files (source_sql/*.sql)
          - CLAUDE.md, settings.json
          - This summary file itself

        ### 5. Unit Test Results Summary
          - Link to: dbt_ut_audit_result_*.md
          - Table of all 8 UT categories with pass/fail counts (copy from audit MD)
          - Any issues encountered and how they were resolved

        ### 6. Source-to-Target Lineage
          End-to-end lineage for every entity (customers, orders, order_items, payments, products):
          SQL Server table → bronze model → silver model → gold dimension/fact
          Include the transformation logic applied at each hop (e.g. "added surrogate key via MD5",
          "filtered soft-deletes", "aggregated to daily grain").

        ### 7. Infrastructure & Configuration Changes
          - Snowflake objects created (schemas, warehouses, roles used)
          - dbt packages installed (name + version)
          - Macros added and why (e.g. generate_schema_name.sql — prevents schema prefixing)
          - Git repo changes (branches created, PRs raised with PR numbers and URLs)
          - .gitignore additions (profiles.yml, seeds/*.csv — and why)

        ### 8. Known Issues & Deferred Items
          For each issue: description, root cause, resolution or workaround, status (RESOLVED / DEFERRED)

        ### 9. Approval Record
          | Item | Detail |
          |------|--------|
          | Feature branch | feature_<agent>_<llm>_<date>_<time> |
          | PR number | #N |
          | PR URL | https://github.com/... |
          | Merged to | develop |
          | Merge date | <date> |
          | Approver | <name or "self-approved"> |
          | Migration summary committed | Yes / No |

  ⏸  HUMAN GATE — validate migration_summary_<ddmmyyyy>.md
  24. Commit migration_summary_<ddmmyyyy>.md to develop (direct commit, no new feature branch)
```

## Hard rules
- **Never infer missing connection fields.** Ask the user and help edit the relevant `.txt` file.
- **Never proceed past a human gate without explicit user confirmation.**
- **Never skip the permission check.** If SQL Server login lacks metadata grants, stop and raise.
- All output `.md` files are written to the project root unless stated otherwise.
