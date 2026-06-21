select
    customer_sk          as customer_key,
    customer_id,
    first_name,
    last_name,
    email,
    city,
    state,
    country,
    customer_segment,
    is_active
from {{ ref('silver_customers') }}
