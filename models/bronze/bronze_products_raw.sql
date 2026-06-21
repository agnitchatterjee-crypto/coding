select
    product_id,
    product_name,
    category,
    brand,
    color,
    list_price,
    standard_cost,
    is_discontinued,
    source_system,
    load_dts
from {{ source('src_raw', 'products_raw') }}
