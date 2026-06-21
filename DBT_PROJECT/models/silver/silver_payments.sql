{{ config(
    materialized='incremental',
    unique_key='payment_sk',
    incremental_strategy='merge'
) }}

with source as (
    select *
    from {{ ref('bronze_payments_raw') }}
    {% if is_incremental() %}
    where load_dts > (select max(load_dts) from {{ this }})
    {% endif %}
),

ranked as (
    select
        payment_id,
        order_id,
        payment_date,
        payment_method,
        payment_status,
        amount,
        source_system,
        load_dts,
        row_number() over (
            partition by payment_id
            order by load_dts desc
        ) as rn
    from source
)

select
    {{ dbt_utils.generate_surrogate_key(['payment_id']) }} as payment_sk,
    payment_id,
    order_id,
    payment_date,
    payment_method,
    payment_status,
    amount,
    source_system,
    load_dts
from ranked
where rn = 1
