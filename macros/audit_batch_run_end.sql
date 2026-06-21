{#
  audit_batch_run_end  (on-run-end hook)
  ======================================
  Fires at the end of every dbt invocation.
  Reads the built-in `results` context to:
    - Count model outcomes (success / error).
    - Count test outcomes (pass / fail / warn / error).
    - Build FAILED_MODELS and FAILED_TESTS JSON arrays.
    - UPDATE the STARTED row in AUDIT.DBT_BATCH_RUN_LOG with final status,
      counts, and failure details.

  Overall status:
    FAILED  → any model error OR any test failure/error
    SUCCESS → all models and tests passed (warns are treated as success)

  Note: Actual data-quality violation records (bad rows) are written to
  AUDIT.RJCT_CTRL by the is_null generic test (and any future tests that
  call populate_rcrd_rjct). This macro captures run-level outcomes only.
#}
{% macro audit_batch_run_end() %}

    {% set run_id = env_var('DBT_CLOUD_RUN_ID', 'LOCAL-' ~ run_started_at.strftime('%Y%m%d%H%M%S')) %}

    {% set ns = namespace(
        total_models  = 0,
        models_passed = 0,
        models_failed = 0,
        failed_models = [],
        total_tests   = 0,
        tests_passed  = 0,
        tests_failed  = 0,
        failed_tests  = []
    ) %}

    {% for result in results %}

        {% if result.node.resource_type == 'model' %}
            {% set ns.total_models = ns.total_models + 1 %}
            {% set status_str = result.status | string | lower %}
            {% if 'error' in status_str or 'fail' in status_str %}
                {% set ns.models_failed = ns.models_failed + 1 %}
                {% set _ = ns.failed_models.append({
                    'model' : result.node.name,
                    'error' : (result.message or 'unknown error') | truncate(400, True, '...')
                }) %}
            {% else %}
                {% set ns.models_passed = ns.models_passed + 1 %}
            {% endif %}

        {% elif result.node.resource_type == 'test' %}
            {% set ns.total_tests = ns.total_tests + 1 %}
            {% set status_str = result.status | string | lower %}
            {% if 'fail' in status_str or 'error' in status_str %}
                {% set ns.tests_failed = ns.tests_failed + 1 %}
                {% set _ = ns.failed_tests.append({
                    'test'   : result.node.name,
                    'status' : result.status | string
                }) %}
            {% else %}
                {% set ns.tests_passed = ns.tests_passed + 1 %}
            {% endif %}

        {% endif %}

    {% endfor %}

    {% set overall_status = 'FAILED' if (ns.models_failed > 0 or ns.tests_failed > 0) else 'SUCCESS' %}

    {# Produce valid JSON; escape single-quotes AFTER serialisation so JSON stays valid #}
    {% set failed_models_json = ns.failed_models | tojson | replace("'", "''") %}
    {% set failed_tests_json  = ns.failed_tests  | tojson | replace("'", "''") %}

    {% set sql %}
        UPDATE {{ target.database }}.AUDIT.DBT_BATCH_RUN_LOG
        SET
            STATUS        = '{{ overall_status }}',
            COMPLETED_AT  = CURRENT_TIMESTAMP(),
            TOTAL_MODELS  = {{ ns.total_models }},
            MODELS_PASSED = {{ ns.models_passed }},
            MODELS_FAILED = {{ ns.models_failed }},
            FAILED_MODELS = PARSE_JSON('{{ failed_models_json }}'),
            TOTAL_TESTS   = {{ ns.total_tests }},
            TESTS_PASSED  = {{ ns.tests_passed }},
            TESTS_FAILED  = {{ ns.tests_failed }},
            FAILED_TESTS  = PARSE_JSON('{{ failed_tests_json }}')
        WHERE BATCH_RUN_ID = '{{ run_id }}'
    {% endset %}

    {% do run_query(sql) %}
    {% do log(
        'audit_batch_run_end → '
        ~ overall_status
        ~ ' | models=' ~ ns.total_models
        ~ ' (passed=' ~ ns.models_passed ~ ' failed=' ~ ns.models_failed ~ ')'
        ~ ' | tests=' ~ ns.total_tests
        ~ ' (passed=' ~ ns.tests_passed ~ ' failed=' ~ ns.tests_failed ~ ')',
        info=True
    ) %}

{% endmacro %}
