-- SUM((quantity * unit_price) - discount_amount) from silver must match SUM(net_amount) in gold.
with silver_sum as (
    select round(sum(
        (cast(quantity as decimal(12, 2)) * unit_price) - discount_amount
    ), 2) as total
    from {{ ref('silver_order_items') }}
),
gold_sum as (
    select round(sum(net_amount), 2) as total
    from {{ ref('gold_fact_sales') }}
)
select 'net_amount mismatch between silver_order_items and gold_fact_sales' as failure_reason
from silver_sum ss
cross join gold_sum gs
where abs(ss.total - gs.total) > 0.01
