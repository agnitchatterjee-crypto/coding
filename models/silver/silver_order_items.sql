{{ config(
    materialized='incremental',
    unique_key='order_item_sk',
    incremental_strategy='merge'
) }}

with source as (
    select *
    from {{ ref('bronze_order_items_raw') }}
    {% if is_incremental() %}
    where load_dts > (select max(load_dts) from {{ this }})
    {% endif %}
),

ranked as (
    select
        order_item_id,
        order_id,
        product_id,
        quantity,
        unit_price,
        discount_amount,
        source_system,
        load_dts,
        row_number() over (
            partition by order_item_id
            order by load_dts desc
        ) as rn
    from source
)

select
    {{ dbt_utils.generate_surrogate_key(['order_item_id']) }} as order_item_sk,
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    discount_amount,
    source_system,
    load_dts
from ranked
where rn = 1
