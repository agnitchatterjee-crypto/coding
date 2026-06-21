select
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    discount_amount,
    source_system,
    load_dts
from {{ source('src_raw', 'order_items_raw') }}
