-- ============================================================
-- GOLD LAYER - Full Script
-- Project: Business Intelligence & Data Analytics
-- Database: DataWarehouse
-- Schema: gold
-- ============================================================

USE DataWarehouse;
GO

-- ============================================================
-- STEP 1: Create the Gold Schema
-- ============================================================
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'gold')
    EXEC('CREATE SCHEMA gold');
GO

-- ============================================================
-- STEP 2: Create Gold Tables (Star Schema / Galaxy Schema)
-- ============================================================

-- Drop fact tables first (they reference dimensions)
IF OBJECT_ID('gold.fact_pos_sales',    'U') IS NOT NULL DROP TABLE gold.fact_pos_sales;
IF OBJECT_ID('gold.fact_online_sales', 'U') IS NOT NULL DROP TABLE gold.fact_online_sales;

-- Drop dimension tables
IF OBJECT_ID('gold.dim_customer',  'U') IS NOT NULL DROP TABLE gold.dim_customer;
IF OBJECT_ID('gold.dim_product',   'U') IS NOT NULL DROP TABLE gold.dim_product;
IF OBJECT_ID('gold.dim_store',     'U') IS NOT NULL DROP TABLE gold.dim_store;
IF OBJECT_ID('gold.dim_date',      'U') IS NOT NULL DROP TABLE gold.dim_date;
IF OBJECT_ID('gold.dim_promotion', 'U') IS NOT NULL DROP TABLE gold.dim_promotion;
GO

-- ----------------------------------------------------------
-- DIM_CUSTOMER (Conformed — shared by both star schemas)
-- ----------------------------------------------------------
CREATE TABLE gold.dim_customer (
    customer_sk     INT IDENTITY(1,1) PRIMARY KEY,  -- Surrogate Key
    customer_id     INT,                             -- Natural Key
    full_name       NVARCHAR(200),
    gender          NVARCHAR(10),
    city            NVARCHAR(100),
    loyalty_level   NVARCHAR(20),
    email           NVARCHAR(200)
);

-- ----------------------------------------------------------
-- DIM_PRODUCT (Conformed — shared by both star schemas)
-- Flattened: products + brands + departments
-- ----------------------------------------------------------
CREATE TABLE gold.dim_product (
    product_sk      INT IDENTITY(1,1) PRIMARY KEY,  -- Surrogate Key
    product_id      INT,                             -- Natural Key
    sku             NVARCHAR(50),
    product_name    NVARCHAR(200),
    brand_name      NVARCHAR(100),
    department_name NVARCHAR(100),
    package_size    NVARCHAR(50)
);

-- ----------------------------------------------------------
-- DIM_STORE (Used by Star Schema 1 — POS Sales)
-- ----------------------------------------------------------
CREATE TABLE gold.dim_store (
    store_sk        INT IDENTITY(1,1) PRIMARY KEY,  -- Surrogate Key
    store_id        INT,                             -- Natural Key
    store_name      NVARCHAR(100),
    city            NVARCHAR(100),
    state           NVARCHAR(10),
    region          NVARCHAR(50),
    opening_date    DATE
);

-- ----------------------------------------------------------
-- DIM_DATE (Conformed — shared by both star schemas)
-- Generated from all transaction/order dates in the dataset
-- ----------------------------------------------------------
CREATE TABLE gold.dim_date (
    date_sk         INT PRIMARY KEY,                 -- Surrogate Key (YYYYMMDD format)
    full_date       DATE,
    year            INT,
    quarter         INT,
    month           INT,
    month_name      NVARCHAR(15),
    day             INT,
    weekday_name    NVARCHAR(15)
);

-- ----------------------------------------------------------
-- DIM_PROMOTION (Conformed — shared by both star schemas)
-- ----------------------------------------------------------
CREATE TABLE gold.dim_promotion (
    promotion_sk     INT IDENTITY(1,1) PRIMARY KEY, -- Surrogate Key
    promotion_id     INT,                            -- Natural Key (NULL = no promotion)
    promo_type       NVARCHAR(50),
    discount_percent FLOAT,
    start_date       DATE,
    end_date         DATE
);

-- ----------------------------------------------------------
-- FACT_POS_SALES
-- Grain: one row per line item in a POS transaction
-- Sources: silver.transaction_items + silver.pos_transactions
-- ----------------------------------------------------------
CREATE TABLE gold.fact_pos_sales (
    pos_fact_sk     INT IDENTITY(1,1) PRIMARY KEY,
    transaction_id  NVARCHAR(50),
    customer_sk     INT,
    product_sk      INT,
    store_sk        INT,
    date_sk         INT,
    promotion_sk    INT,
    quantity        INT,
    unit_price      FLOAT,
    line_total      FLOAT
);

-- ----------------------------------------------------------
-- FACT_ONLINE_SALES
-- Grain: one row per line item in an online order
-- Sources: silver.online_order_items + silver.online_orders
-- ----------------------------------------------------------
CREATE TABLE gold.fact_online_sales (
    online_fact_sk  INT IDENTITY(1,1) PRIMARY KEY,
    order_id        INT,
    customer_sk     INT,
    product_sk      INT,
    date_sk         INT,
    promotion_sk    INT,
    payment_method  NVARCHAR(50),
    quantity        INT,
    unit_price      FLOAT,
    line_total      FLOAT
);
GO

-- ============================================================
-- STEP 3: Create Gold Log Table
-- ============================================================
IF OBJECT_ID('gold.load_log', 'U') IS NOT NULL DROP TABLE gold.load_log;
GO

CREATE TABLE gold.load_log (
    log_id          INT IDENTITY(1,1) PRIMARY KEY,
    table_name      NVARCHAR(100),
    rows_loaded     INT,
    load_status     NVARCHAR(20),    -- 'SUCCESS' or 'FAILED'
    error_message   NVARCHAR(MAX),
    loaded_at       DATETIME DEFAULT GETDATE()
);
GO

-- ============================================================
-- STEP 4: Stored Procedure - gold.load_gold
-- ============================================================
IF OBJECT_ID('gold.load_gold', 'P') IS NOT NULL
    DROP PROCEDURE gold.load_gold;
GO

CREATE PROCEDURE gold.load_gold
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @row_count  INT;
    DECLARE @error_msg  NVARCHAR(MAX);
    DECLARE @table_name NVARCHAR(100);

    PRINT '============================================================';
    PRINT 'GOLD LAYER LOAD STARTED: ' + CONVERT(NVARCHAR, GETDATE(), 120);
    PRINT '============================================================';

    -- Pre-clear fact tables (children) before reloading dimensions
    DELETE FROM gold.fact_pos_sales;
    DELETE FROM gold.fact_online_sales;
    PRINT 'Pre-cleared fact tables for dimension reload.';

    -- ----------------------------------------------------------
    -- gold.dim_customer
    -- Source: silver.customers
    -- ----------------------------------------------------------
    SET @table_name = 'gold.dim_customer';
    BEGIN TRY
        DELETE FROM gold.dim_customer;
        
        -- Insert '-1' Placeholder
        SET IDENTITY_INSERT gold.dim_customer ON;
        INSERT INTO gold.dim_customer (customer_sk, customer_id, full_name, gender, city, loyalty_level, email)
        VALUES (-1, -1, 'Unknown', 'Unknown', 'Unknown', 'Unknown', 'Unknown');
        SET IDENTITY_INSERT gold.dim_customer OFF;

        INSERT INTO gold.dim_customer (
            customer_id, full_name, gender, city, loyalty_level, email
        )
        SELECT
            Customer_ID,
            Full_Name,
            Gender,
            City,
            Loyalty_Level,
            Email
        FROM silver.customers;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO gold.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count + 1, 'SUCCESS');
        PRINT 'Loaded: ' + @table_name + ' | Rows: ' + CAST(@row_count + 1 AS NVARCHAR);
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO gold.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'FAILED: ' + @table_name + ' | Error: ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- gold.dim_product
    -- Source: silver.products + silver.brands + silver.departments
    -- ----------------------------------------------------------
    SET @table_name = 'gold.dim_product';
    BEGIN TRY
        DELETE FROM gold.dim_product;
        
        -- Insert '-1' Placeholder
        SET IDENTITY_INSERT gold.dim_product ON;
        INSERT INTO gold.dim_product (product_sk, product_id, sku, product_name, brand_name, department_name, package_size)
        VALUES (-1, -1, 'Unknown', 'Unknown', 'Unknown', 'Unknown', 'Unknown');
        SET IDENTITY_INSERT gold.dim_product OFF;

        INSERT INTO gold.dim_product (
            product_id, sku, product_name, brand_name, department_name, package_size
        )
        SELECT
            p.Product_ID,
            p.SKU,
            p.Product_Name,
            ISNULL(b.Brand_Name,      'Unknown') AS brand_name,
            ISNULL(d.Department_Name, 'Unknown') AS department_name,
            p.Package_Size
        FROM silver.products    p
        LEFT JOIN silver.brands      b ON p.Brand_ID      = b.Brand_ID
        LEFT JOIN silver.departments d ON p.Department_ID = d.Department_ID;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO gold.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count + 1, 'SUCCESS');
        PRINT 'Loaded: ' + @table_name + ' | Rows: ' + CAST(@row_count + 1 AS NVARCHAR);
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO gold.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'FAILED: ' + @table_name + ' | Error: ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- gold.dim_store
    -- Source: silver.stores
    -- ----------------------------------------------------------
    SET @table_name = 'gold.dim_store';
    BEGIN TRY
        DELETE FROM gold.dim_store;
        
        -- Insert '-1' Placeholder
        SET IDENTITY_INSERT gold.dim_store ON;
        INSERT INTO gold.dim_store (store_sk, store_id, store_name, city, state, region, opening_date)
        VALUES (-1, -1, 'Unknown', 'Unknown', 'Unknown', 'Unknown', NULL);
        SET IDENTITY_INSERT gold.dim_store OFF;

        INSERT INTO gold.dim_store (
            store_id, store_name, city, state, region, opening_date
        )
        SELECT
            Store_ID,
            Store_Name,
            City,
            State,
            Region,
            Opening_Date
        FROM silver.stores;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO gold.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count + 1, 'SUCCESS');
        PRINT 'Loaded: ' + @table_name + ' | Rows: ' + CAST(@row_count + 1 AS NVARCHAR);
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO gold.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'FAILED: ' + @table_name + ' | Error: ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- gold.dim_date
    -- Source: all date columns from silver.pos_transactions
    --         and silver.online_orders
    -- ----------------------------------------------------------
    SET @table_name = 'gold.dim_date';
    BEGIN TRY
        DELETE FROM gold.dim_date;
        
        -- Insert '-1' Placeholder
        INSERT INTO gold.dim_date (date_sk, full_date, year, quarter, month, month_name, day, weekday_name)
        VALUES (-1, '1900-01-01', 1900, 1, 1, 'Unknown', 1, 'Unknown');

        INSERT INTO gold.dim_date (
            date_sk, full_date, year, quarter, month, month_name, day, weekday_name
        )
        SELECT DISTINCT
            CAST(FORMAT(d.dt, 'yyyyMMdd') AS INT)  AS date_sk,
            d.dt                                    AS full_date,
            YEAR(d.dt)                              AS year,
            DATEPART(QUARTER, d.dt)                 AS quarter,
            MONTH(d.dt)                             AS month,
            DATENAME(MONTH, d.dt)                   AS month_name,
            DAY(d.dt)                               AS day,
            DATENAME(WEEKDAY, d.dt)                 AS weekday_name
        FROM (
            SELECT CAST(Transaction_Time AS DATE) AS dt
            FROM silver.pos_transactions
            WHERE Transaction_Time IS NOT NULL
            UNION
            SELECT CAST(Order_Time AS DATE)
            FROM silver.online_orders
            WHERE Order_Time IS NOT NULL
        ) d;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO gold.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count + 1, 'SUCCESS');
        PRINT 'Loaded: ' + @table_name + ' | Rows: ' + CAST(@row_count + 1 AS NVARCHAR);
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO gold.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'FAILED: ' + @table_name + ' | Error: ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- gold.dim_promotion
    -- Source: silver.promotions
    -- ----------------------------------------------------------
    SET @table_name = 'gold.dim_promotion';
    BEGIN TRY
        DELETE FROM gold.dim_promotion;
        
        -- Insert '-1' Placeholder
        SET IDENTITY_INSERT gold.dim_promotion ON;
        INSERT INTO gold.dim_promotion (
            promotion_sk, promotion_id, promo_type, discount_percent, start_date, end_date
        )
        VALUES (-1, -1, 'No Promotion', 0, NULL, NULL);
        SET IDENTITY_INSERT gold.dim_promotion OFF;

        INSERT INTO gold.dim_promotion (
            promotion_id, promo_type, discount_percent, start_date, end_date
        )
        SELECT
            Promotion_ID,
            Promo_Type,
            Discount_Percent,
            Start_Date,
            End_Date
        FROM silver.promotions;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO gold.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count + 1, 'SUCCESS');
        PRINT 'Loaded: ' + @table_name + ' | Rows: ' + CAST(@row_count + 1 AS NVARCHAR);
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO gold.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'FAILED: ' + @table_name + ' | Error: ' + @error_msg;
    END CATCH;

    PRINT '------------------------------------------------------------';
    PRINT 'All dimensions loaded. Loading fact tables...';
    PRINT '------------------------------------------------------------';

    -- ----------------------------------------------------------
    -- gold.fact_pos_sales
    -- ----------------------------------------------------------
    SET @table_name = 'gold.fact_pos_sales';
    BEGIN TRY
        DELETE FROM gold.fact_pos_sales;
        
        INSERT INTO gold.fact_pos_sales (
            transaction_id, customer_sk, product_sk, store_sk,
            date_sk, promotion_sk, quantity, unit_price, line_total
        )
        SELECT
            ti.Transaction_ID,
            ISNULL(dc.customer_sk,  -1)  AS customer_sk,
            ISNULL(dp.product_sk,   -1)  AS product_sk,
            ISNULL(ds.store_sk,     -1)  AS store_sk,
            ISNULL(dd.date_sk,      -1)  AS date_sk,
            ISNULL(pr.promotion_sk, -1)  AS promotion_sk,
            ti.Quantity,
            ti.Unit_Price,
            ti.Line_Total
        FROM silver.transaction_items  ti
        JOIN silver.pos_transactions   t   ON ti.Transaction_ID = t.Transaction_ID
        LEFT JOIN gold.dim_customer    dc  ON t.Customer_ID     = dc.customer_id
        LEFT JOIN gold.dim_product     dp  ON ti.Product_ID     = dp.product_id
        LEFT JOIN gold.dim_store       ds  ON t.Store_ID        = ds.store_id
        LEFT JOIN gold.dim_date        dd  ON CAST(FORMAT(CAST(t.Transaction_Time AS DATE), 'yyyyMMdd') AS INT) = dd.date_sk
        LEFT JOIN gold.dim_promotion   pr  ON ti.Promotion_ID   = pr.promotion_id;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO gold.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded: ' + @table_name + ' | Rows: ' + CAST(@row_count AS NVARCHAR);
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO gold.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'FAILED: ' + @table_name + ' | Error: ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- gold.fact_online_sales
    -- ----------------------------------------------------------
    SET @table_name = 'gold.fact_online_sales';
    BEGIN TRY
        DELETE FROM gold.fact_online_sales;
        
        INSERT INTO gold.fact_online_sales (
            order_id, customer_sk, product_sk, date_sk,
            promotion_sk, payment_method, quantity, unit_price, line_total
        )
        SELECT
            oi.Order_ID,
            ISNULL(dc.customer_sk,  -1)  AS customer_sk,
            ISNULL(dp.product_sk,   -1)  AS product_sk,
            ISNULL(dd.date_sk,      -1)  AS date_sk,
            ISNULL(pr.promotion_sk, -1)  AS promotion_sk,
            ISNULL((SELECT TOP 1 Payment_Method FROM silver.payments py WHERE py.Order_ID = o.Order_ID), 'Unknown') AS payment_method,
            oi.Quantity,
            oi.Unit_Price,
            oi.Line_Total
        FROM silver.online_order_items  oi
        JOIN silver.online_orders        o   ON oi.Order_ID      = o.Order_ID
        LEFT JOIN gold.dim_customer      dc  ON o.Customer_ID    = dc.customer_id
        LEFT JOIN gold.dim_product       dp  ON oi.Product_ID    = dp.product_id
        LEFT JOIN gold.dim_date          dd  ON CAST(FORMAT(CAST(o.Order_Time AS DATE), 'yyyyMMdd') AS INT) = dd.date_sk
        LEFT JOIN gold.dim_promotion     pr  ON oi.Promotion_ID  = pr.promotion_id;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO gold.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded: ' + @table_name + ' | Rows: ' + CAST(@row_count AS NVARCHAR);
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO gold.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'FAILED: ' + @table_name + ' | Error: ' + @error_msg;
    END CATCH;

    PRINT '============================================================';
    PRINT 'GOLD LAYER LOAD COMPLETED: ' + CONVERT(NVARCHAR, GETDATE(), 120);
    PRINT '============================================================';
END;
GO

-- ============================================================
-- STEP 5: Execute the procedure
-- ============================================================
EXEC gold.load_gold;
GO

-- ============================================================
-- STEP 5b: Add Foreign Key Constraints (Galaxy Schema)
-- ============================================================

-- fact_pos_sales → dimensions
ALTER TABLE gold.fact_pos_sales ADD CONSTRAINT FK_fact_pos_customer
    FOREIGN KEY (customer_sk)  REFERENCES gold.dim_customer  (customer_sk);
ALTER TABLE gold.fact_pos_sales ADD CONSTRAINT FK_fact_pos_product
    FOREIGN KEY (product_sk)   REFERENCES gold.dim_product   (product_sk);
ALTER TABLE gold.fact_pos_sales ADD CONSTRAINT FK_fact_pos_store
    FOREIGN KEY (store_sk)     REFERENCES gold.dim_store     (store_sk);
ALTER TABLE gold.fact_pos_sales ADD CONSTRAINT FK_fact_pos_date
    FOREIGN KEY (date_sk)      REFERENCES gold.dim_date      (date_sk);
ALTER TABLE gold.fact_pos_sales ADD CONSTRAINT FK_fact_pos_promotion
    FOREIGN KEY (promotion_sk) REFERENCES gold.dim_promotion (promotion_sk);

-- fact_online_sales → dimensions
ALTER TABLE gold.fact_online_sales ADD CONSTRAINT FK_fact_online_customer
    FOREIGN KEY (customer_sk)  REFERENCES gold.dim_customer  (customer_sk);
ALTER TABLE gold.fact_online_sales ADD CONSTRAINT FK_fact_online_product
    FOREIGN KEY (product_sk)   REFERENCES gold.dim_product   (product_sk);
ALTER TABLE gold.fact_online_sales ADD CONSTRAINT FK_fact_online_date
    FOREIGN KEY (date_sk)      REFERENCES gold.dim_date      (date_sk);
ALTER TABLE gold.fact_online_sales ADD CONSTRAINT FK_fact_online_promotion
    FOREIGN KEY (promotion_sk) REFERENCES gold.dim_promotion (promotion_sk);
GO

-- ============================================================
-- STEP 6: Validation Queries
-- ============================================================
SELECT 'gold.dim_customer'    AS table_name, COUNT(*) AS loaded_rows, 4001  AS expected FROM gold.dim_customer
UNION ALL
SELECT 'gold.dim_product',                   COUNT(*), 601   FROM gold.dim_product
UNION ALL
SELECT 'gold.dim_store',                     COUNT(*), 65    FROM gold.dim_store
UNION ALL
SELECT 'gold.dim_date',                      COUNT(*), 0     FROM gold.dim_date    -- varies
UNION ALL
SELECT 'gold.dim_promotion',                 COUNT(*), 121   FROM gold.dim_promotion  -- 120 + 1 placeholder
UNION ALL
SELECT 'gold.fact_pos_sales',                COUNT(*), 14962 FROM gold.fact_pos_sales
UNION ALL
SELECT 'gold.fact_online_sales',             COUNT(*), 7151  FROM gold.fact_online_sales
ORDER BY table_name;

-- Orphan check: fact rows with no matching dimension (should all be 0)
SELECT 'fact_pos_sales - NULL customer_sk'  AS check_name, COUNT(*) AS orphan_count FROM gold.fact_pos_sales    WHERE customer_sk = -1
UNION ALL
SELECT 'fact_pos_sales - NULL product_sk',                  COUNT(*) FROM gold.fact_pos_sales    WHERE product_sk  = -1
UNION ALL
SELECT 'fact_pos_sales - NULL store_sk',                    COUNT(*) FROM gold.fact_pos_sales    WHERE store_sk    = -1
UNION ALL
SELECT 'fact_pos_sales - NULL date_sk',                     COUNT(*) FROM gold.fact_pos_sales    WHERE date_sk     = -1
UNION ALL
SELECT 'fact_online_sales - NULL customer_sk',              COUNT(*) FROM gold.fact_online_sales  WHERE customer_sk = -1
UNION ALL
SELECT 'fact_online_sales - NULL product_sk',               COUNT(*) FROM gold.fact_online_sales  WHERE product_sk  = -1
UNION ALL
SELECT 'fact_online_sales - NULL date_sk',                  COUNT(*) FROM gold.fact_online_sales  WHERE date_sk     = -1;

-- View the load log
SELECT * FROM gold.load_log ORDER BY loaded_at;
