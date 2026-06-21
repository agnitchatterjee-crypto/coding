/*
End-to-end SQL Server warehouse bootstrap for the retail domain.

What this script creates:
- Schemas: bronze, silver, gold
- Bronze: raw operational tables with sample data and one intentional duplicate customer row
- Silver: cleansed / deduplicated tables
- Gold: star schema with dimensions and facts

Run this against the target database after connecting in SSMS, Azure Data Studio,
or sqlcmd. The script is rerunnable.
*/

SET NOCOUNT ON;

IF SCHEMA_ID('bronze') IS NULL EXEC('CREATE SCHEMA bronze');
IF SCHEMA_ID('silver') IS NULL EXEC('CREATE SCHEMA silver');
IF SCHEMA_ID('gold') IS NULL EXEC('CREATE SCHEMA gold');

DROP TABLE IF EXISTS gold.fact_payments;
DROP TABLE IF EXISTS gold.fact_sales;
DROP TABLE IF EXISTS gold.dim_channel;
DROP TABLE IF EXISTS gold.dim_date;
DROP TABLE IF EXISTS gold.dim_product;
DROP TABLE IF EXISTS gold.dim_customer;

DROP TABLE IF EXISTS silver.payments;
DROP TABLE IF EXISTS silver.order_items;
DROP TABLE IF EXISTS silver.orders;
DROP TABLE IF EXISTS silver.products;
DROP TABLE IF EXISTS silver.customers;

DROP TABLE IF EXISTS bronze.payments_raw;
DROP TABLE IF EXISTS bronze.order_items_raw;
DROP TABLE IF EXISTS bronze.orders_raw;
DROP TABLE IF EXISTS bronze.products_raw;
DROP TABLE IF EXISTS bronze.customers_raw;

CREATE TABLE bronze.customers_raw (
    customer_id       INT,
    first_name        NVARCHAR(50),
    last_name         NVARCHAR(50),
    email             NVARCHAR(255),
    phone             NVARCHAR(25),
    city              NVARCHAR(50),
    state             NVARCHAR(50),
    country           NVARCHAR(50),
    customer_segment  NVARCHAR(30),
    is_active         BIT,
    source_system     NVARCHAR(20),
    load_dts          DATETIME2(0)
);

CREATE TABLE bronze.products_raw (
    product_id      INT,
    product_name    NVARCHAR(100),
    category        NVARCHAR(50),
    brand           NVARCHAR(50),
    color           NVARCHAR(30),
    list_price      DECIMAL(10,2),
    standard_cost   DECIMAL(10,2),
    is_discontinued BIT,
    source_system   NVARCHAR(20),
    load_dts        DATETIME2(0)
);

CREATE TABLE bronze.orders_raw (
    order_id         INT,
    customer_id      INT,
    order_date       DATE,
    order_status     NVARCHAR(30),
    channel          NVARCHAR(30),
    currency_code    CHAR(3),
    shipping_city    NVARCHAR(50),
    shipping_state   NVARCHAR(50),
    shipping_country NVARCHAR(50),
    source_system    NVARCHAR(20),
    load_dts         DATETIME2(0)
);

CREATE TABLE bronze.order_items_raw (
    order_item_id    INT,
    order_id         INT,
    product_id       INT,
    quantity         INT,
    unit_price       DECIMAL(10,2),
    discount_amount  DECIMAL(10,2),
    source_system    NVARCHAR(20),
    load_dts         DATETIME2(0)
);

CREATE TABLE bronze.payments_raw (
    payment_id     INT,
    order_id       INT,
    payment_date   DATE,
    payment_method NVARCHAR(30),
    payment_status NVARCHAR(30),
    amount         DECIMAL(10,2),
    source_system  NVARCHAR(20),
    load_dts       DATETIME2(0)
);

INSERT INTO bronze.customers_raw (
    customer_id, first_name, last_name, email, phone,
    city, state, country, customer_segment, is_active, source_system, load_dts
)
VALUES
    (1001, N'Ava',   N'Patel',    N'ava.patel@example.com',      N'555-0101', N'New York', N'NY', N'USA', N'Consumer',   1, N'CRM', '2026-05-01T08:15:00'),
    (1002, N'Noah',  N'Kim',      N'noah.kim@example.com',       N'555-0102', N'Seattle',  N'WA', N'USA', N'Consumer',   1, N'CRM', '2026-05-01T08:15:00'),
    (1003, N'Mia',   N'Chen',     N'mia.chen@example.com',        N'555-0103', N'Austin',   N'TX', N'USA', N'SMB',        1, N'CRM', '2026-05-01T08:15:00'),
    (1004, N'Liam',  N'Johnson',  N'liam.johnson@example.com',    N'555-0104', N'Chicago',  N'IL', N'USA', N'Enterprise', 1, N'CRM', '2026-05-01T08:15:00'),
    (1005, N'Sofia', N'Garcia',   N'sofia.garcia@example.com',    N'555-0105', N'Miami',    N'FL', N'USA', N'Consumer',   1, N'CRM', '2026-05-01T08:15:00'),
    (1002, N'Noah',  N'Kim',      N'noah.kim@newmail.com',        N'555-0199', N'Seattle',  N'WA', N'USA', N'Consumer',   1, N'CRM', '2026-05-08T09:10:00');

INSERT INTO bronze.products_raw (
    product_id, product_name, category, brand, color,
    list_price, standard_cost, is_discontinued, source_system, load_dts
)
VALUES
    (2001, N'Laptop Pro 14',     N'Computing', N'Aster',  N'Silver', 1299.00,  930.00, 0, N'ERP', '2026-05-01T08:20:00'),
    (2002, N'Wireless Mouse',    N'Accessories', N'Byte', N'Black',    25.00,   10.00, 0, N'ERP', '2026-05-01T08:20:00'),
    (2003, N'Mechanical Keyboard',N'Accessories', N'Byte', N'Gray',     79.00,   41.00, 0, N'ERP', '2026-05-01T08:20:00'),
    (2004, N'Noise Cancel Headset',N'Audio',      N'Nova',  N'White',    59.00,   29.00, 0, N'ERP', '2026-05-01T08:20:00'),
    (2005, N'4K Monitor 27',     N'Displays',   N'Nova',  N'Black',   399.00,  260.00, 0, N'ERP', '2026-05-01T08:20:00'),
    (2006, N'Docking Station',   N'Peripherals',N'Aster', N'Space Gray', 89.00,  48.00, 0, N'ERP', '2026-05-01T08:20:00');

INSERT INTO bronze.orders_raw (
    order_id, customer_id, order_date, order_status, channel,
    currency_code, shipping_city, shipping_state, shipping_country,
    source_system, load_dts
)
VALUES
    (3001, 1001, '2026-05-03', N'shipped',    N'web',         'USD', N'New York', N'NY', N'USA', N'OMS', '2026-05-03T10:12:00'),
    (3002, 1002, '2026-05-04', N'pending',     N'marketplace', 'USD', N'Seattle',  N'WA', N'USA', N'OMS', '2026-05-04T11:00:00'),
    (3003, 1003, '2026-05-10', N'completed',   N'mobile',      'USD', N'Austin',   N'TX', N'USA', N'OMS', '2026-05-10T14:05:00'),
    (3004, 1004, '2026-05-12', N'shipped',     N'web',         'USD', N'Chicago',  N'IL', N'USA', N'OMS', '2026-05-12T16:40:00'),
    (3005, 1005, '2026-05-20', N'cancelled',   N'web',         'USD', N'Miami',    N'FL', N'USA', N'OMS', '2026-05-20T09:25:00'),
    (3006, 1002, '2026-06-01', N'completed',   N'retail',      'USD', N'Seattle',  N'WA', N'USA', N'OMS', '2026-06-01T13:15:00'),
    (3002, 1002, '2026-05-04', N'completed',   N'marketplace', 'USD', N'Seattle',  N'WA', N'USA', N'OMS', '2026-05-04T18:30:00');

INSERT INTO bronze.order_items_raw (
    order_item_id, order_id, product_id, quantity, unit_price, discount_amount,
    source_system, load_dts
)
VALUES
    (4001, 3001, 2001, 1, 1299.00, 100.00, N'OMS', '2026-05-03T10:12:30'),
    (4002, 3001, 2002, 2,   25.00,   0.00, N'OMS', '2026-05-03T10:12:30'),
    (4003, 3002, 2003, 1,   79.00,   0.00, N'OMS', '2026-05-04T11:00:15'),
    (4004, 3003, 2004, 1,   59.00,   5.00, N'OMS', '2026-05-10T14:05:15'),
    (4005, 3004, 2005, 2,  399.00,  20.00, N'OMS', '2026-05-12T16:40:15'),
    (4006, 3004, 2006, 1,   89.00,   0.00, N'OMS', '2026-05-12T16:40:15'),
    (4007, 3006, 2001, 1, 1299.00, 150.00, N'OMS', '2026-06-01T13:15:30'),
    (4008, 3006, 2005, 1,  399.00,   0.00, N'OMS', '2026-06-01T13:15:30');

INSERT INTO bronze.payments_raw (
    payment_id, order_id, payment_date, payment_method, payment_status, amount,
    source_system, load_dts
)
VALUES
    (5001, 3001, '2026-05-03', N'credit_card', N'completed', 1323.00, N'PAY', '2026-05-03T10:14:00'),
    (5002, 3002, '2026-05-04', N'paypal',      N'completed',   79.00, N'PAY', '2026-05-04T18:31:00'),
    (5003, 3003, '2026-05-10', N'debit_card',  N'completed',   54.00, N'PAY', '2026-05-10T14:08:00'),
    (5004, 3004, '2026-05-12', N'credit_card', N'completed',  1267.00, N'PAY', '2026-05-12T16:43:00'),
    (5005, 3006, '2026-06-01', N'bank_transfer',N'completed', 1548.00, N'PAY', '2026-06-01T13:17:00');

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

CREATE OR ALTER PROCEDURE dbo.usp_load_bronze_to_silver
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM silver.payments;
    DELETE FROM silver.order_items;
    DELETE FROM silver.orders;
    DELETE FROM silver.products;
    DELETE FROM silver.customers;

    ;WITH ranked_customers AS (
        SELECT *,
               ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY load_dts DESC) AS rn
        FROM bronze.customers_raw
    )
    INSERT INTO silver.customers (
        customer_id, first_name, last_name, email, phone, city, state, country,
        customer_segment, is_active, source_system, load_dts
    )
    SELECT
        customer_id,
        LTRIM(RTRIM(first_name)),
        LTRIM(RTRIM(last_name)),
        LOWER(LTRIM(RTRIM(email))),
        phone,
        UPPER(LTRIM(RTRIM(city))),
        UPPER(LTRIM(RTRIM(state))),
        UPPER(LTRIM(RTRIM(country))),
        UPPER(LTRIM(RTRIM(customer_segment))),
        is_active,
        source_system,
        load_dts
    FROM ranked_customers
    WHERE rn = 1;

    ;WITH ranked_products AS (
        SELECT *,
               ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY load_dts DESC) AS rn
        FROM bronze.products_raw
    )
    INSERT INTO silver.products (
        product_id, product_name, category, brand, color,
        list_price, standard_cost, is_discontinued, source_system, load_dts
    )
    SELECT
        product_id,
        LTRIM(RTRIM(product_name)),
        UPPER(LTRIM(RTRIM(category))),
        UPPER(LTRIM(RTRIM(brand))),
        UPPER(LTRIM(RTRIM(color))),
        list_price,
        standard_cost,
        is_discontinued,
        source_system,
        load_dts
    FROM ranked_products
    WHERE rn = 1;

    ;WITH ranked_orders AS (
        SELECT *,
               ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY load_dts DESC) AS rn
        FROM bronze.orders_raw
    )
    INSERT INTO silver.orders (
        order_id, customer_id, order_date, order_status, channel, currency_code,
        shipping_city, shipping_state, shipping_country, source_system, load_dts
    )
    SELECT
        order_id,
        customer_id,
        order_date,
        UPPER(LTRIM(RTRIM(order_status))),
        UPPER(LTRIM(RTRIM(channel))),
        UPPER(currency_code),
        UPPER(LTRIM(RTRIM(shipping_city))),
        UPPER(LTRIM(RTRIM(shipping_state))),
        UPPER(LTRIM(RTRIM(shipping_country))),
        source_system,
        load_dts
    FROM ranked_orders
    WHERE rn = 1;

    INSERT INTO silver.order_items (
        order_item_id, order_id, product_id, quantity, unit_price, discount_amount,
        source_system, load_dts
    )
    SELECT
        order_item_id,
        order_id,
        product_id,
        quantity,
        unit_price,
        discount_amount,
        source_system,
        load_dts
    FROM bronze.order_items_raw;

    INSERT INTO silver.payments (
        payment_id, order_id, payment_date, payment_method, payment_status,
        amount, source_system, load_dts
    )
    SELECT
        payment_id,
        order_id,
        payment_date,
        UPPER(LTRIM(RTRIM(payment_method))),
        UPPER(LTRIM(RTRIM(payment_status))),
        amount,
        source_system,
        load_dts
    FROM bronze.payments_raw;
END;
GO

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

CREATE OR ALTER PROCEDURE dbo.usp_load_silver_to_gold
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM gold.fact_payments;
    DELETE FROM gold.fact_sales;
    DELETE FROM gold.dim_channel;
    DELETE FROM gold.dim_date;
    DELETE FROM gold.dim_product;
    DELETE FROM gold.dim_customer;

    INSERT INTO gold.dim_customer (
        customer_id, first_name, last_name, email, city, state, country, customer_segment, is_active
    )
    SELECT
        customer_id, first_name, last_name, email, city, state, country, customer_segment, is_active
    FROM silver.customers;

    INSERT INTO gold.dim_product (
        product_id, product_name, category, brand, color, list_price, standard_cost, is_discontinued
    )
    SELECT
        product_id, product_name, category, brand, color, list_price, standard_cost, is_discontinued
    FROM silver.products;

    INSERT INTO gold.dim_channel (channel_name)
    SELECT DISTINCT channel
    FROM silver.orders;

    ;WITH date_span AS (
        SELECT MIN(order_date) AS calendar_date, MAX(order_date) AS max_date
        FROM silver.orders
        UNION ALL
        SELECT DATEADD(DAY, 1, calendar_date), max_date
        FROM date_span
        WHERE calendar_date < max_date
    )
    INSERT INTO gold.dim_date (
        date_key, full_date, calendar_year, calendar_month, month_name,
        calendar_day, quarter_number, is_weekend
    )
    SELECT
        CONVERT(INT, CONVERT(CHAR(8), calendar_date, 112)) AS date_key,
        calendar_date,
        YEAR(calendar_date),
        MONTH(calendar_date),
        DATENAME(MONTH, calendar_date),
        DAY(calendar_date),
        DATEPART(QUARTER, calendar_date),
        CASE WHEN DATENAME(WEEKDAY, calendar_date) IN (N'Saturday', N'Sunday') THEN 1 ELSE 0 END
    FROM date_span
    OPTION (MAXRECURSION 32767);

    INSERT INTO gold.fact_sales (
        order_id, order_item_id, customer_key, product_key, date_key, channel_key,
        order_status, quantity, unit_price, discount_amount, gross_amount, net_amount, load_dts
    )
    SELECT
        oi.order_id,
        oi.order_item_id,
        c.customer_key,
        p.product_key,
        CONVERT(INT, CONVERT(CHAR(8), o.order_date, 112)) AS date_key,
        ch.channel_key,
        o.order_status,
        oi.quantity,
        oi.unit_price,
        oi.discount_amount,
        CAST(oi.quantity * oi.unit_price AS DECIMAL(12,2)) AS gross_amount,
        CAST(oi.quantity * oi.unit_price - oi.discount_amount AS DECIMAL(12,2)) AS net_amount,
        oi.load_dts
    FROM silver.order_items AS oi
    INNER JOIN silver.orders AS o
        ON o.order_id = oi.order_id
    INNER JOIN gold.dim_customer AS c
        ON c.customer_id = o.customer_id
    INNER JOIN gold.dim_product AS p
        ON p.product_id = oi.product_id
    INNER JOIN gold.dim_channel AS ch
        ON ch.channel_name = o.channel;

    INSERT INTO gold.fact_payments (
        payment_id, order_id, customer_key, date_key, payment_method,
        payment_status, amount, load_dts
    )
    SELECT
        pay.payment_id,
        pay.order_id,
        c.customer_key,
        CONVERT(INT, CONVERT(CHAR(8), pay.payment_date, 112)) AS date_key,
        pay.payment_method,
        pay.payment_status,
        pay.amount,
        pay.load_dts
    FROM silver.payments AS pay
    INNER JOIN silver.orders AS o
        ON o.order_id = pay.order_id
    INNER JOIN gold.dim_customer AS c
        ON c.customer_id = o.customer_id;
END;
GO

EXEC dbo.usp_load_bronze_to_silver;
EXEC dbo.usp_load_silver_to_gold;

SELECT 'Bronze rows' AS layer_name, 'customers_raw' AS object_name, COUNT(*) AS row_count FROM bronze.customers_raw
UNION ALL SELECT 'Bronze rows', 'products_raw', COUNT(*) FROM bronze.products_raw
UNION ALL SELECT 'Bronze rows', 'orders_raw', COUNT(*) FROM bronze.orders_raw
UNION ALL SELECT 'Bronze rows', 'order_items_raw', COUNT(*) FROM bronze.order_items_raw
UNION ALL SELECT 'Bronze rows', 'payments_raw', COUNT(*) FROM bronze.payments_raw
UNION ALL SELECT 'Silver rows', 'customers', COUNT(*) FROM silver.customers
UNION ALL SELECT 'Silver rows', 'products', COUNT(*) FROM silver.products
UNION ALL SELECT 'Silver rows', 'orders', COUNT(*) FROM silver.orders
UNION ALL SELECT 'Silver rows', 'order_items', COUNT(*) FROM silver.order_items
UNION ALL SELECT 'Silver rows', 'payments', COUNT(*) FROM silver.payments
UNION ALL SELECT 'Gold rows', 'dim_customer', COUNT(*) FROM gold.dim_customer
UNION ALL SELECT 'Gold rows', 'dim_product', COUNT(*) FROM gold.dim_product
UNION ALL SELECT 'Gold rows', 'dim_date', COUNT(*) FROM gold.dim_date
UNION ALL SELECT 'Gold rows', 'dim_channel', COUNT(*) FROM gold.dim_channel
UNION ALL SELECT 'Gold rows', 'fact_sales', COUNT(*) FROM gold.fact_sales
UNION ALL SELECT 'Gold rows', 'fact_payments', COUNT(*) FROM gold.fact_payments;