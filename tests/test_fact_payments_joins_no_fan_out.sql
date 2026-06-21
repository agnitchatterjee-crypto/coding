-- gold_fact_payments must have the same row count as silver_payments.
-- A mismatch indicates a join fan-out in the fact model.
with silver_cnt as (
    select count(*) as cnt from {{ ref('silver_payments') }}
),
gold_cnt as (
    select count(*) as cnt from {{ ref('gold_fact_payments') }}
)
select 'gold_fact_payments row count differs from silver_payments — possible join fan-out' as failure_reason
from silver_cnt sc
cross join gold_cnt gc
where sc.cnt <> gc.cnt
