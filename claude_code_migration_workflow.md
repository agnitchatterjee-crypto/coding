# Claude Code Workflow: SQL Server to dbt Snowflake Migration

This document turns [skill-a-thon-blueprint.txt](skill-a-thon-blueprint.txt) into an end-to-end Claude Code workflow that stops when the code is pushed to the `develop` branch.

## Goal

Automate a controlled migration from SQL Server to dbt on Snowflake using a staged Claude Code process with explicit validation gates, reusable agents, one-time tools, templates, and skills.

## Operating Principles

1. Do not infer missing connection or role details.
2. Stop at the first validation failure and ask for corrected input.
3. Require human approval after every major artifact.
4. Keep reusable logic in tools, templates, and skills.
5. Keep the final delivery scope limited to code merged or pushed to `develop`.

## End-to-End Workflow

```mermaid
flowchart TD
    A[Start] --> B[Collect src_connection.txt]
    B --> C[Validate source connection and roles]
    C -->|invalid| B
    C -->|valid| D[Collect tgt_connection.txt]
    D --> E[Validate target connection]
    E -->|invalid| D
    E -->|valid| F[Collect repo_connection.txt]
    F --> G[Validate repo details]
    G -->|invalid| F
    G -->|valid| H[Discover source artifacts]
    H --> I[Run source code analysis]
    I --> J[Run source performance analysis]
    J --> K[Human review gate 1]
    K -->|reject| H
    K -->|approve| L[Create source-to-target mapping]
    L --> M[Human review gate 2]
    M -->|reject| L
    M -->|approve| N[Generate specs.md]
    N --> O[Human review gate 3]
    O -->|reject| N
    O -->|approve| P[Generate dbt project]
    P --> Q[Create sample data]
    Q --> R[Run dbt unit tests]
    R --> S[Human review gate 4]
    S -->|reject| P
    S -->|approve| T[Create develop branch and feature branch]
    T --> U[Commit and push code to develop]
    U --> V[Stop]
```

## Agent Catalog

### 1. Connection Validator Agent

Purpose: validate `src_connection.txt`, `tgt_connection.txt`, `repo_connection.txt`, and source role access.

Responsibilities:

- Check that all required fields are present.
- Refuse to infer missing values.
- Trigger a user follow-up when connection or role data is incomplete.
- Confirm the source role can read metadata before any discovery step.

Inputs:

- `src_connection.txt`
- `tgt_connection.txt`
- `repo_connection.txt`

Outputs:

- Validation result
- Missing field list
- Corrective prompt for the user

### 2. Data Engineer Agent

Purpose: extract SQL Server artifacts and produce technical analysis inputs.

Responsibilities:

- Fetch tables, views, stored procedures, functions, schemas, synonyms, sequences, and indexes.
- Run SQL Server code analysis.
- Run SQL Server performance analysis.
- Create sample CSV data for bronze-table-aligned testing.
- Run dbt unit test orchestration.

Tools used:

- `information_fetch_sql_server.py`
- `sql_server_code_analysis.py`
- `sql_serverperf_analysis.py`
- `sample_data_creation.py`

Outputs:

- Source artifact inventory
- `source_code_analysis.md`
- `source_performance_analysis.md`
- Sample CSV files
- `dbt_ut_audit_result_<agent_name>_<llm_name>_<date>_<time>.md`

### 3. Documentation Agent

Purpose: convert technical findings into migration-ready specs.

Responsibilities:

- Produce source-to-target mapping.
- Create `specs.md` in the expected format.
- Keep the document aligned to `SPECS_TEMPLATE.md`.
- Preserve decisions and assumptions for human review.

Outputs:

- Source-to-target mapping document
- `specs.md`

### 4. dbt Build Agent

Purpose: generate the dbt project strictly from approved specs.

Responsibilities:

- Scaffold the dbt project.
- Build models, seeds, tests, macros, sources, and project config.
- Follow approved naming and transformation rules.
- Avoid any transformation not present in approved specs.

Outputs:

- dbt project files
- Model SQL
- YAML schema files
- Macros and tests

### 5. DevOps Agent

Purpose: manage branch creation, commit hygiene, and pushing to `develop`.

Responsibilities:

- Create or refresh the `develop` branch from `main`.
- Create a feature branch on top of `develop`.
- Commit with sufficiently descriptive messages.
- Push the feature branch and the resulting code path toward `develop`.

Stop condition:

- Do not continue into release or mainline promotion steps.

## Reusable One-Time Tools

These tools should exist once and be reused across migration runs.

### 1. `information_fetch_sql_server.py`

Purpose: inventory SQL Server metadata and extract artifacts needed for mapping.

Reusable behavior:

- Accept source connection details as parameters.
- Return structured artifact metadata.
- Write raw outputs to a stable artifacts folder.

### 2. `sql_server_code_analysis.py`

Purpose: detect code smells, anti-patterns, and maintainability issues in SQL Server stored procedures and functions.

Reusable behavior:

- Accept exported SQL artifacts.
- Emit a markdown summary with issues and priorities.

### 3. `sql_serverperf_analysis.py`

Purpose: identify performance risks in SQL Server code.

Reusable behavior:

- Flag expensive joins, scans, scalar UDF patterns, and indexing concerns.
- Emit a markdown summary with remediation hints.

### 4. `sample_data_creation.py`

Purpose: create CSV samples aligned to the bronze schema for dbt testing.

Reusable behavior:

- Generate deterministic sample records.
- Support reproducible seeds.
- Keep the output format compatible with dbt seed ingestion.

### 5. `git_branch_and_push.py` or equivalent DevOps helper

Purpose: standardize branch creation, commits, and push operations.

Reusable behavior:

- Enforce naming rules.
- Confirm the target branch is `develop`.
- Surface the final remote URL and commit SHA.

## Reusable Templates

Templates should be treated as versioned artifacts that each migration run can copy and fill in.

### Connection Templates

- `src_connection.txt`
- `tgt_connection.txt`
- `repo_connection.txt`

Required structure:

- Host / server
- Port
- Database / warehouse / schema where applicable
- Username or authentication mode
- Secret reference or secure handling note
- Role / permissions
- Validation status

### Analysis Templates

- `source_code_analysis.md`
- `source_performance_analysis.md`

Required structure:

- Scope
- Findings
- Severity
- Recommended remediations
- Approval note

### Mapping Template

- Source system object
- Target dbt model or Snowflake object
- Transformation rule
- Column-level lineage
- Open questions
- Human approval status

### `specs.md` Template

Must follow the repo’s `SPECS_TEMPLATE.md` format and include at minimum:

- Project overview
- Source inventory summary
- Target design
- Model-by-model specification
- Incremental vs full-refresh behavior
- Testing expectations
- Deployment assumptions

### dbt Test Audit Template

- `dbt_ut_audit_result_<agent_name>_<llm_name>_<date in ddmmyyyy>_<time in hh24mmss>.md`

Required structure:

- Test objective
- Test cases executed
- Expected vs actual result
- Failures and root cause
- Approval status

## Reusable Skills

Skills should encapsulate repeatable reasoning and validation rules so Claude Code can use them consistently.

### 1. Connection Validation Skill

Handles:

- Missing source or target fields
- Invalid repo credentials or repo URL
- Source role access checks

### 2. Source Discovery Skill

Handles:

- Artifact enumeration
- Metadata capture
- Dependency tracing across procedures, functions, and views

### 3. Source Analysis Skill

Handles:

- Functional code quality checks
- Performance risk detection
- Structured markdown reporting

### 4. Mapping and Spec Skill

Handles:

- Source-to-target translation
- dbt design decisions
- Spec generation from approved analysis

### 5. dbt Implementation Skill

Handles:

- Model scaffolding
- Schema and test file generation
- Macro reuse decisions
- dbt project conventions

### 6. QA and Release Skill

Handles:

- Sample data generation
- Unit test audit creation
- Branch readiness checks
- Push-to-develop confirmation

## Suggested Folder Layout

```text
.
├── claude_code_migration_workflow.md
├── agents/
├── tools/
├── templates/
├── skills/
├── artifacts/
├── src_connection.txt
├── tgt_connection.txt
└── repo_connection.txt
```

## Recommended Execution Order for Claude Code

1. Load the blueprint and this workflow document.
2. Ask for missing connection files before any analysis.
3. Validate the source role before discovery.
4. Run artifact discovery and both analyses.
5. Pause for human approval.
6. Generate source-to-target mapping.
7. Pause for human approval.
8. Generate `specs.md`.
9. Pause for human approval.
10. Build the dbt project from approved specs.
11. Create sample data and run dbt unit tests.
12. Pause for human approval.
13. Create or refresh the `develop` branch.
14. Create the feature branch.
15. Commit and push the code path to `develop`.
16. Stop.

## Out of Scope

- Promotion beyond `develop`
- Production release management
- Main branch merge automation
- Secrets storage implementation

## Short Summary

The workflow is a gated Claude Code pipeline with four core agent groups, a small set of reusable tools, versioned templates for every approval artifact, and skills that keep validation and transformation logic consistent. It intentionally stops at pushing code to `develop`.