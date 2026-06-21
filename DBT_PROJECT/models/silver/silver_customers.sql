{{ config(
    materialized='incremental',
    unique_key='customer_sk',
    incremental_strategy='merge'
) }}

with source as (
    select *
    from {{ ref('bronze_customers_raw') }}
    {% if is_incremental() %}
    where load_dts > (select max(load_dts) from {{ this }})
    {% endif %}
),

ranked as (
    select
        customer_id,
        {{ normalize_text('first_name') }}   as first_name,
        {{ normalize_text('last_name') }}    as last_name,
        email,
        phone,
        city,
        state,
        country,
        customer_segment,
        is_active,
        source_system,
        load_dts,
        row_number() over (
            partition by customer_id
            order by load_dts desc
        ) as rn
    from source
)

select
    {{ dbt_utils.generate_surrogate_key(['customer_id']) }} as customer_sk,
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
from ranked
where rn = 1
