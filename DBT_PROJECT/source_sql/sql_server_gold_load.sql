/*
Gold load script.

Creates gold dimension and fact tables plus the silver-to-gold stored procedure,
then runs it. Run bronze_load and silver_load first.
*/

SET NOCOUNT ON;

IF SCHEMA_ID('gold') IS NULL EXEC('CREATE SCHEMA gold');

DROP TABLE IF EXISTS gold.fact_payments;
DROP TABLE IF EXISTS gold.fact_sales;
DROP TABLE IF EXISTS gold.dim_channel;
DROP TABLE IF EXISTS gold.dim_date;
DROP TABLE IF EXISTS gold.dim_product;
DROP TABLE IF EXISTS gold.dim_customer;

CREATE TABLE gold.dim_customer (
    customer_key     INT IDENTITY(1,1) PRIMARY KEY,
    customer_id      INT NOT NULL UNIQUE,
    first_name       NVARCHAR(50) NOT NULL,
    last_name        NVARCHAR(50) NOT NULL,
    email            NVARCHAR(255) NOT NULL,
    city             NVARCHAR(50) NULL,
    state            NVARCHAR(50) NULL,
    country          NVARCHAR(50) NULL,
    customer_segment NVARCHAR(30) NOT NULL,
    is_active        BIT NOT NULL
);

CREATE TABLE gold.dim_product (
    product_key     INT IDENTITY(1,1) PRIMARY KEY,
    product_id      INT NOT NULL UNIQUE,
    product_name    NVARCHAR(100) NOT NULL,
    category        NVARCHAR(50) NOT NULL,
    brand           NVARCHAR(50) NOT NULL,
    color           NVARCHAR(30) NULL,
    list_price      DECIMAL(10,2) NOT NULL,
    standard_cost   DECIMAL(10,2) NOT NULL,
    is_discontinued BIT NOT NULL
);

CREATE TABLE gold.dim_date (
    date_key       INT PRIMARY KEY,
    full_date      DATE NOT NULL UNIQUE,
    calendar_year  SMALLINT NOT NULL,
    calendar_month TINYINT NOT NULL,
    month_name     NVARCHAR(20) NOT NULL,
    calendar_day   TINYINT NOT NULL,
    quarter_number TINYINT NOT NULL,
    is_weekend     BIT NOT NULL
);

CREATE TABLE gold.dim_channel (
    channel_key   INT IDENTITY(1,1) PRIMARY KEY,
    channel_name  NVARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE gold.fact_sales (
    sales_key       INT IDENTITY(1,1) PRIMARY KEY,
    order_id        INT NOT NULL,
    order_item_id   INT NOT NULL,
    customer_key    INT NOT NULL,
    product_key     INT NOT NULL,
    date_key        INT NOT NULL,
    channel_key     INT NOT NULL,
    order_status    NVARCHAR(30) NOT NULL,
    quantity        INT NOT NULL,
    unit_price      DECIMAL(10,2) NOT NULL,
    discount_amount DECIMAL(10,2) NOT NULL,
    gross_amount    DECIMAL(12,2) NOT NULL,
    net_amount      DECIMAL(12,2) NOT NULL,
    load_dts        DATETIME2(0) NOT NULL,
    CONSTRAINT FK_fact_sales_customer FOREIGN KEY (customer_key) REFERENCES gold.dim_customer(customer_key),
    CONSTRAINT FK_fact_sales_product FOREIGN KEY (product_key) REFERENCES gold.dim_product(product_key),
    CONSTRAINT FK_fact_sales_date FOREIGN KEY (date_key) REFERENCES gold.dim_date(date_key),
    CONSTRAINT FK_fact_sales_channel FOREIGN KEY (channel_key) REFERENCES gold.dim_channel(channel_key)
);

CREATE TABLE gold.fact_payments (
    payment_key     INT IDENTITY(1,1) PRIMARY KEY,
    payment_id      INT NOT NULL,
    order_id        INT NOT NULL,
    customer_key    INT NOT NULL,
    date_key        INT NOT NULL,
    payment_method  NVARCHAR(30) NOT NULL,
    payment_status  NVARCHAR(30) NOT NULL,
    amount          DECIMAL(10,2) NOT NULL,
    load_dts        DATETIME2(0) NOT NULL,
    CONSTRAINT FK_fact_payments_customer FOREIGN KEY (customer_key) REFERENCES gold.dim_customer(customer_key),
    CONSTRAINT FK_fact_payments_date FOREIGN KEY (date_key) REFERENCES gold.dim_date(date_key)
);

GO

CREATE OR ALTER FUNCTION dbo.fn_normalize_text(@value NVARCHAR(4000))
RETURNS NVARCHAR(4000)
AS
BEGIN
    RETURN NULLIF(UPPER(LTRIM(RTRIM(@value))), N'');
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_date_key(@date_value DATE)
RETURNS INT
AS
BEGIN
    RETURN CONVERT(INT, CONVERT(CHAR(8), @date_value, 112));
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

CREATE OR ALTER PROCEDURE dbo.usp_load_silver_to_gold
    @load_mode NVARCHAR(20) = N'FULL',
    @watermark DATETIME2(0) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @normalized_mode NVARCHAR(20) = UPPER(LTRIM(RTRIM(@load_mode)));

    IF @normalized_mode = N'FULL'
    BEGIN
        DELETE FROM gold.fact_payments;
        DELETE FROM gold.fact_sales;
        DELETE FROM gold.dim_channel;
        DELETE FROM gold.dim_date;
        DELETE FROM gold.dim_product;
        DELETE FROM gold.dim_customer;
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

    DELETE target
    FROM gold.fact_sales AS target
    INNER JOIN silver.order_items AS source_rows
        ON source_rows.order_item_id = target.order_item_id
    WHERE dbo.fn_should_load(source_rows.load_dts, @watermark) = 1;

    DELETE target
    FROM gold.fact_payments AS target
    INNER JOIN silver.payments AS source_rows
        ON source_rows.payment_id = target.payment_id
    WHERE dbo.fn_should_load(source_rows.load_dts, @watermark) = 1;

    DELETE target
    FROM gold.dim_customer AS target
    INNER JOIN silver.customers AS source_rows
        ON source_rows.customer_id = target.customer_id
    WHERE dbo.fn_should_load(source_rows.load_dts, @watermark) = 1;

    DELETE target
    FROM gold.dim_product AS target
    INNER JOIN silver.products AS source_rows
        ON source_rows.product_id = target.product_id
    WHERE dbo.fn_should_load(source_rows.load_dts, @watermark) = 1;

    INSERT INTO gold.dim_customer (
        customer_id, first_name, last_name, email, city, state, country, customer_segment, is_active
    )
    SELECT customer_id, dbo.fn_normalize_text(first_name), dbo.fn_normalize_text(last_name), LOWER(LTRIM(RTRIM(email))),
           dbo.fn_normalize_text(city), dbo.fn_normalize_text(state), dbo.fn_normalize_text(country),
           dbo.fn_normalize_text(customer_segment), is_active
    FROM silver.customers AS source_rows
    WHERE dbo.fn_should_load(source_rows.load_dts, @watermark) = 1;

    INSERT INTO gold.dim_product (
        product_id, product_name, category, brand, color, list_price, standard_cost, is_discontinued
    )
    SELECT product_id, dbo.fn_normalize_text(product_name), dbo.fn_normalize_text(category), dbo.fn_normalize_text(brand),
           dbo.fn_normalize_text(color), list_price, standard_cost, is_discontinued
    FROM silver.products AS source_rows
    WHERE dbo.fn_should_load(source_rows.load_dts, @watermark) = 1;

    INSERT INTO gold.dim_channel (channel_name)
    SELECT DISTINCT dbo.fn_normalize_text(source_rows.channel)
    FROM silver.orders AS source_rows
    WHERE dbo.fn_should_load(source_rows.load_dts, @watermark) = 1
      AND NOT EXISTS (
          SELECT 1
          FROM gold.dim_channel AS existing_channels
          WHERE existing_channels.channel_name = dbo.fn_normalize_text(source_rows.channel)
      );

    INSERT INTO gold.dim_date (
        date_key, full_date, calendar_year, calendar_month, month_name,
        calendar_day, quarter_number, is_weekend
    )
    SELECT DISTINCT dbo.fn_date_key(source_dates.calendar_date), source_dates.calendar_date, YEAR(source_dates.calendar_date),
           MONTH(source_dates.calendar_date), DATENAME(MONTH, source_dates.calendar_date), DAY(source_dates.calendar_date),
           DATEPART(QUARTER, source_dates.calendar_date),
           CASE WHEN DATENAME(WEEKDAY, source_dates.calendar_date) IN (N'Saturday', N'Sunday') THEN 1 ELSE 0 END
    FROM (
        SELECT order_date AS calendar_date
        FROM silver.orders
        WHERE dbo.fn_should_load(load_dts, @watermark) = 1
        UNION ALL
        SELECT payment_date
        FROM silver.payments
        WHERE dbo.fn_should_load(load_dts, @watermark) = 1
    ) AS source_dates
        WHERE source_dates.calendar_date IS NOT NULL
            AND NOT EXISTS (
        SELECT 1
        FROM gold.dim_date AS existing_dates
        WHERE existing_dates.date_key = dbo.fn_date_key(source_dates.calendar_date)
            );

    INSERT INTO gold.fact_sales (
        order_id, order_item_id, customer_key, product_key, date_key, channel_key,
        order_status, quantity, unit_price, discount_amount, gross_amount, net_amount, load_dts
    )
    SELECT oi.order_id, oi.order_item_id, c.customer_key, p.product_key,
           dbo.fn_date_key(o.order_date) AS date_key, ch.channel_key,
           dbo.fn_normalize_text(o.order_status), oi.quantity, oi.unit_price, oi.discount_amount,
           CAST(oi.quantity * oi.unit_price AS DECIMAL(12,2)),
           CAST(oi.quantity * oi.unit_price - oi.discount_amount AS DECIMAL(12,2)),
           oi.load_dts
    FROM silver.order_items AS oi
    INNER JOIN silver.orders AS o ON o.order_id = oi.order_id
    INNER JOIN gold.dim_customer AS c ON c.customer_id = o.customer_id
    INNER JOIN gold.dim_product AS p ON p.product_id = oi.product_id
    INNER JOIN gold.dim_channel AS ch ON ch.channel_name = dbo.fn_normalize_text(o.channel)
    WHERE dbo.fn_should_load(oi.load_dts, @watermark) = 1;

    INSERT INTO gold.fact_payments (
        payment_id, order_id, customer_key, date_key, payment_method, payment_status, amount, load_dts
    )
    SELECT pay.payment_id, pay.order_id, c.customer_key,
           dbo.fn_date_key(pay.payment_date) AS date_key,
           dbo.fn_normalize_text(pay.payment_method), dbo.fn_normalize_text(pay.payment_status), pay.amount, pay.load_dts
    FROM silver.payments AS pay
    INNER JOIN silver.orders AS o ON o.order_id = pay.order_id
    INNER JOIN gold.dim_customer AS c ON c.customer_id = o.customer_id
    WHERE dbo.fn_should_load(pay.load_dts, @watermark) = 1;
END;
GO

EXEC dbo.usp_load_silver_to_gold @load_mode = N'FULL';

SELECT 'Gold rows' AS layer_name, 'dim_customer' AS object_name, COUNT(*) AS row_count FROM gold.dim_customer
UNION ALL SELECT 'Gold rows', 'dim_product', COUNT(*) FROM gold.dim_product
UNION ALL SELECT 'Gold rows', 'dim_date', COUNT(*) FROM gold.dim_date
UNION ALL SELECT 'Gold rows', 'dim_channel', COUNT(*) FROM gold.dim_channel
UNION ALL SELECT 'Gold rows', 'fact_sales', COUNT(*) FROM gold.fact_sales
UNION ALL SELECT 'Gold rows', 'fact_payments', COUNT(*) FROM gold.fact_payments;