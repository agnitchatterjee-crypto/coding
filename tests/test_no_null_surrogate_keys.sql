-- Returns one row per null surrogate key found across silver and gold layers.
-- Any rows returned = test failure.
select 'silver_customers'  as model_name, 'customer_sk'   as column_name from {{ ref('silver_customers') }}   where customer_sk   is null
union all
select 'silver_products',    'product_sk'    from {{ ref('silver_products') }}    where product_sk    is null
union all
select 'silver_orders',      'order_sk'      from {{ ref('silver_orders') }}      where order_sk      is null
union all
select 'silver_order_items', 'order_item_sk' from {{ ref('silver_order_items') }} where order_item_sk  is null
union all
select 'silver_payments',    'payment_sk'    from {{ ref('silver_payments') }}    where payment_sk    is null
union all
select 'gold_dim_customer',  'customer_key'  from {{ ref('gold_dim_customer') }}  where customer_key  is null
union all
select 'gold_dim_product',   'product_key'   from {{ ref('gold_dim_product') }}   where product_key   is null
union all
select 'gold_dim_channel',   'channel_key'   from {{ ref('gold_dim_channel') }}   where channel_key   is null
union all
select 'gold_fact_sales',    'sales_key'     from {{ ref('gold_fact_sales') }}    where sales_key     is null
union all
select 'gold_fact_payments', 'payment_key'   from {{ ref('gold_fact_payments') }} where payment_key   is null
