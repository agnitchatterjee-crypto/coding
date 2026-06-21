with bronze_cnt as (
    select count(*) as cnt from {{ ref('bronze_order_items_raw') }}
),
silver_cnt as (
    select count(*) as cnt from {{ ref('silver_order_items') }}
)
select 'silver_order_items exceeds bronze_order_items_raw' as failure_reason
from silver_cnt sc
cross join bronze_cnt bc
where sc.cnt > bc.cnt
