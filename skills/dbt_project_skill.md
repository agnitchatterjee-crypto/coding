# Skill: dbt Project Generation

## When to use
Load this skill whenever the data_engineer agent is about to generate any dbt file.

---

## Required directory structure

```
dbt_project/
├── dbt_project.yml
├── profiles.yml.example          # never commit real credentials
├── packages.yml
├── README.md
├── models/
│   ├── bronze/
│   │   ├── _sources.yml          # one source per SQL Server schema
│   │   ├── _schema.yml           # column descriptions + generic tests
│   │   └── bronze_<schema>_<table>.sql
│   ├── silver/
│   │   ├── _schema.yml
│   │   └── silver_<domain>_<entity>.sql
│   └── gold/
│       ├── _schema.yml
│       └── gold_<domain>_<fact>.sql
├── macros/
│   ├── generate_surrogate_key.sql
│   └── get_current_timestamp.sql
├── tests/
│   └── (singular SQL tests)
├── seeds/
│   └── (CSV files — created by sample_data_creation.py)
├── snapshots/
└── analyses/
```

---

## dbt_project.yml rules
- `config-version: 2` always.
- Model paths must match the directory structure above.
- Each layer node must have `+schema`, `+materialized`, and `+tags` set.
- Never hard-code credentials — use env vars: `"{{ env_var('SNOWFLAKE_PASSWORD') }}"`.

---

## Bronze model rules
1. One model per source table or view. No joins. No transformations.
2. Use `{{ source('src_<schema>', '<table>') }}` — never hard-code DB.schema.table.
3. Add `_etl_loaded_at` as the last column: `CURRENT_TIMESTAMP AS _etl_loaded_at`.
4. Materialise as `table`. Add `full_refresh: true` to config block.
5. Column names must match source exactly (snake_case conversion allowed via macro if needed).

## Bronze model template
```sql
{{ config(
    materialized='table',
    tags=['bronze'],
    full_refresh=true
) }}

SELECT
    <col1>,
    <col2>,
    CURRENT_TIMESTAMP AS _etl_loaded_at
FROM {{ source('src_<schema>', '<source_table>') }}
```

---

## Silver model rules
1. Source only from bronze models via `{{ ref('bronze_...') }}`.
2. Must add a surrogate key as the first column using the macro:
   `{{ dbt_utils.generate_surrogate_key(['col1', 'col2']) }} AS sk_<entity>`.
3. Must add `_valid_from TIMESTAMP_NTZ` and `_valid_to TIMESTAMP_NTZ` columns if SCD2 applies.
4. Cast all columns to their target Snowflake types explicitly.
5. Deduplicate: use `ROW_NUMBER() OVER (PARTITION BY <natural_key> ORDER BY <updated_at> DESC)`.
6. Materialise as `incremental` with `unique_key='sk_<entity>'`.
7. Incremental filter: `WHERE _etl_loaded_at > (SELECT MAX(_etl_loaded_at) FROM {{ this }})`.

## Silver model template
```sql
{{ config(
    materialized='incremental',
    unique_key='sk_<entity>',
    tags=['silver'],
    on_schema_change='sync_all_columns'
) }}

WITH source AS (
    SELECT * FROM {{ ref('bronze_<schema>_<table>') }}
    {% if is_incremental() %}
    WHERE _etl_loaded_at > (SELECT MAX(_etl_loaded_at) FROM {{ this }})
    {% endif %}
),

deduped AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY <natural_key_cols>
            ORDER BY _etl_loaded_at DESC
        ) AS _row_num
    FROM source
),

final AS (
    SELECT
        {{ dbt_utils.generate_surrogate_key(['<natural_key_cols>']) }} AS sk_<entity>,
        CAST(<col1> AS <type>) AS <col1>,
        -- ... remaining columns
        _etl_loaded_at
    FROM deduped
    WHERE _row_num = 1
)

SELECT * FROM final
```

---

## Gold model rules
1. Source only from silver models via `{{ ref('silver_...') }}`.
2. All business logic (joins, aggregations, metrics) lives here — not in silver.
3. Surrogate key is optional; natural key must be unique.
4. Materialise as `table` (or `incremental` for high-volume facts).
5. Add `_model_updated_at CURRENT_TIMESTAMP` as last column.

---

## _sources.yml rules
- One sources file per layer (bronze only needs sources; silver and gold use ref).
- Every source table must be listed with at least a `description`.
- `freshness` block must be set for each table that has a timestamp column.

## _schema.yml rules
- Every model must have a `description`.
- Every column must have a `description`.
- `not_null` test on every surrogate key and natural key.
- `unique` test on every surrogate key.
- `accepted_values` on every boolean / flag / status column.
- `relationships` test on every FK column.

---

## packages.yml
```yaml
packages:
  - package: dbt-labs/dbt_utils
    version: [">=1.1.0", "<2.0.0"]
  - package: dbt-labs/audit_helper
    version: [">=0.9.0", "<1.0.0"]
```

---

## Macros to always include

### generate_surrogate_key.sql
Wrap `dbt_utils.generate_surrogate_key` with null-safe coalescing:
```sql
{% macro generate_surrogate_key(field_list) %}
    {{ dbt_utils.generate_surrogate_key(field_list) }}
{% endmacro %}
```

### get_current_timestamp.sql
```sql
{% macro get_current_timestamp() %}
    CONVERT_TIMEZONE('UTC', CURRENT_TIMESTAMP())::TIMESTAMP_NTZ
{% endmacro %}
```

---

## Hard rules
- Never use `{{ this.schema }}` or hard-coded schema strings inside model SQL.
- Never commit `profiles.yml` with real credentials.
- Every ref() must point to a model that exists in the project.
- Incremental models must handle `is_incremental()` correctly — never omit the guard.
- All date columns must be cast to `DATE` or `TIMESTAMP_NTZ` — never leave as VARCHAR.
