-- SUM(quantity * unit_price) from silver_order_items must match SUM(gross_amount) in gold_fact_sales.
with silver_sum as (
    select round(sum(cast(quantity as decimal(12, 2)) * unit_price), 2) as total
    from {{ ref('silver_order_items') }}
),
gold_sum as (
    select round(sum(gross_amount), 2) as total
    from {{ ref('gold_fact_sales') }}
)
select 'gross_amount mismatch between silver_order_items and gold_fact_sales' as failure_reason
from silver_sum ss
cross join gold_sum gs
where abs(ss.total - gs.total) > 0.01
