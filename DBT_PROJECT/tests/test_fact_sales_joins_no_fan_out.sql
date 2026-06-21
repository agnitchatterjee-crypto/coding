-- gold_fact_sales must have the same row count as silver_order_items.
-- A mismatch indicates a join fan-out (cartesian product) in the fact model.
with silver_cnt as (
    select count(*) as cnt from {{ ref('silver_order_items') }}
),
gold_cnt as (
    select count(*) as cnt from {{ ref('gold_fact_sales') }}
)
select 'gold_fact_sales row count differs from silver_order_items — possible join fan-out' as failure_reason
from silver_cnt sc
cross join gold_cnt gc
where sc.cnt <> gc.cnt
