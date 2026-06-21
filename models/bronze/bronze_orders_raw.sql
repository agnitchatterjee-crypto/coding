select
    order_id,
    customer_id,
    order_date,
    order_status,
    channel,
    currency_code,
    shipping_city,
    shipping_state,
    shipping_country,
    source_system,
    load_dts
from {{ source('src_raw', 'orders_raw') }}
