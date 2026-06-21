-- Validates date columns can be cast cleanly to DATE (ISO 8601 compliance).
-- Returns rows for any unparseable date value found.
select 'silver_orders'   as model_name, 'order_date'    as column_name, try_cast(order_date   as varchar) as bad_value
from {{ ref('silver_orders') }}
where try_cast(order_date as date) is null and order_date is not null
union all
select 'silver_payments', 'payment_date', try_cast(payment_date as varchar)
from {{ ref('silver_payments') }}
where try_cast(payment_date as date) is null and payment_date is not null
union all
select 'gold_dim_date',   'full_date',    try_cast(full_date as varchar)
from {{ ref('gold_dim_date') }}
where try_cast(full_date as date) is null and full_date is not null
