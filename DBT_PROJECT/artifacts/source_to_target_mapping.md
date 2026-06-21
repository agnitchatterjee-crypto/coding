# Source to Target Mapping
## SQL Server (agnitsqlserver) → dbt Snowflake (SAMPLE_PROJECT)

> **Status:** AWAITING HUMAN APPROVAL  
> Generated: 2026-06-21  
> Approval status column must be filled in before proceeding to specs.md

---

## 1. Scope Summary

| Category | Source | Target | Notes |
|---|---|---|---|
| Schemas migrated | bronze, silver, gold | BRONZE, SILVER, GOLD | SalesLT retained as bronze source |
| Bronze tables | 5 (`bronze.*_raw`) | 5 dbt bronze models | Full-refresh; no PK on source |
| Silver tables | 5 (`silver.*`) | 5 dbt silver models | Incremental on `load_dts` |
| Gold tables | 6 (`gold.dim_*`, `gold.fact_*`) | 6 dbt gold models | 4 dims + 2 facts |
| SPs migrated | 2 (`usp_load_bronze_to_silver`, `usp_load_silver_to_gold`) | Replaced by dbt model DAG | Logic inlined as dbt SQL |
| SPs not migrated | 2 (`uspLogError`, `uspPrintError`) | Out of scope | Error utility SPs; no dbt equivalent needed |
| Scalar UDFs → macros | 3 (`fn_date_key`, `fn_normalize_text`, `fn_should_load`) | 3 dbt macros | Inlined into model SQL; eliminates per-row UDF calls (fixes P003) |
| TVFs | 2 (`ufnGetAllCategories`, `ufnGetCustomerInformation`) | Out of migration scope | SalesLT utility functions not used in core ETL pipeline |
| Scalar UDF | 1 (`ufnGetSalesOrderStatusText`) | Out of migration scope | SalesLT utility; not referenced in bronze→gold pipeline |
| Views | 3 (SalesLT views) | Out of migration scope | SalesLT reporting views; not part of bronze→gold pipeline |
| Sequences | 1 (`SalesLT.SalesOrderNumber`) | Out of scope | Sequence is source-side; Snowflake uses `seq_` objects if needed |

---

## 2. Layer Architecture

```
[Source: SQL Server bronze.*_raw tables]
        ↓
[dbt Bronze Models — BRONZE schema — full-refresh]
        ↓
[dbt Silver Models — SILVER schema — incremental merge on natural key]
        ↓
[dbt Gold Models — GOLD schema — table / incremental]
```

---

## 3. Bronze Layer Mapping

> Purpose: direct copy of source raw tables, no business logic.  
> Materialisation: `table` (full-refresh).  
> Snowflake schema: `SAMPLE_PROJECT.BRONZE`

### 3.1 bronze_customers_raw

| Source object | Source column | Target model | Target column | SQL Server type | Snowflake type | Transformation | Notes |
|---|---|---|---|---|---|---|---|
| `bronze.customers_raw` | `customer_id` | `bronze_customers_raw` | `customer_id` | int | NUMBER(10,0) | Direct copy | Natural key |
| `bronze.customers_raw` | `first_name` | `bronze_customers_raw` | `first_name` | nvarchar(100) | VARCHAR(100) | Direct copy | |
| `bronze.customers_raw` | `last_name` | `bronze_customers_raw` | `last_name` | nvarchar(100) | VARCHAR(100) | Direct copy | |
| `bronze.customers_raw` | `email` | `bronze_customers_raw` | `email` | nvarchar(255) | VARCHAR(255) | Direct copy | |
| `bronze.customers_raw` | `phone` | `bronze_customers_raw` | `phone` | nvarchar(25) | VARCHAR(25) | Direct copy | |
| `bronze.customers_raw` | `city` | `bronze_customers_raw` | `city` | nvarchar(100) | VARCHAR(100) | Direct copy | |
| `bronze.customers_raw` | `state` | `bronze_customers_raw` | `state` | nvarchar(100) | VARCHAR(100) | Direct copy | |
| `bronze.customers_raw` | `country` | `bronze_customers_raw` | `country` | nvarchar(100) | VARCHAR(100) | Direct copy | |
| `bronze.customers_raw` | `customer_segment` | `bronze_customers_raw` | `customer_segment` | nvarchar(30) | VARCHAR(30) | Direct copy | |
| `bronze.customers_raw` | `is_active` | `bronze_customers_raw` | `is_active` | bit | BOOLEAN | Direct copy | |
| `bronze.customers_raw` | `source_system` | `bronze_customers_raw` | `source_system` | nvarchar(20) | VARCHAR(20) | Direct copy | |
| `bronze.customers_raw` | `load_dts` | `bronze_customers_raw` | `load_dts` | datetime2 | TIMESTAMP_NTZ | Direct copy | Watermark column |

### 3.2 bronze_orders_raw

| Source object | Source column | Target model | Target column | SQL Server type | Snowflake type | Transformation | Notes |
|---|---|---|---|---|---|---|---|
| `bronze.orders_raw` | `order_id` | `bronze_orders_raw` | `order_id` | int | NUMBER(10,0) | Direct copy | Natural key |
| `bronze.orders_raw` | `customer_id` | `bronze_orders_raw` | `customer_id` | int | NUMBER(10,0) | Direct copy | FK |
| `bronze.orders_raw` | `order_date` | `bronze_orders_raw` | `order_date` | date | DATE | Direct copy | |
| `bronze.orders_raw` | `order_status` | `bronze_orders_raw` | `order_status` | nvarchar(30) | VARCHAR(30) | Direct copy | |
| `bronze.orders_raw` | `channel` | `bronze_orders_raw` | `channel` | nvarchar(30) | VARCHAR(30) | Direct copy | Source for `dim_channel` |
| `bronze.orders_raw` | `currency_code` | `bronze_orders_raw` | `currency_code` | char(3) | CHAR(3) | Direct copy | |
| `bronze.orders_raw` | `shipping_city` | `bronze_orders_raw` | `shipping_city` | nvarchar(100) | VARCHAR(100) | Direct copy | |
| `bronze.orders_raw` | `shipping_state` | `bronze_orders_raw` | `shipping_state` | nvarchar(100) | VARCHAR(100) | Direct copy | |
| `bronze.orders_raw` | `shipping_country` | `bronze_orders_raw` | `shipping_country` | nvarchar(100) | VARCHAR(100) | Direct copy | |
| `bronze.orders_raw` | `source_system` | `bronze_orders_raw` | `source_system` | nvarchar(20) | VARCHAR(20) | Direct copy | |
| `bronze.orders_raw` | `load_dts` | `bronze_orders_raw` | `load_dts` | datetime2 | TIMESTAMP_NTZ | Direct copy | Watermark column |

### 3.3 bronze_order_items_raw

| Source object | Source column | Target model | Target column | SQL Server type | Snowflake type | Transformation | Notes |
|---|---|---|---|---|---|---|---|
| `bronze.order_items_raw` | `order_item_id` | `bronze_order_items_raw` | `order_item_id` | int | NUMBER(10,0) | Direct copy | Natural key |
| `bronze.order_items_raw` | `order_id` | `bronze_order_items_raw` | `order_id` | int | NUMBER(10,0) | Direct copy | FK |
| `bronze.order_items_raw` | `product_id` | `bronze_order_items_raw` | `product_id` | int | NUMBER(10,0) | Direct copy | FK |
| `bronze.order_items_raw` | `quantity` | `bronze_order_items_raw` | `quantity` | int | NUMBER(10,0) | Direct copy | |
| `bronze.order_items_raw` | `unit_price` | `bronze_order_items_raw` | `unit_price` | decimal(10,2) | NUMBER(10,2) | Direct copy | |
| `bronze.order_items_raw` | `discount_amount` | `bronze_order_items_raw` | `discount_amount` | decimal(10,2) | NUMBER(10,2) | Direct copy | |
| `bronze.order_items_raw` | `source_system` | `bronze_order_items_raw` | `source_system` | nvarchar(20) | VARCHAR(20) | Direct copy | |
| `bronze.order_items_raw` | `load_dts` | `bronze_order_items_raw` | `load_dts` | datetime2 | TIMESTAMP_NTZ | Direct copy | Watermark column |

### 3.4 bronze_payments_raw

| Source object | Source column | Target model | Target column | SQL Server type | Snowflake type | Transformation | Notes |
|---|---|---|---|---|---|---|---|
| `bronze.payments_raw` | `payment_id` | `bronze_payments_raw` | `payment_id` | int | NUMBER(10,0) | Direct copy | Natural key |
| `bronze.payments_raw` | `order_id` | `bronze_payments_raw` | `order_id` | int | NUMBER(10,0) | Direct copy | FK |
| `bronze.payments_raw` | `payment_date` | `bronze_payments_raw` | `payment_date` | date | DATE | Direct copy | |
| `bronze.payments_raw` | `payment_method` | `bronze_payments_raw` | `payment_method` | nvarchar(30) | VARCHAR(30) | Direct copy | |
| `bronze.payments_raw` | `payment_status` | `bronze_payments_raw` | `payment_status` | nvarchar(30) | VARCHAR(30) | Direct copy | |
| `bronze.payments_raw` | `amount` | `bronze_payments_raw` | `amount` | decimal(10,2) | NUMBER(10,2) | Direct copy | |
| `bronze.payments_raw` | `source_system` | `bronze_payments_raw` | `source_system` | nvarchar(20) | VARCHAR(20) | Direct copy | |
| `bronze.payments_raw` | `load_dts` | `bronze_payments_raw` | `load_dts` | datetime2 | TIMESTAMP_NTZ | Direct copy | Watermark column |

### 3.5 bronze_products_raw

| Source object | Source column | Target model | Target column | SQL Server type | Snowflake type | Transformation | Notes |
|---|---|---|---|---|---|---|---|
| `bronze.products_raw` | `product_id` | `bronze_products_raw` | `product_id` | int | NUMBER(10,0) | Direct copy | Natural key |
| `bronze.products_raw` | `product_name` | `bronze_products_raw` | `product_name` | nvarchar(100) | VARCHAR(100) | Direct copy | |
| `bronze.products_raw` | `category` | `bronze_products_raw` | `category` | nvarchar(50) | VARCHAR(50) | Direct copy | |
| `bronze.products_raw` | `brand` | `bronze_products_raw` | `brand` | nvarchar(50) | VARCHAR(50) | Direct copy | |
| `bronze.products_raw` | `color` | `bronze_products_raw` | `color` | nvarchar(30) | VARCHAR(30) | Direct copy | Nullable |
| `bronze.products_raw` | `list_price` | `bronze_products_raw` | `list_price` | decimal(10,2) | NUMBER(10,2) | Direct copy | |
| `bronze.products_raw` | `standard_cost` | `bronze_products_raw` | `standard_cost` | decimal(10,2) | NUMBER(10,2) | Direct copy | |
| `bronze.products_raw` | `is_discontinued` | `bronze_products_raw` | `is_discontinued` | bit | BOOLEAN | Direct copy | |
| `bronze.products_raw` | `source_system` | `bronze_products_raw` | `source_system` | nvarchar(20) | VARCHAR(20) | Direct copy | |
| `bronze.products_raw` | `load_dts` | `bronze_products_raw` | `load_dts` | datetime2 | TIMESTAMP_NTZ | Direct copy | Watermark column |

---

## 4. Silver Layer Mapping

> Purpose: cleansed, deduplicated, typed layer. Surrogate keys generated via `{{ dbt_utils.generate_surrogate_key([...]) }}`.  
> Materialisation: `incremental` using `unique_key = '<natural_key>_sk'`, merge strategy.  
> Snowflake schema: `SAMPLE_PROJECT.SILVER`  
> SP logic source: `dbo.usp_load_bronze_to_silver`

### 4.1 silver_customers

SP logic translated: deduplicate on `customer_id` keeping latest `load_dts`; apply `fn_normalize_text` to `first_name`, `last_name` (→ macro `normalize_text`); watermark filter (→ incremental `where` clause).

| Source model | Source column | Target model | Target column | Snowflake type | Transformation | Notes |
|---|---|---|---|---|---|---|
| `bronze_customers_raw` | `customer_id` | `silver_customers` | `customer_id` | NUMBER(10,0) | Direct | Natural key; dedup via `ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY load_dts DESC)` |
| `bronze_customers_raw` | `first_name` | `silver_customers` | `first_name` | VARCHAR(100) | `{{ normalize_text('first_name') }}` | Replaces `dbo.fn_normalize_text`; NULLIF(UPPER(TRIM())) |
| `bronze_customers_raw` | `last_name` | `silver_customers` | `last_name` | VARCHAR(100) | `{{ normalize_text('last_name') }}` | Same macro |
| `bronze_customers_raw` | `email` | `silver_customers` | `email` | VARCHAR(255) | Direct | |
| `bronze_customers_raw` | `phone` | `silver_customers` | `phone` | VARCHAR(25) | Direct | |
| `bronze_customers_raw` | `city` | `silver_customers` | `city` | VARCHAR(100) | Direct | |
| `bronze_customers_raw` | `state` | `silver_customers` | `state` | VARCHAR(100) | Direct | |
| `bronze_customers_raw` | `country` | `silver_customers` | `country` | VARCHAR(100) | Direct | |
| `bronze_customers_raw` | `customer_segment` | `silver_customers` | `customer_segment` | VARCHAR(30) | Direct | |
| `bronze_customers_raw` | `is_active` | `silver_customers` | `is_active` | BOOLEAN | Direct | |
| `bronze_customers_raw` | `source_system` | `silver_customers` | `source_system` | VARCHAR(20) | Direct | |
| `bronze_customers_raw` | `load_dts` | `silver_customers` | `load_dts` | TIMESTAMP_NTZ | Direct | Incremental filter column |
| _(derived)_ | — | `silver_customers` | `customer_sk` | VARCHAR | `{{ dbt_utils.generate_surrogate_key(['customer_id']) }}` | Surrogate key; replaces identity PK |

### 4.2 silver_products

| Source model | Source column | Target model | Target column | Snowflake type | Transformation | Notes |
|---|---|---|---|---|---|---|
| `bronze_products_raw` | `product_id` | `silver_products` | `product_id` | NUMBER(10,0) | Direct | Natural key; dedup on `product_id` |
| `bronze_products_raw` | `product_name` | `silver_products` | `product_name` | VARCHAR(100) | `{{ normalize_text('product_name') }}` | |
| `bronze_products_raw` | `category` | `silver_products` | `category` | VARCHAR(50) | Direct | |
| `bronze_products_raw` | `brand` | `silver_products` | `brand` | VARCHAR(50) | Direct | |
| `bronze_products_raw` | `color` | `silver_products` | `color` | VARCHAR(30) | Direct | Nullable |
| `bronze_products_raw` | `list_price` | `silver_products` | `list_price` | NUMBER(10,2) | Direct | |
| `bronze_products_raw` | `standard_cost` | `silver_products` | `standard_cost` | NUMBER(10,2) | Direct | |
| `bronze_products_raw` | `is_discontinued` | `silver_products` | `is_discontinued` | BOOLEAN | Direct | |
| `bronze_products_raw` | `source_system` | `silver_products` | `source_system` | VARCHAR(20) | Direct | |
| `bronze_products_raw` | `load_dts` | `silver_products` | `load_dts` | TIMESTAMP_NTZ | Direct | Incremental filter column |
| _(derived)_ | — | `silver_products` | `product_sk` | VARCHAR | `{{ dbt_utils.generate_surrogate_key(['product_id']) }}` | Surrogate key |

### 4.3 silver_orders

| Source model | Source column | Target model | Target column | Snowflake type | Transformation | Notes |
|---|---|---|---|---|---|---|
| `bronze_orders_raw` | `order_id` | `silver_orders` | `order_id` | NUMBER(10,0) | Direct | Natural key; dedup on `order_id` |
| `bronze_orders_raw` | `customer_id` | `silver_orders` | `customer_id` | NUMBER(10,0) | Direct | FK |
| `bronze_orders_raw` | `order_date` | `silver_orders` | `order_date` | DATE | Direct | |
| `bronze_orders_raw` | `order_status` | `silver_orders` | `order_status` | VARCHAR(30) | Direct | |
| `bronze_orders_raw` | `channel` | `silver_orders` | `channel` | VARCHAR(30) | Direct | Source for `dim_channel` |
| `bronze_orders_raw` | `currency_code` | `silver_orders` | `currency_code` | CHAR(3) | Direct | |
| `bronze_orders_raw` | `shipping_city` | `silver_orders` | `shipping_city` | VARCHAR(100) | Direct | |
| `bronze_orders_raw` | `shipping_state` | `silver_orders` | `shipping_state` | VARCHAR(100) | Direct | |
| `bronze_orders_raw` | `shipping_country` | `silver_orders` | `shipping_country` | VARCHAR(100) | Direct | |
| `bronze_orders_raw` | `source_system` | `silver_orders` | `source_system` | VARCHAR(20) | Direct | |
| `bronze_orders_raw` | `load_dts` | `silver_orders` | `load_dts` | TIMESTAMP_NTZ | Direct | Incremental filter column |
| _(derived)_ | — | `silver_orders` | `order_sk` | VARCHAR | `{{ dbt_utils.generate_surrogate_key(['order_id']) }}` | Surrogate key |

### 4.4 silver_order_items

| Source model | Source column | Target model | Target column | Snowflake type | Transformation | Notes |
|---|---|---|---|---|---|---|
| `bronze_order_items_raw` | `order_item_id` | `silver_order_items` | `order_item_id` | NUMBER(10,0) | Direct | Natural key; dedup on `order_item_id` |
| `bronze_order_items_raw` | `order_id` | `silver_order_items` | `order_id` | NUMBER(10,0) | Direct | FK |
| `bronze_order_items_raw` | `product_id` | `silver_order_items` | `product_id` | NUMBER(10,0) | Direct | FK |
| `bronze_order_items_raw` | `quantity` | `silver_order_items` | `quantity` | NUMBER(10,0) | Direct | |
| `bronze_order_items_raw` | `unit_price` | `silver_order_items` | `unit_price` | NUMBER(10,2) | Direct | |
| `bronze_order_items_raw` | `discount_amount` | `silver_order_items` | `discount_amount` | NUMBER(10,2) | Direct | |
| `bronze_order_items_raw` | `source_system` | `silver_order_items` | `source_system` | VARCHAR(20) | Direct | |
| `bronze_order_items_raw` | `load_dts` | `silver_order_items` | `load_dts` | TIMESTAMP_NTZ | Direct | Incremental filter column |
| _(derived)_ | — | `silver_order_items` | `order_item_sk` | VARCHAR | `{{ dbt_utils.generate_surrogate_key(['order_item_id']) }}` | Surrogate key |

### 4.5 silver_payments

| Source model | Source column | Target model | Target column | Snowflake type | Transformation | Notes |
|---|---|---|---|---|---|---|
| `bronze_payments_raw` | `payment_id` | `silver_payments` | `payment_id` | NUMBER(10,0) | Direct | Natural key; dedup on `payment_id` |
| `bronze_payments_raw` | `order_id` | `silver_payments` | `order_id` | NUMBER(10,0) | Direct | FK |
| `bronze_payments_raw` | `payment_date` | `silver_payments` | `payment_date` | DATE | Direct | |
| `bronze_payments_raw` | `payment_method` | `silver_payments` | `payment_method` | VARCHAR(30) | Direct | |
| `bronze_payments_raw` | `payment_status` | `silver_payments` | `payment_status` | VARCHAR(30) | Direct | |
| `bronze_payments_raw` | `amount` | `silver_payments` | `amount` | NUMBER(10,2) | Direct | |
| `bronze_payments_raw` | `source_system` | `silver_payments` | `source_system` | VARCHAR(20) | Direct | |
| `bronze_payments_raw` | `load_dts` | `silver_payments` | `load_dts` | TIMESTAMP_NTZ | Direct | Incremental filter column |
| _(derived)_ | — | `silver_payments` | `payment_sk` | VARCHAR | `{{ dbt_utils.generate_surrogate_key(['payment_id']) }}` | Surrogate key |

---

## 5. Gold Layer Mapping

> Purpose: dimensional model (Kimball-style star schema). Business logic inlined from `dbo.usp_load_silver_to_gold`.  
> Materialisation: `table` for all gold models (incremental supported via `unique_key` for high-volume fact tables).  
> Snowflake schema: `SAMPLE_PROJECT.GOLD`

### 5.1 gold_dim_customer

Source: `silver_customers`

| Source column | Target column | Snowflake type | Transformation | Notes |
|---|---|---|---|---|
| `customer_sk` | `customer_key` | VARCHAR | Direct | Surrogate key (replaces identity int) |
| `customer_id` | `customer_id` | NUMBER(10,0) | Direct | Business key |
| `first_name` | `first_name` | VARCHAR(100) | Direct | Already normalised at silver |
| `last_name` | `last_name` | VARCHAR(100) | Direct | |
| `email` | `email` | VARCHAR(255) | Direct | |
| `city` | `city` | VARCHAR(100) | Direct | |
| `state` | `state` | VARCHAR(100) | Direct | |
| `country` | `country` | VARCHAR(100) | Direct | |
| `customer_segment` | `customer_segment` | VARCHAR(30) | Direct | |
| `is_active` | `is_active` | BOOLEAN | Direct | |

### 5.2 gold_dim_product

Source: `silver_products`

| Source column | Target column | Snowflake type | Transformation | Notes |
|---|---|---|---|---|
| `product_sk` | `product_key` | VARCHAR | Direct | Surrogate key |
| `product_id` | `product_id` | NUMBER(10,0) | Direct | Business key |
| `product_name` | `product_name` | VARCHAR(100) | Direct | Already normalised at silver |
| `category` | `category` | VARCHAR(50) | Direct | |
| `brand` | `brand` | VARCHAR(50) | Direct | |
| `color` | `color` | VARCHAR(30) | Direct | Nullable |
| `list_price` | `list_price` | NUMBER(10,2) | Direct | |
| `standard_cost` | `standard_cost` | NUMBER(10,2) | Direct | |
| `is_discontinued` | `is_discontinued` | BOOLEAN | Direct | |

### 5.3 gold_dim_date

Source: `silver_orders` (date spine generated from `order_date`); replaces `dbo.fn_date_key` logic.

| Source | Target column | Snowflake type | Transformation | Notes |
|---|---|---|---|---|
| _(derived)_ | `date_key` | NUMBER(8,0) | `CAST(TO_CHAR(d.full_date, 'YYYYMMDD') AS INT)` | Replaces `dbo.fn_date_key`; YYYYMMDD integer |
| _(date spine)_ | `full_date` | DATE | `DATEADD(day, seq, min_date)` | Generated via dbt `dbt_utils.date_spine` macro |
| _(derived)_ | `calendar_year` | NUMBER(4,0) | `YEAR(full_date)` | |
| _(derived)_ | `calendar_month` | NUMBER(2,0) | `MONTH(full_date)` | |
| _(derived)_ | `month_name` | VARCHAR(20) | `MONTHNAME(full_date)` | |
| _(derived)_ | `calendar_day` | NUMBER(2,0) | `DAY(full_date)` | |
| _(derived)_ | `quarter_number` | NUMBER(1,0) | `QUARTER(full_date)` | |
| _(derived)_ | `is_weekend` | BOOLEAN | `DAYOFWEEK(full_date) IN (1,7)` | Snowflake: 1=Sun, 7=Sat |

### 5.4 gold_dim_channel

Source: `silver_orders` (distinct `channel` values)

| Source column | Target column | Snowflake type | Transformation | Notes |
|---|---|---|---|---|
| _(derived)_ | `channel_key` | VARCHAR | `{{ dbt_utils.generate_surrogate_key(['channel']) }}` | Surrogate key; replaces identity int |
| `channel` | `channel_name` | VARCHAR(30) | Direct | Distinct from `silver_orders` |

### 5.5 gold_fact_sales

Sources: `silver_order_items` ⋈ `silver_orders` ⋈ `gold_dim_customer` ⋈ `gold_dim_product` ⋈ `gold_dim_date` ⋈ `gold_dim_channel`

| Source table | Source column | Target column | Snowflake type | Transformation | Notes |
|---|---|---|---|---|---|
| `silver_order_items` | `order_item_sk` | `sales_key` | VARCHAR | Direct | Grain key; replaces identity |
| `silver_order_items` | `order_id` | `order_id` | NUMBER(10,0) | Direct | |
| `silver_order_items` | `order_item_id` | `order_item_id` | NUMBER(10,0) | Direct | |
| `gold_dim_customer` | `customer_key` | `customer_key` | VARCHAR | FK join via `silver_orders.customer_id` | |
| `gold_dim_product` | `product_key` | `product_key` | VARCHAR | FK join via `silver_order_items.product_id` | |
| `gold_dim_date` | `date_key` | `date_key` | NUMBER(8,0) | FK join via `silver_orders.order_date` | |
| `gold_dim_channel` | `channel_key` | `channel_key` | VARCHAR | FK join via `silver_orders.channel` | |
| `silver_orders` | `order_status` | `order_status` | VARCHAR(30) | Direct | |
| `silver_order_items` | `quantity` | `quantity` | NUMBER(10,0) | Direct | |
| `silver_order_items` | `unit_price` | `unit_price` | NUMBER(10,2) | Direct | |
| `silver_order_items` | `discount_amount` | `discount_amount` | NUMBER(10,2) | Direct | |
| _(derived)_ | — | `gross_amount` | NUMBER(12,2) | `quantity * unit_price` | Replaces SP computed column |
| _(derived)_ | — | `net_amount` | NUMBER(12,2) | `(quantity * unit_price) - discount_amount` | Replaces SP computed column |
| `silver_order_items` | `load_dts` | `load_dts` | TIMESTAMP_NTZ | Direct | |

### 5.6 gold_fact_payments

Sources: `silver_payments` ⋈ `silver_orders` ⋈ `gold_dim_customer` ⋈ `gold_dim_date`

| Source table | Source column | Target column | Snowflake type | Transformation | Notes |
|---|---|---|---|---|---|
| `silver_payments` | `payment_sk` | `payment_key` | VARCHAR | Direct | Grain key; replaces identity |
| `silver_payments` | `payment_id` | `payment_id` | NUMBER(10,0) | Direct | |
| `silver_payments` | `order_id` | `order_id` | NUMBER(10,0) | Direct | |
| `gold_dim_customer` | `customer_key` | `customer_key` | VARCHAR | FK join via `silver_orders.customer_id` | |
| `gold_dim_date` | `date_key` | `date_key` | NUMBER(8,0) | FK join via `silver_payments.payment_date` | |
| `silver_payments` | `payment_method` | `payment_method` | VARCHAR(30) | Direct | |
| `silver_payments` | `payment_status` | `payment_status` | VARCHAR(30) | Direct | |
| `silver_payments` | `amount` | `amount` | NUMBER(10,2) | Direct | |
| `silver_payments` | `load_dts` | `load_dts` | TIMESTAMP_NTZ | Direct | |

---

## 6. UDF → dbt Macro Translation

| SQL Server UDF | Type | dbt macro name | Snowflake equivalent logic | Migration note |
|---|---|---|---|---|
| `dbo.fn_date_key(@date DATE)` | Scalar | `generate_date_key(col)` | `CAST(TO_CHAR({{ col }}, 'YYYYMMDD') AS INT)` | Fixes C003/P003 — inlined; no per-row scalar call |
| `dbo.fn_normalize_text(@value NVARCHAR)` | Scalar | `normalize_text(col)` | `NULLIF(UPPER(TRIM({{ col }})), '')` | Inlined; eliminates per-row scalar UDF (P003) |
| `dbo.fn_should_load(@load_dts, @watermark)` | Scalar | _(incremental `where` clause)_ | `where load_dts > (select max(load_dts) from {{ this }})` | Replaced by dbt incremental predicate; no explicit macro needed |

---

## 7. Out-of-Scope Objects

| Object | Reason |
|---|---|
| `dbo.uspLogError` | Error utility SP; no equivalent needed in dbt pipelines |
| `dbo.uspPrintError` | Error utility SP; no equivalent needed in dbt pipelines |
| `dbo.ufnGetAllCategories` | SalesLT utility TVF; not used in bronze→gold pipeline |
| `dbo.ufnGetCustomerInformation` | SalesLT utility ITVF; not used in core ETL |
| `dbo.ufnGetSalesOrderStatusText` | SalesLT scalar; not used in core ETL |
| `SalesLT.vGetAllCategories` | SalesLT reporting view |
| `SalesLT.vProductAndDescription` | SalesLT reporting view |
| `SalesLT.vProductModelCatalogDescription` | SalesLT reporting view with XML columns; not migratable to standard dbt SQL |
| `sys.database_firewall_rules` | System view |
| `SalesLT.*` tables | AdventureWorks reference data; used as upstream source for bronze population, not migrated as dbt models |
| `dbo.BuildVersion`, `dbo.ErrorLog` | System/utility tables |
| `SalesLT.SalesOrderNumber` sequence | Source-side sequence; Snowflake sequences defined separately if needed |

---

## 8. Key Risks from Analysis Reports

| Risk | Severity | Source object | dbt mitigation |
|---|---|---|---|
| `SELECT *` in SP (C002) | MEDIUM | `dbo.usp_load_bronze_to_silver` | dbt models enumerate columns explicitly |
| Missing TRY/CATCH on functions (C006) | MEDIUM | `fn_date_key`, `fn_normalize_text`, `fn_should_load`, `ufnGetAllCategories`, `ufnGetCustomerInformation`, `ufnGetSalesOrderStatusText` | Logic inlined as macros; no error handling needed at macro level |
| Scalar UDF per-row calls (P003) — 62 occurrences | HIGH | `dbo.usp_load_bronze_to_silver` | All three UDFs replaced by inlined macros and incremental predicate |
| Missing explicit transactions (P006) | MEDIUM | `usp_load_bronze_to_silver`, `usp_load_silver_to_gold` | dbt handles transactions per model run automatically |

---

## 9. Human Approval Gate

| Field | Value |
|---|---|
| Reviewed by | Human |
| Review date | 2026-06-21 |
| Decision | APPROVED |
| Rejection reason (if rejected) | N/A |

> **Do not proceed to specs.md until this gate is marked APPROVED.**
