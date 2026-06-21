# Skill: dbt Unit Testing

## When to use
Load this skill when the data_engineer agent is about to write or execute unit tests
and produce the `dbt_ut_audit_result_*.md` file.

---

## Audit file naming
```
dbt_ut_audit_result_<agent_name>_<llm_name>_<ddmmyyyy>_<hh24mmss>.md
```
Example: `dbt_ut_audit_result_data_engineer_claude-sonnet-4-6_20062026_143022.md`

---

## Audit file structure

```markdown
# dbt Unit Test Audit Results

| Field | Value |
|-------|-------|
| Agent | data_engineer |
| LLM | <llm_name> |
| Run date | <ddmmyyyy> |
| Run time | <hh24mmss> UTC |
| dbt project | <project_name> |
| Full refresh run | PASS / FAIL |
| Incremental run | PASS / FAIL |
| Total tests | <n> |
| Passed | <n> |
| Failed | <n> |
| Warnings | <n> |

---

## Test Results

| Test ID | Category | Model | Test name | Result | Detail |
|---------|----------|-------|-----------|--------|--------|
| UT-001 | Count match | | | PASS/FAIL/WARN | |
...
```

---

## Required test categories and checks

### UT-001 — Bronze to gold count match
- For each gold model, compare `SELECT COUNT(*)` to its source bronze table count.
- Tolerance: counts must match within 0% for full-refresh; within 1% for incremental.
- **SQL pattern:**
```sql
-- dbt test file: tests/test_count_match_<entity>.sql
WITH bronze_count AS (
    SELECT COUNT(*) AS cnt FROM {{ ref('bronze_<schema>_<table>') }}
),
gold_count AS (
    SELECT COUNT(*) AS cnt FROM {{ ref('gold_<domain>_<fact>') }}
)
SELECT 'COUNT_MISMATCH' AS test_failure
FROM bronze_count b, gold_count g
WHERE ABS(b.cnt - g.cnt) > 0
```

### UT-002 — Sum of numeric columns bronze to gold
- For every numeric column that passes through unchanged, `SUM(bronze.col) = SUM(gold.col)`.
- **SQL pattern:**
```sql
WITH b AS (SELECT SUM(<col>) AS s FROM {{ ref('bronze_...') }}),
     g AS (SELECT SUM(<col>) AS s FROM {{ ref('gold_...') }})
SELECT 'SUM_MISMATCH_<col>' FROM b, g WHERE b.s <> g.s
```

### UT-003 — Join cardinality (no fan-out)
- For every silver model that joins two bronze models, verify the output row count ≤
  the larger input row count (no fan-out due to 1:many join mistake).
- **SQL pattern:**
```sql
SELECT 'JOIN_FANOUT' FROM (
    SELECT COUNT(*) AS silver_cnt FROM {{ ref('silver_...') }}
) s,
(
    SELECT COUNT(*) AS bronze_cnt FROM {{ ref('bronze_...') }}
) b
WHERE s.silver_cnt > b.bronze_cnt * 1.05  -- 5% tolerance
```

### UT-004 — Null validation on key columns
- Every surrogate key column: zero nulls.
- Every natural key column: zero nulls.
- Every NOT NULL source column: zero nulls in bronze.
- Use dbt generic test `not_null` in `_schema.yml`.
- Also add a singular SQL test for audit visibility:
```sql
-- tests/test_null_surrogate_keys.sql
SELECT 'NULL_SK' AS failure, model_name, COUNT(*) AS null_count
FROM (
    SELECT 'silver_<entity>' AS model_name, sk_<entity> FROM {{ ref('silver_<entity>') }}
    WHERE sk_<entity> IS NULL
) t
GROUP BY 1, 2
HAVING null_count > 0
```

### UT-005 — Surrogate key uniqueness
- Every surrogate key: zero duplicates.
- Use dbt generic test `unique` in `_schema.yml`.
- Singular SQL test:
```sql
-- tests/test_duplicate_surrogate_keys.sql
SELECT sk_<entity>, COUNT(*) AS cnt
FROM {{ ref('silver_<entity>') }}
GROUP BY 1
HAVING cnt > 1
```

### UT-006 — Date format standards
- All DATE columns must be castable to `DATE`.
- All TIMESTAMP columns must be castable to `TIMESTAMP_NTZ`.
- **SQL pattern:**
```sql
SELECT 'INVALID_DATE_<col>' FROM {{ ref('<model>') }}
WHERE TRY_TO_DATE(<col>::VARCHAR) IS NULL AND <col> IS NOT NULL
```

### UT-007 — End-to-end full-refresh run
```bash
dbt run --full-refresh --profiles-dir . --project-dir dbt_project/
```
- Must complete with exit code 0.
- All models must show status `OK`.
- Capture `dbt run` stdout in the audit MD.

### UT-008 — End-to-end incremental run
```bash
dbt run --profiles-dir . --project-dir dbt_project/
```
- Must complete with exit code 0.
- Incremental models must show `OK (incremental)`.
- Capture `dbt run` stdout in the audit MD.

### UT-009 — Batch Run Audit Log Verification
- After every `dbt run`, confirm that a row was written to `AUDIT.DBT_BATCH_RUN_LOG`.
- Verify STATUS is `SUCCESS` (not `STARTED` or `FAILED`).
- Verify TOTAL_MODELS, MODELS_PASSED match the expected model count for the run.
- **SQL verification pattern:**
```sql
-- Run in Snowflake after dbt run completes
SELECT BATCH_RUN_ID, BATCH_NAME, STATUS,
       TOTAL_MODELS, MODELS_PASSED, MODELS_FAILED,
       TOTAL_TESTS,  TESTS_PASSED,  TESTS_FAILED,
       DATEDIFF('second', STARTED_AT, COMPLETED_AT) AS DURATION_SECS
FROM AUDIT.DBT_BATCH_RUN_LOG
ORDER BY STARTED_AT DESC
LIMIT 5;
```
- Expected result: STATUS = `SUCCESS`, MODELS_FAILED = 0, TESTS_FAILED = 0.
- If STATUS = `STARTED` the on-run-end hook did not fire (investigate dbt hook config).
- If STATUS = `FAILED`, query `FAILED_MODELS` and `FAILED_TESTS` VARIANT columns:
```sql
SELECT f.value:model::VARCHAR AS model, f.value:error::VARCHAR AS error
FROM AUDIT.DBT_BATCH_RUN_LOG,
     LATERAL FLATTEN(input => FAILED_MODELS) f
WHERE BATCH_RUN_ID = '<run_id>';
```

### UT-010 — Test Rejection Log Verification (RJCT_CTRL)
- After `dbt test`, confirm that `AUDIT.RJCT_CTRL` was written to by `is_null` tests.
- On clean seed data, expect 0 rejection rows (no NULLs in key columns).
- The absence of rows is the passing condition; it confirms the test ran AND found no violations.
- **SQL verification pattern:**
```sql
-- All rejections for the latest run
SELECT DB_NAME, SCHEMA_NAME, TABLE_NAME, LAYER, TEST_NAME, ERROR_MSG,
       BSNS_KEY, CREATED_AT
FROM AUDIT.RJCT_CTRL
ORDER BY CREATED_AT DESC
LIMIT 20;

-- Count per test per model
SELECT TABLE_NAME, TEST_NAME, COUNT(*) AS violation_count
FROM AUDIT.RJCT_CTRL
GROUP BY 1, 2
ORDER BY 3 DESC;
```
- If violations exist: record them in the audit MD under UT-010 FAIL with full query output.
- Violations in RJCT_CTRL are data issues — do **not** modify model SQL to suppress them.

---

## Failure handling
- Any FAIL in UT-001 through UT-010 must be recorded with the full SQL output.
- UT-007 or UT-008 exit code ≠ 0: record dbt logs verbatim, mark run FAIL.
- Do **not** modify any model to make a test pass — record the failure and surface it at
  the human gate.

---

## Hard rules
- Run all 10 test categories. Do not skip any.
- A WARN is not a PASS. Treat all warnings as requiring human review.
- The audit MD is immutable once written — do not retroactively edit results.
- Always run `analyses/audit_ddl.sql` in Snowflake before the first dbt run in a new environment.

