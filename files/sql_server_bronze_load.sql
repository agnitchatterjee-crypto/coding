/*
Bronze load script.

Creates the bronze schema and raw landing tables, then loads sample retail data.
Run this first.
*/

SET NOCOUNT ON;

IF SCHEMA_ID('bronze') IS NULL EXEC('CREATE SCHEMA bronze');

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
    (2001, N'Laptop Pro 14',      N'Computing',   N'Aster', N'Silver',    1299.00, 930.00, 0, N'ERP', '2026-05-01T08:20:00'),
    (2002, N'Wireless Mouse',     N'Accessories', N'Byte',  N'Black',       25.00,  10.00, 0, N'ERP', '2026-05-01T08:20:00'),
    (2003, N'Mechanical Keyboard',N'Accessories', N'Byte',  N'Gray',        79.00,  41.00, 0, N'ERP', '2026-05-01T08:20:00'),
    (2004, N'Noise Cancel Headset',N'Audio',       N'Nova',  N'White',       59.00,  29.00, 0, N'ERP', '2026-05-01T08:20:00'),
    (2005, N'4K Monitor 27',      N'Displays',     N'Nova',  N'Black',      399.00, 260.00, 0, N'ERP', '2026-05-01T08:20:00'),
    (2006, N'Docking Station',    N'Peripherals',  N'Aster', N'Space Gray',  89.00,  48.00, 0, N'ERP', '2026-05-01T08:20:00');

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
    (5003, 3003, '2026-05-10', N'debit_card',   N'completed',   54.00, N'PAY', '2026-05-10T14:08:00'),
    (5004, 3004, '2026-05-12', N'credit_card',  N'completed', 1267.00, N'PAY', '2026-05-12T16:43:00'),
    (5005, 3006, '2026-06-01', N'bank_transfer',N'completed', 1548.00, N'PAY', '2026-06-01T13:17:00');

SELECT 'Bronze rows' AS layer_name, 'customers_raw' AS object_name, COUNT(*) AS row_count FROM bronze.customers_raw
UNION ALL SELECT 'Bronze rows', 'products_raw', COUNT(*) FROM bronze.products_raw
UNION ALL SELECT 'Bronze rows', 'orders_raw', COUNT(*) FROM bronze.orders_raw
UNION ALL SELECT 'Bronze rows', 'order_items_raw', COUNT(*) FROM bronze.order_items_raw
UNION ALL SELECT 'Bronze rows', 'payments_raw', COUNT(*) FROM bronze.payments_raw;