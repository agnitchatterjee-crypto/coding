with bronze_cnt as (
    select count(*) as cnt from {{ ref('bronze_payments_raw') }}
),
silver_cnt as (
    select count(*) as cnt from {{ ref('silver_payments') }}
)
select 'silver_payments exceeds bronze_payments_raw' as failure_reason
from silver_cnt sc
cross join bronze_cnt bc
where sc.cnt > bc.cnt
