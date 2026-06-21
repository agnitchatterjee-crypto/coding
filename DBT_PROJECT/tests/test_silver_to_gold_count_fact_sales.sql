-- gold_fact_sales should have exactly one row per distinct order_item_id in silver_order_items.
with silver_cnt as (
    select count(distinct order_item_id) as cnt from {{ ref('silver_order_items') }}
),
gold_cnt as (
    select count(*) as cnt from {{ ref('gold_fact_sales') }}
)
select 'gold_fact_sales count does not match distinct order_item_id in silver_order_items' as failure_reason
from silver_cnt sc
cross join gold_cnt gc
where sc.cnt <> gc.cnt
