{#
  should_run_test
  ===============
  Returns true if the given model relation contains at least one row,
  false otherwise. Used by generic tests (e.g. test_is_null) to skip
  null-value checks on empty models and record a "no data" notice instead.

  Parameters
  ----------
  model : A dbt relation object (the model argument passed to a generic test).
#}
{%- macro should_run_test(model) -%}
    {%- if execute -%}
        {%- set result = run_query("SELECT COUNT(*) AS cnt FROM " ~ model) -%}
        {%- if result and result.rows and result.rows[0][0] | int > 0 -%}
            {{ return(true) }}
        {%- else -%}
            {{ return(false) }}
        {%- endif -%}
    {%- else -%}
        {{ return(false) }}
    {%- endif -%}
{%- endmacro -%}
