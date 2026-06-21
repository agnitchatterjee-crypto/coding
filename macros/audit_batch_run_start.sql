{#
  audit_batch_run_start  (on-run-start hook)
  ==========================================
  Fires at the start of every dbt invocation.
  Inserts a STARTED row into AUDIT.DBT_BATCH_RUN_LOG.

  Run ID strategy:
    - In dbt Cloud: uses DBT_CLOUD_RUN_ID env var for the Cloud job run ID.
    - Locally: uses run_started_at (a dbt built-in datetime set once at invocation
      start). Both this macro and audit_batch_run_end derive the same run_id from
      run_started_at, guaranteeing the on-run-end UPDATE always finds the row
      inserted here — no timing collision.
#}
{% macro audit_batch_run_start() %}

    {% set run_id = env_var('DBT_CLOUD_RUN_ID', 'LOCAL-' ~ run_started_at.strftime('%Y%m%d%H%M%S')) %}

    {% set sql %}
        INSERT INTO {{ target.database }}.AUDIT.DBT_BATCH_RUN_LOG
        (
            BATCH_RUN_ID,
            BATCH_NAME,
            STATUS,
            STARTED_AT
        )
        VALUES (
            '{{ run_id }}',
            '{{ project_name }}',
            'STARTED',
            CURRENT_TIMESTAMP()
        )
    {% endset %}

    {% do run_query(sql) %}
    {% do log('audit_batch_run_start → BATCH_RUN_ID=' ~ run_id ~ ' BATCH_NAME=' ~ project_name, info=True) %}

{% endmacro %}
