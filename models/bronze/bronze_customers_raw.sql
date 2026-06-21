select
    customer_id,
    first_name,
    last_name,
    email,
    phone,
    city,
    state,
    country,
    customer_segment,
    is_active,
    source_system,
    load_dts
from {{ source('src_raw', 'customers_raw') }}
