-- Returns duplicate surrogate keys across all silver models.
-- Any rows returned = test failure.
with dupes as (
    select 'silver_customers'  as model_name, customer_sk   as sk, count(*) as cnt from {{ ref('silver_customers') }}   group by customer_sk   having count(*) > 1
    union all
    select 'silver_products',    product_sk,    count(*) from {{ ref('silver_products') }}    group by product_sk    having count(*) > 1
    union all
    select 'silver_orders',      order_sk,      count(*) from {{ ref('silver_orders') }}      group by order_sk      having count(*) > 1
    union all
    select 'silver_order_items', order_item_sk, count(*) from {{ ref('silver_order_items') }} group by order_item_sk  having count(*) > 1
    union all
    select 'silver_payments',    payment_sk,    count(*) from {{ ref('silver_payments') }}    group by payment_sk    having count(*) > 1
)
select * from dupes
