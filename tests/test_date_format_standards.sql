-- Validates date columns are non-null and castable to ISO string format.
-- Returns rows only if a date value is somehow null despite being marked NOT NULL.
-- (Native Snowflake DATE columns cannot hold unparseable values.)
select 'silver_orders'   as model_name, 'order_date'    as column_name, TO_CHAR(order_date, 'YYYY-MM-DD')   as bad_value
from {{ ref('silver_orders') }}
where order_date is null
union all
select 'silver_payments', 'payment_date', TO_CHAR(payment_date, 'YYYY-MM-DD')
from {{ ref('silver_payments') }}
where payment_date is null
union all
select 'gold_dim_date',   'full_date',    TO_CHAR(full_date, 'YYYY-MM-DD')
from {{ ref('gold_dim_date') }}
where full_date is null

