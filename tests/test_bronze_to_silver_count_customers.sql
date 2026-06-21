-- Returns rows if silver_customers has MORE rows than bronze_customers_raw.
-- Deduplication at silver should only reduce or preserve row count, never inflate it.
with bronze_cnt as (
    select count(*) as cnt from {{ ref('bronze_customers_raw') }}
),
silver_cnt as (
    select count(*) as cnt from {{ ref('silver_customers') }}
)
select 'silver_customers exceeds bronze_customers_raw' as failure_reason
from silver_cnt sc
cross join bronze_cnt bc
where sc.cnt > bc.cnt
