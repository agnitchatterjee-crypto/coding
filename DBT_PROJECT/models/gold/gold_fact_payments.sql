select
    p.payment_sk                                             as payment_key,
    p.payment_id,
    p.order_id,
    dc.customer_key,
    {{ generate_date_key('p.payment_date') }}                as date_key,
    p.payment_method,
    p.payment_status,
    p.amount,
    p.load_dts
from {{ ref('silver_payments') }}     p
inner join {{ ref('silver_orders') }} o
    on p.order_id        = o.order_id
inner join {{ ref('gold_dim_customer') }} dc
    on o.customer_id     = dc.customer_id
inner join {{ ref('gold_dim_date') }} dd
    on {{ generate_date_key('p.payment_date') }} = dd.date_key
