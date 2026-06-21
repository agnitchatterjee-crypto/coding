{{ config(
    materialized='incremental',
    unique_key='order_sk',
    incremental_strategy='merge'
) }}

with source as (
    select *
    from {{ ref('bronze_orders_raw') }}
    {% if is_incremental() %}
    where load_dts > (select max(load_dts) from {{ this }})
    {% endif %}
),

ranked as (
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
        load_dts,
        row_number() over (
            partition by order_id
            order by load_dts desc
        ) as rn
    from source
)

select
    {{ dbt_utils.generate_surrogate_key(['order_id']) }} as order_sk,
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
from ranked
where rn = 1
