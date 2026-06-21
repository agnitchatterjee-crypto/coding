select
    oi.order_item_sk                                         as sales_key,
    o.order_id,
    oi.order_item_id,
    dc.customer_key,
    dp.product_key,
    {{ generate_date_key('o.order_date') }}                  as date_key,
    dch.channel_key,
    o.order_status,
    oi.quantity,
    oi.unit_price,
    oi.discount_amount,
    (oi.quantity * oi.unit_price)                            as gross_amount,
    (oi.quantity * oi.unit_price) - oi.discount_amount       as net_amount,
    oi.load_dts
from {{ ref('silver_order_items') }}  oi
inner join {{ ref('silver_orders') }} o
    on oi.order_id       = o.order_id
inner join {{ ref('gold_dim_customer') }} dc
    on o.customer_id     = dc.customer_id
inner join {{ ref('gold_dim_product') }} dp
    on oi.product_id     = dp.product_id
inner join {{ ref('gold_dim_date') }} dd
    on {{ generate_date_key('o.order_date') }} = dd.date_key
inner join {{ ref('gold_dim_channel') }} dch
    on o.channel         = dch.channel_name
