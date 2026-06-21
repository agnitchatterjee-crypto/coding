# dbt Project Specification

> **Instructions for the documentation agent:**
> Replace every `<placeholder>` with actual values derived from the source-to-target mapping.
> Do not remove any section heading. If a section does not apply, write "N/A — <reason>".
> Delete this instruction block before finalising specs.md.

---

## 1. Project Overview

| Field | Value |
|-------|-------|
| Project name | `<dbt_project_name>` |
| Description | `<one-sentence description>` |
| Source system | SQL Server `<version>`, database `<db_name>` |
| Target system | Snowflake account `<account>`, database `<db>` |
| Migration scope | `<number>` tables, `<number>` views, `<number>` SPs, `<number>` functions |
| dbt version | `>=1.7.0` |
| dbt adapter | `dbt-snowflake` |

---

## 2. Source System Summary

| Artefact type | Count | Notes |
|---------------|-------|-------|
| Schemas | | |
| Tables | | |
| Views | | |
| Stored procedures | | |
| Functions | | |
| Synonyms | | |
| Sequences | | |
| Indexes | | |

High-severity code issues to be aware of: `<list from source_code_analysis.md>`

---

## 3. Target Environment

| Setting | Value |
|---------|-------|
| Snowflake account | |
| Warehouse | |
| Database | |
| Bronze schema | `<db>.BRONZE` |
| Silver schema | `<db>.SILVER` |
| Gold schema | `<db>.GOLD` |
| dbt profile name | |
| dbt target | `dev` |

---

## 4. Layer Definitions

### Bronze
- **Purpose:** Raw ingestion layer. Direct copy of source tables / views. No business logic.
- **Schema:** `BRONZE`
- **Materialisation:** `table` (full-refresh default)
- **Naming convention:** `bronze_<source_schema>_<source_table>`

### Silver
- **Purpose:** Cleansed and typed layer. Deduplication, null handling, type casting, surrogate keys.
- **Schema:** `SILVER`
- **Materialisation:** `incremental` (default), using `unique_key`
- **Naming convention:** `silver_<domain>_<entity>`

### Gold
- **Purpose:** Business-logic layer. Aggregations, joins, metrics, final fact / dimension tables.
- **Schema:** `GOLD`
- **Materialisation:** `table` (unless high volume — then `incremental`)
- **Naming convention:** `gold_<domain>_<entity>`

---

## 5. Model Inventory

| Model name | Layer | Source objects | Grain | Incremental key | Description |
|-----------|-------|----------------|-------|-----------------|-------------|
| `bronze_<schema>_<table>` | Bronze | `<schema>.<table>` | One row per source row | N/A (full refresh) | |
| `silver_<domain>_<entity>` | Silver | `bronze_…` | `<natural key columns>` | `<surrogate_key>` | |
| `gold_<domain>_<fact>` | Gold | `silver_…` | `<grain description>` | `<key>` | |

_Add one row per model._

---

## 6. Incremental Strategy

| Model | Strategy | Unique key | Filter column | Notes |
|-------|----------|------------|---------------|-------|
| | `append` / `merge` / `delete+insert` | | | |

---

## 7. Naming Conventions

| Object | Convention | Example |
|--------|-----------|---------|
| Model file | snake_case, prefixed by layer | `silver_sales_order.sql` |
| Source | `src_<schema>` | `src_dbo` |
| Staging (if used) | `stg_<entity>` | `stg_orders` |
| Macro | verb_noun | `generate_surrogate_key` |
| Test file | model name + `_tests.yml` | `silver_sales_order_tests.yml` |
| Seed | snake_case | `ref_currency_codes.csv` |

---

## 8. dbt Project Configuration (`dbt_project.yml` outline)

```yaml
name: '<dbt_project_name>'
version: '1.0.0'
config-version: 2

profile: '<profile_name>'

model-paths: ["models"]
seed-paths:  ["seeds"]
test-paths:  ["tests"]
macro-paths: ["macros"]

models:
  <dbt_project_name>:
    bronze:
      +schema: BRONZE
      +materialized: table
      +tags: ["bronze"]
    silver:
      +schema: SILVER
      +materialized: incremental
      +tags: ["silver"]
    gold:
      +schema: GOLD
      +materialized: table
      +tags: ["gold"]
```

---

## 9. Testing Strategy

### Generic tests (applied via `.yml` files)
| Test | Applied to |
|------|-----------|
| `not_null` | All surrogate keys, all natural keys, all NOT NULL source columns |
| `unique` | All surrogate keys |
| `accepted_values` | All flag / status columns (enumerate expected values) |
| `relationships` | All FK relationships between silver and gold models |

### Singular tests (SQL files in `tests/`)
| Test file | What it verifies |
|-----------|-----------------|
| `test_bronze_to_silver_count_<entity>.sql` | Row counts match within tolerance |
| `test_no_duplicate_surrogate_keys.sql` | Zero duplicate surrogate keys across all silver models |
| `test_date_format_standards.sql` | All date columns conform to ISO 8601 |

---

## 10. Execution Order (DAG)

```
sources → bronze models → silver models → gold models
```

List explicit dependencies here if non-obvious:
1. `bronze_<table>` must run before `silver_<entity>`
2. `silver_<entity>` must run before `gold_<fact>`
3. …

---

## 11. Known Issues and Risks

| Issue | Source object | Severity | Mitigation |
|-------|--------------|----------|------------|
| | | HIGH / MEDIUM / LOW | |

_Populate from `source_code_analysis.md` and `source_performance_analysis.md`._

---

## 12. Human Gates Passed

| Gate | Approved by | Date |
|------|-------------|------|
| connection_validation_complete | | |
| source_code_analysis_approved | | |
| source_perf_analysis_approved | | |
| mapping_approved | | |
| specs_approved | | |
