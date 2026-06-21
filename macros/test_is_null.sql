{#
  test_is_null  (generic test)
  ============================
  Enhanced null-check test that:
    1. Verifies the model has rows (via should_run_test).
    2. Finds all rows where column_name IS NULL.
    3. Writes those violations to AUDIT.RJCT_CTRL as a side-effect
       (via populate_rcrd_rjct).
    4. Returns the failing rows so dbt counts them — test FAILS if count > 0.

  Usage in schema.yml:
    columns:
      - name: customer_id
        tests:
          - is_null          # replaces or supplements not_null with audit write

  Parameters
  ----------
  model       : dbt relation (set automatically by the generic test framework).
  column_name : Name of the column to test for NULLs (set via schema.yml).
#}
{% test is_null(model, column_name) %}

    {%- set has_rows = should_run_test(model) -%}
    {%- set run_id = 'LOCAL-' ~ run_started_at.strftime('%Y%m%d%H%M%S') -%}

    {% if has_rows %}

        {%- set reject_query -%}
            SELECT
                '{{ target.database }}'         AS DB_NAME,
                '{{ target.schema }}'           AS SCHEMA_NAME,
                '{{ model }}'                   AS TABLE_NAME,
                '{{ target.schema }}'           AS LAYER,
                'is_null_test'                  AS TEST_NAME,
                '{{ column_name }} IS NULL'     AS ERROR_MSG,
                '{{ run_id }}'                  AS RUN_ID,
                NULL::VARCHAR                   AS BSNS_KEY,
                NULL::VARIANT                   AS RAW_RECORD,
                CURRENT_TIMESTAMP()             AS CREATED_AT
            FROM {{ model }}
            WHERE {{ column_name }} IS NULL
        {%- endset -%}

        {% if execute %}
            {{ populate_rcrd_rjct(reject_query) }}
        {% endif %}

        {{ reject_query }}

    {% else %}

        -- Model has no rows: return zero-row result (test passes) without writing to RJCT_CTRL
        SELECT
            '{{ target.database }}'         AS DB_NAME,
            '{{ target.schema }}'           AS SCHEMA_NAME,
            '{{ model }}'                   AS TABLE_NAME,
            '{{ target.schema }}'           AS LAYER,
            'is_null_test'                  AS TEST_NAME,
            'Model has no rows — skipped'   AS ERROR_MSG,
            '{{ run_id }}'                  AS RUN_ID,
            NULL::VARCHAR                   AS BSNS_KEY,
            NULL::VARIANT                   AS RAW_RECORD,
            CURRENT_TIMESTAMP()             AS CREATED_AT
        WHERE 1 = 0

    {% endif %}

{% endtest %}
