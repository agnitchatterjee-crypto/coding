with bronze_cnt as (
    select count(*) as cnt from {{ ref('bronze_products_raw') }}
),
silver_cnt as (
    select count(*) as cnt from {{ ref('silver_products') }}
)
select 'silver_products exceeds bronze_products_raw' as failure_reason
from silver_cnt sc
cross join bronze_cnt bc
where sc.cnt > bc.cnt
