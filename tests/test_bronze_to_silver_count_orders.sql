with bronze_cnt as (
    select count(*) as cnt from {{ ref('bronze_orders_raw') }}
),
silver_cnt as (
    select count(*) as cnt from {{ ref('silver_orders') }}
)
select 'silver_orders exceeds bronze_orders_raw' as failure_reason
from silver_cnt sc
cross join bronze_cnt bc
where sc.cnt > bc.cnt
