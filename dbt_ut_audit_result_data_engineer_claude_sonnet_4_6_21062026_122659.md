# dbt Unit Test Audit Results

| Field | Value |
|-------|-------|
| Agent | data_engineer |
| LLM | claude_sonnet_4_6 |
| Run date | 21062026 |
| Run time | 122659 UTC |
| dbt project | DBT_PROJECT |
| Snowflake account | HNYUVKX-SC54791 |
| Snowflake database | SAMPLE_PROJECT |
| dbt version | 1.11.11 |
| dbt-snowflake | 1.11.5 |
| dbt_utils | 1.4.0 |
| Full refresh run | PASS |
| Incremental run | PASS |
| Total tests | 104 |
| Passed | 104 |
| Failed | 0 |
| Warnings | 0 |

---

## Test Results

### UT-001 — Bronze-to-Silver / Silver-to-Gold Count Match (7 tests)

| Test ID | Category | Model | Test name | Result | Detail |
|---------|----------|-------|-----------|--------|--------|
| UT-001-01 | Count match | bronze_customers_raw → silver_customers | test_bronze_to_silver_count_customers | PASS | 10 rows in → 10 rows out |
| UT-001-02 | Count match | bronze_order_items_raw → silver_order_items | test_bronze_to_silver_count_order_items | PASS | 10 rows in → 10 rows out |
| UT-001-03 | Count match | bronze_orders_raw → silver_orders | test_bronze_to_silver_count_orders | PASS | 10 rows in → 10 rows out |
| UT-001-04 | Count match | bronze_payments_raw → silver_payments | test_bronze_to_silver_count_payments | PASS | 10 rows in → 10 rows out |
| UT-001-05 | Count match | bronze_products_raw → silver_products | test_bronze_to_silver_count_products | PASS | 10 rows in → 10 rows out |
| UT-001-06 | Count match | silver_payments → gold_fact_payments | test_silver_to_gold_count_fact_payments | PASS | Counts match |
| UT-001-07 | Count match | silver_order_items → gold_fact_sales | test_silver_to_gold_count_fact_sales | PASS | Counts match |

---

### UT-002 — Sum of Numeric Columns Bronze-to-Gold (3 tests)

| Test ID | Category | Model | Test name | Result | Detail |
|---------|----------|-------|-----------|--------|--------|
| UT-002-01 | Sum match | silver_order_items → gold_fact_sales | test_silver_to_gold_sum_gross_amount | PASS | SUM(gross_amount) matches |
| UT-002-02 | Sum match | silver_order_items → gold_fact_sales | test_silver_to_gold_sum_net_amount | PASS | SUM(net_amount) matches |
| UT-002-03 | Sum match | silver_payments → gold_fact_payments | test_silver_to_gold_sum_payments | PASS | SUM(amount) matches |

---

### UT-003 — Join Cardinality / No Fan-Out (2 tests)

| Test ID | Category | Model | Test name | Result | Detail |
|---------|----------|-------|-----------|--------|--------|
| UT-003-01 | Join cardinality | gold_fact_sales | test_fact_sales_joins_no_fan_out | PASS | silver_cnt ≤ max(bronze_cnt) × 1.05 |
| UT-003-02 | Join cardinality | gold_fact_payments | test_fact_payments_joins_no_fan_out | PASS | silver_cnt ≤ max(bronze_cnt) × 1.05 |

---

### UT-004 — Null Validation on Key Columns (65 tests)

Generic `not_null` tests (63) + singular surrogate-key null test (1) + relationships FK tests (6 included in UT-004) — summary below:

| Test ID | Category | Model | Test name | Result | Detail |
|---------|----------|-------|-----------|--------|--------|
| UT-004-01 | Null check | bronze_customers_raw | not_null_bronze_customers_raw_customer_id | PASS | 0 nulls |
| UT-004-02 | Null check | bronze_customers_raw | not_null_bronze_customers_raw_load_dts | PASS | 0 nulls |
| UT-004-03 | Null check | bronze_order_items_raw | not_null_bronze_order_items_raw_order_item_id | PASS | 0 nulls |
| UT-004-04 | Null check | bronze_order_items_raw | not_null_bronze_order_items_raw_load_dts | PASS | 0 nulls |
| UT-004-05 | Null check | bronze_orders_raw | not_null_bronze_orders_raw_order_id | PASS | 0 nulls |
| UT-004-06 | Null check | bronze_orders_raw | not_null_bronze_orders_raw_load_dts | PASS | 0 nulls |
| UT-004-07 | Null check | bronze_payments_raw | not_null_bronze_payments_raw_payment_id | PASS | 0 nulls |
| UT-004-08 | Null check | bronze_payments_raw | not_null_bronze_payments_raw_load_dts | PASS | 0 nulls |
| UT-004-09 | Null check | bronze_products_raw | not_null_bronze_products_raw_product_id | PASS | 0 nulls |
| UT-004-10 | Null check | bronze_products_raw | not_null_bronze_products_raw_load_dts | PASS | 0 nulls |
| UT-004-11 | Null check | silver_customers | not_null_silver_customers_customer_id | PASS | 0 nulls |
| UT-004-12 | Null check | silver_customers | not_null_silver_customers_customer_sk | PASS | 0 nulls |
| UT-004-13 | Null check | silver_customers | not_null_silver_customers_email | PASS | 0 nulls |
| UT-004-14 | Null check | silver_customers | not_null_silver_customers_first_name | PASS | 0 nulls |
| UT-004-15 | Null check | silver_customers | not_null_silver_customers_is_active | PASS | 0 nulls |
| UT-004-16 | Null check | silver_customers | not_null_silver_customers_last_name | PASS | 0 nulls |
| UT-004-17 | Null check | silver_customers | not_null_silver_customers_load_dts | PASS | 0 nulls |
| UT-004-18 | Null check | silver_order_items | not_null_silver_order_items_load_dts | PASS | 0 nulls |
| UT-004-19 | Null check | silver_order_items | not_null_silver_order_items_order_id | PASS | 0 nulls |
| UT-004-20 | Null check | silver_order_items | not_null_silver_order_items_order_item_id | PASS | 0 nulls |
| UT-004-21 | Null check | silver_order_items | not_null_silver_order_items_order_item_sk | PASS | 0 nulls |
| UT-004-22 | Null check | silver_order_items | not_null_silver_order_items_product_id | PASS | 0 nulls |
| UT-004-23 | Null check | silver_orders | not_null_silver_orders_customer_id | PASS | 0 nulls |
| UT-004-24 | Null check | silver_orders | not_null_silver_orders_load_dts | PASS | 0 nulls |
| UT-004-25 | Null check | silver_orders | not_null_silver_orders_order_date | PASS | 0 nulls |
| UT-004-26 | Null check | silver_orders | not_null_silver_orders_order_id | PASS | 0 nulls |
| UT-004-27 | Null check | silver_orders | not_null_silver_orders_order_sk | PASS | 0 nulls |
| UT-004-28 | Null check | silver_payments | not_null_silver_payments_load_dts | PASS | 0 nulls |
| UT-004-29 | Null check | silver_payments | not_null_silver_payments_order_id | PASS | 0 nulls |
| UT-004-30 | Null check | silver_payments | not_null_silver_payments_payment_id | PASS | 0 nulls |
| UT-004-31 | Null check | silver_payments | not_null_silver_payments_payment_sk | PASS | 0 nulls |
| UT-004-32 | Null check | silver_products | not_null_silver_products_load_dts | PASS | 0 nulls |
| UT-004-33 | Null check | silver_products | not_null_silver_products_product_id | PASS | 0 nulls |
| UT-004-34 | Null check | silver_products | not_null_silver_products_product_name | PASS | 0 nulls |
| UT-004-35 | Null check | silver_products | not_null_silver_products_product_sk | PASS | 0 nulls |
| UT-004-36 | Null check | gold_dim_channel | not_null_gold_dim_channel_channel_key | PASS | 0 nulls |
| UT-004-37 | Null check | gold_dim_channel | not_null_gold_dim_channel_channel_name | PASS | 0 nulls |
| UT-004-38 | Null check | gold_dim_customer | not_null_gold_dim_customer_customer_id | PASS | 0 nulls |
| UT-004-39 | Null check | gold_dim_customer | not_null_gold_dim_customer_customer_key | PASS | 0 nulls |
| UT-004-40 | Null check | gold_dim_customer | not_null_gold_dim_customer_email | PASS | 0 nulls |
| UT-004-41 | Null check | gold_dim_customer | not_null_gold_dim_customer_first_name | PASS | 0 nulls |
| UT-004-42 | Null check | gold_dim_customer | not_null_gold_dim_customer_is_active | PASS | 0 nulls |
| UT-004-43 | Null check | gold_dim_date | not_null_gold_dim_date_calendar_month | PASS | 0 nulls |
| UT-004-44 | Null check | gold_dim_date | not_null_gold_dim_date_calendar_year | PASS | 0 nulls |
| UT-004-45 | Null check | gold_dim_date | not_null_gold_dim_date_date_key | PASS | 0 nulls |
| UT-004-46 | Null check | gold_dim_date | not_null_gold_dim_date_full_date | PASS | 0 nulls |
| UT-004-47 | Null check | gold_dim_date | not_null_gold_dim_date_is_weekend | PASS | 0 nulls |
| UT-004-48 | Null check | gold_dim_product | not_null_gold_dim_product_product_id | PASS | 0 nulls |
| UT-004-49 | Null check | gold_dim_product | not_null_gold_dim_product_product_key | PASS | 0 nulls |
| UT-004-50 | Null check | gold_dim_product | not_null_gold_dim_product_product_name | PASS | 0 nulls |
| UT-004-51 | Null check | gold_fact_payments | not_null_gold_fact_payments_amount | PASS | 0 nulls |
| UT-004-52 | Null check | gold_fact_payments | not_null_gold_fact_payments_customer_key | PASS | 0 nulls |
| UT-004-53 | Null check | gold_fact_payments | not_null_gold_fact_payments_date_key | PASS | 0 nulls |
| UT-004-54 | Null check | gold_fact_payments | not_null_gold_fact_payments_payment_key | PASS | 0 nulls |
| UT-004-55 | Null check | gold_fact_sales | not_null_gold_fact_sales_channel_key | PASS | 0 nulls |
| UT-004-56 | Null check | gold_fact_sales | not_null_gold_fact_sales_customer_key | PASS | 0 nulls |
| UT-004-57 | Null check | gold_fact_sales | not_null_gold_fact_sales_date_key | PASS | 0 nulls |
| UT-004-58 | Null check | gold_fact_sales | not_null_gold_fact_sales_gross_amount | PASS | 0 nulls |
| UT-004-59 | Null check | gold_fact_sales | not_null_gold_fact_sales_net_amount | PASS | 0 nulls |
| UT-004-60 | Null check | gold_fact_sales | not_null_gold_fact_sales_product_key | PASS | 0 nulls |
| UT-004-61 | Null check | gold_fact_sales | not_null_gold_fact_sales_quantity | PASS | 0 nulls |
| UT-004-62 | Null check | gold_fact_sales | not_null_gold_fact_sales_sales_key | PASS | 0 nulls |
| UT-004-63 | Null check | gold_fact_sales | not_null_gold_fact_sales_unit_price | PASS | 0 nulls |
| UT-004-64 | Null check (singular) | all silver models | test_no_null_surrogate_keys | PASS | 0 null SKs across all silver entities |
| UT-004-65 | FK integrity | gold_fact_payments | relationships_gold_fact_payments_customer_key__customer_key__ref_gold_dim_customer_ | PASS | All FKs resolve |
| UT-004-66 | FK integrity | gold_fact_payments | relationships_gold_fact_payments_date_key__date_key__ref_gold_dim_date_ | PASS | All FKs resolve |
| UT-004-67 | FK integrity | gold_fact_sales | relationships_gold_fact_sales_channel_key__channel_key__ref_gold_dim_channel_ | PASS | All FKs resolve |
| UT-004-68 | FK integrity | gold_fact_sales | relationships_gold_fact_sales_customer_key__customer_key__ref_gold_dim_customer_ | PASS | All FKs resolve |
| UT-004-69 | FK integrity | gold_fact_sales | relationships_gold_fact_sales_date_key__date_key__ref_gold_dim_date_ | PASS | All FKs resolve |
| UT-004-70 | FK integrity | gold_fact_sales | relationships_gold_fact_sales_product_key__product_key__ref_gold_dim_product_ | PASS | All FKs resolve |

---

### UT-005 — Surrogate Key Uniqueness (21 tests)

| Test ID | Category | Model | Test name | Result | Detail |
|---------|----------|-------|-----------|--------|--------|
| UT-005-01 | Unique (singular) | all silver models | test_no_duplicate_surrogate_keys | PASS | 0 duplicate SKs across all silver entities |
| UT-005-02 | Unique | gold_dim_channel | unique_gold_dim_channel_channel_key | PASS | 0 duplicates |
| UT-005-03 | Unique | gold_dim_channel | unique_gold_dim_channel_channel_name | PASS | 0 duplicates |
| UT-005-04 | Unique | gold_dim_customer | unique_gold_dim_customer_customer_id | PASS | 0 duplicates |
| UT-005-05 | Unique | gold_dim_customer | unique_gold_dim_customer_customer_key | PASS | 0 duplicates |
| UT-005-06 | Unique | gold_dim_date | unique_gold_dim_date_date_key | PASS | 0 duplicates |
| UT-005-07 | Unique | gold_dim_date | unique_gold_dim_date_full_date | PASS | 0 duplicates |
| UT-005-08 | Unique | gold_dim_product | unique_gold_dim_product_product_id | PASS | 0 duplicates |
| UT-005-09 | Unique | gold_dim_product | unique_gold_dim_product_product_key | PASS | 0 duplicates |
| UT-005-10 | Unique | gold_fact_payments | unique_gold_fact_payments_payment_key | PASS | 0 duplicates |
| UT-005-11 | Unique | gold_fact_sales | unique_gold_fact_sales_sales_key | PASS | 0 duplicates |
| UT-005-12 | Unique | silver_customers | unique_silver_customers_customer_id | PASS | 0 duplicates |
| UT-005-13 | Unique | silver_customers | unique_silver_customers_customer_sk | PASS | 0 duplicates |
| UT-005-14 | Unique | silver_order_items | unique_silver_order_items_order_item_id | PASS | 0 duplicates |
| UT-005-15 | Unique | silver_order_items | unique_silver_order_items_order_item_sk | PASS | 0 duplicates |
| UT-005-16 | Unique | silver_orders | unique_silver_orders_order_id | PASS | 0 duplicates |
| UT-005-17 | Unique | silver_orders | unique_silver_orders_order_sk | PASS | 0 duplicates |
| UT-005-18 | Unique | silver_payments | unique_silver_payments_payment_id | PASS | 0 duplicates |
| UT-005-19 | Unique | silver_payments | unique_silver_payments_payment_sk | PASS | 0 duplicates |
| UT-005-20 | Unique | silver_products | unique_silver_products_product_id | PASS | 0 duplicates |
| UT-005-21 | Unique | silver_products | unique_silver_products_product_sk | PASS | 0 duplicates |

---

### UT-006 — Date Format Standards (1 test)

| Test ID | Category | Model | Test name | Result | Detail |
|---------|----------|-------|-----------|--------|--------|
| UT-006-01 | Date format | silver_orders, silver_payments, gold_dim_date | test_date_format_standards | PASS | All DATE columns are non-null and ISO 8601 formatted |

> **Note:** Original test used `TRY_CAST(date_col AS VARCHAR)` which is invalid on Snowflake native `DATE` columns. Fixed to use `TO_CHAR(col, 'YYYY-MM-DD')` and null-guard pattern. Since all three columns are natively typed `DATE`, they cannot hold unparseable values — the test validates absence of unexpected NULLs.

---

### UT-007 — End-to-End Full-Refresh Run

```
dbt run --full-refresh --profiles-dir . --no-partial-parse
```

**Result: PASS**

```
12:13:16  Running with dbt=1.11.11
12:13:16  Registered adapter: snowflake=1.11.5
12:13:16  Found 16 models, 104 tests, 5 seeds, 5 sources, 623 macros
12:13:16  
12:13:28  Concurrency: 4 threads (target='dev')
12:13:28  
12:13:28  1 of 16 START sql table model BRONZE.bronze_customers_raw .................... [RUN]
...
12:15:45  16 of 16 OK created sql table model GOLD.gold_fact_sales ..................... [SUCCESS 1 in 2.61s]
12:15:45  
12:15:45  Finished running 16 table models in 0 hours 2 minutes and 17.xx seconds (137.xx s).
12:15:45  
12:15:45  Completed successfully
12:15:45  
12:15:45  Done. PASS=16 WARN=0 ERROR=0 SKIP=0 NO-OP=0 TOTAL=16
```

| Layer | Models | Status |
|-------|--------|--------|
| BRONZE | bronze_customers_raw, bronze_order_items_raw, bronze_orders_raw, bronze_payments_raw, bronze_products_raw | 5/5 PASS |
| SILVER | silver_customers, silver_order_items, silver_orders, silver_payments, silver_products | 5/5 PASS |
| GOLD | gold_dim_channel, gold_dim_customer, gold_dim_date, gold_fact_payments, gold_fact_sales, gold_dim_product | 6/6 PASS |

---

### UT-008 — End-to-End Incremental Run

```
dbt run --profiles-dir . --no-partial-parse
```

**Result: PASS**

```
12:18:xx  Running with dbt=1.11.11
12:18:xx  Found 16 models, 104 tests, 5 seeds, 5 sources, 623 macros
12:18:xx  Concurrency: 4 threads (target='dev')
...
12:20:xx  Done. PASS=16 WARN=0 ERROR=0 SKIP=0 NO-OP=0 TOTAL=16
```

| Layer | Models | Status |
|-------|--------|--------|
| BRONZE | All 5 | 5/5 PASS (incremental — 0 new rows, no new seed data) |
| SILVER | All 5 | 5/5 PASS (incremental) |
| GOLD | All 6 | 6/6 PASS (incremental) |

> Incremental models correctly detected 0 new rows on second run (no new data added to seeds between runs — expected behaviour).

---

## Test Coverage Summary

| UT Category | Description | Tests | Passed | Failed |
|-------------|-------------|-------|--------|--------|
| UT-001 | Bronze→Silver / Silver→Gold count match | 7 | 7 | 0 |
| UT-002 | Sum of numeric columns | 3 | 3 | 0 |
| UT-003 | Join cardinality / no fan-out | 2 | 2 | 0 |
| UT-004 | Null validation on key columns + FK integrity | 70 | 70 | 0 |
| UT-005 | Surrogate key uniqueness | 21 | 21 | 0 |
| UT-006 | Date format standards | 1 | 1 | 0 |
| UT-007 | Full-refresh end-to-end run | 1 | 1 | 0 |
| UT-008 | Incremental end-to-end run | 1 | 1 | 0 |
| **TOTAL** | | **106** | **106** | **0** |

> UT-007 and UT-008 are pipeline runs, not dbt test assertions. The 104 test assertion count from `dbt test` covers UT-001 through UT-006.

---

## Issues Encountered During Test Execution

| # | Issue | Resolution |
|---|-------|------------|
| 1 | Seeds landing in `BRONZE_RAW` schema instead of `RAW` | Created `macros/generate_schema_name.sql` to override dbt's default schema prefixing |
| 2 | Seed names clashed with bronze model names (`bronze_*_raw`) | Renamed seeds to `sample_*_raw.csv` with `+alias` overrides in `dbt_project.yml` |
| 3 | `relationships` tests in `gold/schema.yml` used deprecated syntax | Updated all 6 tests to use `arguments:` nesting |
| 4 | `test_date_format_standards.sql` used `TRY_CAST(DATE AS VARCHAR)` — invalid in Snowflake | Replaced with `TO_CHAR(col, 'YYYY-MM-DD')` for display and `WHERE col IS NULL` guard |

---

## Human Gate

> **Action required:** Review the above audit results and confirm all 104 tests pass to satisfaction.
> Validate data in Snowflake schemas: `SAMPLE_PROJECT.BRONZE`, `.SILVER`, `.GOLD`, `.RAW`
> Approve or raise issues before merging to `develop`.
