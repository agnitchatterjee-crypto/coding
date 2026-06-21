{% macro normalize_text(col) %}
    NULLIF(UPPER(TRIM({{ col }})), '')
{% endmacro %}
