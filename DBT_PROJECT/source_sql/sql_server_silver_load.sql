/*
Silver load script.

Creates silver tables and the bronze-to-silver stored procedure, then runs it.
Run bronze_load first.
*/

SET NOCOUNT ON;

IF SCHEMA_ID('silver') IS NULL EXEC('CREATE SCHEMA silver');

DROP TABLE IF EXISTS silver.payments;
DROP TABLE IF EXISTS silver.order_items;
DROP TABLE IF EXISTS silver.orders;
DROP TABLE IF EXISTS silver.products;
DROP TABLE IF EXISTS silver.customers;

CREATE TABLE silver.customers (
    customer_id      INT PRIMARY KEY,
    first_name       NVARCHAR(50) NOT NULL,
    last_name        NVARCHAR(50) NOT NULL,
    email            NVARCHAR(255) NOT NULL,
    phone            NVARCHAR(25) NULL,
    city             NVARCHAR(50) NULL,
    state            NVARCHAR(50) NULL,
    country          NVARCHAR(50) NULL,
    customer_segment NVARCHAR(30) NOT NULL,
    is_active        BIT NOT NULL,
    source_system    NVARCHAR(20) NOT NULL,
    load_dts         DATETIME2(0) NOT NULL
);

CREATE TABLE silver.products (
    product_id      INT PRIMARY KEY,
    product_name    NVARCHAR(100) NOT NULL,
    category        NVARCHAR(50) NOT NULL,
    brand           NVARCHAR(50) NOT NULL,
    color           NVARCHAR(30) NULL,
    list_price      DECIMAL(10,2) NOT NULL,
    standard_cost   DECIMAL(10,2) NOT NULL,
    is_discontinued BIT NOT NULL,
    source_system   NVARCHAR(20) NOT NULL,
    load_dts        DATETIME2(0) NOT NULL
);

CREATE TABLE silver.orders (
    order_id         INT PRIMARY KEY,
    customer_id      INT NOT NULL,
    order_date       DATE NOT NULL,
    order_status     NVARCHAR(30) NOT NULL,
    channel          NVARCHAR(30) NOT NULL,
    currency_code    CHAR(3) NOT NULL,
    shipping_city    NVARCHAR(50) NULL,
    shipping_state   NVARCHAR(50) NULL,
    shipping_country NVARCHAR(50) NULL,
    source_system    NVARCHAR(20) NOT NULL,
    load_dts         DATETIME2(0) NOT NULL
);

CREATE TABLE silver.order_items (
    order_item_id   INT PRIMARY KEY,
    order_id        INT NOT NULL,
    product_id      INT NOT NULL,
    quantity        INT NOT NULL,
    unit_price      DECIMAL(10,2) NOT NULL,
    discount_amount DECIMAL(10,2) NOT NULL,
    source_system   NVARCHAR(20) NOT NULL,
    load_dts        DATETIME2(0) NOT NULL
);

CREATE TABLE silver.payments (
    payment_id     INT PRIMARY KEY,
    order_id       INT NOT NULL,
    payment_date   DATE NOT NULL,
    payment_method NVARCHAR(30) NOT NULL,
    payment_status NVARCHAR(30) NOT NULL,
    amount         DECIMAL(10,2) NOT NULL,
    source_system  NVARCHAR(20) NOT NULL,
    load_dts       DATETIME2(0) NOT NULL
);

GO

CREATE OR ALTER FUNCTION dbo.fn_normalize_text(@value NVARCHAR(4000))
RETURNS NVARCHAR(4000)
AS
BEGIN
    RETURN NULLIF(UPPER(LTRIM(RTRIM(@value))), N'');
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_should_load(
    @load_dts DATETIME2(0),
    @watermark DATETIME2(0)
)
RETURNS BIT
AS
BEGIN
    RETURN CASE
        WHEN @watermark IS NULL THEN 1
        WHEN @load_dts > @watermark THEN 1
        ELSE 0
    END;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_load_bronze_to_silver
    @load_mode NVARCHAR(20) = N'FULL',
    @watermark DATETIME2(0) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @normalized_mode NVARCHAR(20) = UPPER(LTRIM(RTRIM(@load_mode)));

    IF @normalized_mode = N'FULL'
    BEGIN
        DELETE FROM silver.payments;
        DELETE FROM silver.order_items;
        DELETE FROM silver.orders;
        DELETE FROM silver.products;
        DELETE FROM silver.customers;
        SET @watermark = NULL;
    END
    ELSE IF @watermark IS NULL
    BEGIN
        SELECT @watermark = MAX(load_dts)
        FROM (
            SELECT MAX(load_dts) AS load_dts FROM silver.customers
            UNION ALL SELECT MAX(load_dts) FROM silver.products
            UNION ALL SELECT MAX(load_dts) FROM silver.orders
            UNION ALL SELECT MAX(load_dts) FROM silver.order_items
            UNION ALL SELECT MAX(load_dts) FROM silver.payments
        ) AS source_watermark;
    END

    ;WITH ranked_customers AS (
        SELECT *, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY load_dts DESC) AS rn
        FROM bronze.customers_raw
        WHERE dbo.fn_should_load(load_dts, @watermark) = 1
    )
    DELETE target
    FROM silver.customers AS target
    INNER JOIN (
        SELECT DISTINCT customer_id
        FROM ranked_customers
        WHERE rn = 1
    ) AS source_rows
        ON source_rows.customer_id = target.customer_id;

    ;WITH ranked_customers AS (
        SELECT *, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY load_dts DESC) AS rn
        FROM bronze.customers_raw
        WHERE dbo.fn_should_load(load_dts, @watermark) = 1
    )
    INSERT INTO silver.customers (
        customer_id, first_name, last_name, email, phone, city, state, country,
        customer_segment, is_active, source_system, load_dts
    )
    SELECT customer_id, dbo.fn_normalize_text(first_name), dbo.fn_normalize_text(last_name), LOWER(LTRIM(RTRIM(email))), phone,
           dbo.fn_normalize_text(city), dbo.fn_normalize_text(state), dbo.fn_normalize_text(country),
           dbo.fn_normalize_text(customer_segment), is_active, source_system, load_dts
    FROM ranked_customers
    WHERE rn = 1;

    ;WITH ranked_products AS (
        SELECT *, ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY load_dts DESC) AS rn
        FROM bronze.products_raw
        WHERE dbo.fn_should_load(load_dts, @watermark) = 1
    )
    DELETE target
    FROM silver.products AS target
    INNER JOIN (
        SELECT DISTINCT product_id
        FROM ranked_products
        WHERE rn = 1
    ) AS source_rows
        ON source_rows.product_id = target.product_id;

    ;WITH ranked_products AS (
        SELECT *, ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY load_dts DESC) AS rn
        FROM bronze.products_raw
        WHERE dbo.fn_should_load(load_dts, @watermark) = 1
    )
    INSERT INTO silver.products (
        product_id, product_name, category, brand, color, list_price, standard_cost, is_discontinued, source_system, load_dts
    )
    SELECT product_id, dbo.fn_normalize_text(product_name), dbo.fn_normalize_text(category), dbo.fn_normalize_text(brand),
           dbo.fn_normalize_text(color), list_price, standard_cost, is_discontinued, source_system, load_dts
    FROM ranked_products
    WHERE rn = 1;

    ;WITH ranked_orders AS (
        SELECT *, ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY load_dts DESC) AS rn
        FROM bronze.orders_raw
        WHERE dbo.fn_should_load(load_dts, @watermark) = 1
    )
    DELETE target
    FROM silver.orders AS target
    INNER JOIN (
        SELECT DISTINCT order_id
        FROM ranked_orders
        WHERE rn = 1
    ) AS source_rows
        ON source_rows.order_id = target.order_id;

    ;WITH ranked_orders AS (
        SELECT *, ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY load_dts DESC) AS rn
        FROM bronze.orders_raw
        WHERE dbo.fn_should_load(load_dts, @watermark) = 1
    )
    INSERT INTO silver.orders (
        order_id, customer_id, order_date, order_status, channel, currency_code,
        shipping_city, shipping_state, shipping_country, source_system, load_dts
    )
    SELECT order_id, customer_id, order_date, dbo.fn_normalize_text(order_status), dbo.fn_normalize_text(channel),
           dbo.fn_normalize_text(currency_code), dbo.fn_normalize_text(shipping_city), dbo.fn_normalize_text(shipping_state),
           dbo.fn_normalize_text(shipping_country), source_system, load_dts
    FROM ranked_orders
    WHERE rn = 1;

    DELETE target
    FROM silver.order_items AS target
    INNER JOIN bronze.order_items_raw AS source_rows
        ON source_rows.order_item_id = target.order_item_id
    WHERE dbo.fn_should_load(source_rows.load_dts, @watermark) = 1;

    INSERT INTO silver.order_items (
        order_item_id, order_id, product_id, quantity, unit_price, discount_amount, source_system, load_dts
    )
    SELECT order_item_id, order_id, product_id, quantity, unit_price, discount_amount, source_system, load_dts
    FROM bronze.order_items_raw
    WHERE dbo.fn_should_load(load_dts, @watermark) = 1;

    DELETE target
    FROM silver.payments AS target
    INNER JOIN bronze.payments_raw AS source_rows
        ON source_rows.payment_id = target.payment_id
    WHERE dbo.fn_should_load(source_rows.load_dts, @watermark) = 1;

    INSERT INTO silver.payments (
        payment_id, order_id, payment_date, payment_method, payment_status, amount, source_system, load_dts
    )
    SELECT payment_id, order_id, payment_date, dbo.fn_normalize_text(payment_method), dbo.fn_normalize_text(payment_status),
           amount, source_system, load_dts
    FROM bronze.payments_raw
    WHERE dbo.fn_should_load(load_dts, @watermark) = 1;
END;
GO

EXEC dbo.usp_load_bronze_to_silver @load_mode = N'FULL';

SELECT 'Silver rows' AS layer_name, 'customers' AS object_name, COUNT(*) AS row_count FROM silver.customers
UNION ALL SELECT 'Silver rows', 'products', COUNT(*) FROM silver.products
UNION ALL SELECT 'Silver rows', 'orders', COUNT(*) FROM silver.orders
UNION ALL SELECT 'Silver rows', 'order_items', COUNT(*) FROM silver.order_items
UNION ALL SELECT 'Silver rows', 'payments', COUNT(*) FROM silver.payments;