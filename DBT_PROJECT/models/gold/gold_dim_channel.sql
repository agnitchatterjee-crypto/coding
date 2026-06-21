select distinct
    {{ dbt_utils.generate_surrogate_key(['channel']) }} as channel_key,
    channel                                             as channel_name
from {{ ref('silver_orders') }}
where channel is not null
