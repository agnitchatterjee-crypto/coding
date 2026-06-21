{{ config(
    materialized='incremental',
    unique_key='product_sk',
    incremental_strategy='merge'
) }}

with source as (
    select *
    from {{ ref('bronze_products_raw') }}
    {% if is_incremental() %}
    where load_dts > (select max(load_dts) from {{ this }})
    {% endif %}
),

ranked as (
    select
        product_id,
        {{ normalize_text('product_name') }} as product_name,
        category,
        brand,
        color,
        list_price,
        standard_cost,
        is_discontinued,
        source_system,
        load_dts,
        row_number() over (
            partition by product_id
            order by load_dts desc
        ) as rn
    from source
)

select
    {{ dbt_utils.generate_surrogate_key(['product_id']) }} as product_sk,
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
from ranked
where rn = 1
