with silver_sum as (
    select round(sum(amount), 2) as total from {{ ref('silver_payments') }}
),
gold_sum as (
    select round(sum(amount), 2) as total from {{ ref('gold_fact_payments') }}
)
select 'payment amount mismatch between silver_payments and gold_fact_payments' as failure_reason
from silver_sum ss
cross join gold_sum gs
where abs(ss.total - gs.total) > 0.01
