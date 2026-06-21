-- =============================================================================
-- Audit Schema DDL
-- Run once per environment (DEV / PROD) before enabling on-run-start/end hooks.
-- Target: Snowflake  |  Database: SAMPLE_PROJECT
-- =============================================================================

-- Create dedicated AUDIT schema (isolated from BRONZE / SILVER / GOLD)
CREATE SCHEMA IF NOT EXISTS AUDIT;

-- ---------------------------------------------------------------------------
-- Table 1: DBT_BATCH_RUN_LOG
-- One row per dbt invocation. Populated by audit_batch_run_start (on-run-start)
-- and updated by audit_batch_run_end (on-run-end).
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS AUDIT.DBT_BATCH_RUN_LOG (
    BATCH_RUN_ID    VARCHAR(256)    NOT NULL,   -- LOCAL-<yyyymmddhhmmss> or dbt Cloud Run ID
    BATCH_NAME      VARCHAR(256),               -- dbt project name (e.g. DBT_PROJECT)
    STATUS          VARCHAR(50),                -- STARTED | SUCCESS | FAILED
    STARTED_AT      TIMESTAMP_NTZ,
    COMPLETED_AT    TIMESTAMP_NTZ,
    TOTAL_MODELS    NUMBER,
    MODELS_PASSED   NUMBER,
    MODELS_FAILED   NUMBER,
    FAILED_MODELS   VARIANT,                    -- [{model, error}, ...]
    TOTAL_TESTS     NUMBER,
    TESTS_PASSED    NUMBER,
    TESTS_FAILED    NUMBER,
    FAILED_TESTS    VARIANT,                    -- [{test, status}, ...]
    PRIMARY KEY (BATCH_RUN_ID)
);

-- ---------------------------------------------------------------------------
-- Table 2: RJCT_CTRL
-- One row per data-quality violation. Populated by the is_null generic test
-- (and any future custom tests that call populate_rcrd_rjct).
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS AUDIT.RJCT_CTRL (
    DB_NAME         VARCHAR(256),
    SCHEMA_NAME     VARCHAR(256),
    TABLE_NAME      VARCHAR(512),
    LAYER           VARCHAR(50),        -- BRONZE | SILVER | GOLD
    TEST_NAME       VARCHAR(256),       -- e.g. is_null_test
    ERROR_MSG       VARCHAR(1024),      -- human-readable violation description
    RUN_ID          VARCHAR(256),       -- matches BATCH_RUN_ID in DBT_BATCH_RUN_LOG
    BSNS_KEY        VARCHAR(512),       -- natural / business key of the violating row (if available)
    RAW_RECORD      VARIANT,            -- full JSON of the violating row (optional)
    CREATED_AT      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

-- ---------------------------------------------------------------------------
-- Operational queries (reference)
-- ---------------------------------------------------------------------------

-- Latest run summary
-- SELECT BATCH_RUN_ID, BATCH_NAME, STATUS, STARTED_AT, COMPLETED_AT,
--        TOTAL_MODELS, MODELS_FAILED, TOTAL_TESTS, TESTS_FAILED,
--        DATEDIFF('second', STARTED_AT, COMPLETED_AT) AS DURATION_SECS
-- FROM AUDIT.DBT_BATCH_RUN_LOG
-- ORDER BY STARTED_AT DESC
-- LIMIT 10;

-- All failed models from last 7 days
-- SELECT BATCH_RUN_ID, STARTED_AT, f.value:model::VARCHAR AS FAILED_MODEL,
--        f.value:error::VARCHAR AS ERROR_MESSAGE
-- FROM AUDIT.DBT_BATCH_RUN_LOG,
--      LATERAL FLATTEN(input => FAILED_MODELS) f
-- WHERE STATUS = 'FAILED'
--   AND STARTED_AT >= CURRENT_DATE - 7
-- ORDER BY STARTED_AT DESC;

-- All data quality rejections for a run
-- SELECT DB_NAME, SCHEMA_NAME, TABLE_NAME, LAYER, TEST_NAME, ERROR_MSG, BSNS_KEY
-- FROM AUDIT.RJCT_CTRL
-- WHERE RUN_ID = '<batch_run_id>'
-- ORDER BY CREATED_AT;
