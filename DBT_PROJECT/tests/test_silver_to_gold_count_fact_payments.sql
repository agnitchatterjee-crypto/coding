with silver_cnt as (
    select count(distinct payment_id) as cnt from {{ ref('silver_payments') }}
),
gold_cnt as (
    select count(*) as cnt from {{ ref('gold_fact_payments') }}
)
select 'gold_fact_payments count does not match distinct payment_id in silver_payments' as failure_reason
from silver_cnt sc
cross join gold_cnt gc
where sc.cnt <> gc.cnt
