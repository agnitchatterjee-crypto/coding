{% macro generate_date_key(col) %}
    CAST(TO_CHAR({{ col }}, 'YYYYMMDD') AS INT)
{% endmacro %}
