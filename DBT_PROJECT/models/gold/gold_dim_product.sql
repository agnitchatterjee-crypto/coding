select
    product_sk           as product_key,
    product_id,
    product_name,
    category,
    brand,
    color,
    list_price,
    standard_cost,
    is_discontinued
from {{ ref('silver_products') }}
