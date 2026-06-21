select
    payment_id,
    order_id,
    payment_date,
    payment_method,
    payment_status,
    amount,
    source_system,
    load_dts
from {{ source('src_raw', 'payments_raw') }}
