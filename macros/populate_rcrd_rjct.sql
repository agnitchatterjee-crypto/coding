{#
  populate_rcrd_rjct
  ==================
  Helper macro that INSERT-selects a rejection query into AUDIT.RJCT_CTRL.
  Called as a side-effect from generic tests (e.g. test_is_null) to persist
  data-quality violations to the central audit rejection table.

  Parameters
  ----------
  stmt            : Jinja-rendered SELECT statement whose columns must match
                    the RJCT_CTRL column list below (in order).
  rejection_table : Target table name (default: RJCT_CTRL).
  audit_schema    : Schema that holds the rejection table (default: AUDIT).

  RJCT_CTRL expected SELECT columns (positional):
    DB_NAME, SCHEMA_NAME, TABLE_NAME, LAYER, TEST_NAME,
    ERROR_MSG, RUN_ID, BSNS_KEY, RAW_RECORD, CREATED_AT
#}
{%- macro populate_rcrd_rjct(stmt, rejection_table='RJCT_CTRL', audit_schema='AUDIT') -%}
    {%- if execute -%}
        {%- set insert_sql -%}
            INSERT INTO {{ target.database }}.{{ audit_schema }}.{{ rejection_table }}
            (
                DB_NAME,
                SCHEMA_NAME,
                TABLE_NAME,
                LAYER,
                TEST_NAME,
                ERROR_MSG,
                RUN_ID,
                BSNS_KEY,
                RAW_RECORD,
                CREATED_AT
            )
            {{ stmt }}
        {%- endset -%}
        {%- do log('populate_rcrd_rjct → inserting rejections into ' ~ target.database ~ '.' ~ audit_schema ~ '.' ~ rejection_table, info=True) -%}
        {%- do run_query(insert_sql) -%}
    {%- endif -%}
{%- endmacro -%}
