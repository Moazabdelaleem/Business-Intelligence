-- ============================================================
-- BRONZE LAYER - Full Script
-- Project: Business Intelligence & Data Analytics
-- Database: DataWarehouse
-- Schema: bronze
-- ============================================================

-- ============================================================
-- STEP 1: Create the Database (run once)
-- ============================================================
USE master;
GO

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'DataWarehouse')
    CREATE DATABASE DataWarehouse;
GO

USE DataWarehouse;
GO

-- ============================================================
-- STEP 2: Create the Bronze Schema
-- ============================================================
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'bronze')
    EXEC('CREATE SCHEMA bronze');
GO

-- ============================================================
-- STEP 3: Create Bronze Tables (mirrors CSV/Excel structure exactly)
-- ============================================================

-- Drop tables if they exist (for re-runs)
IF OBJECT_ID('bronze.brands',               'U') IS NOT NULL DROP TABLE bronze.brands;
IF OBJECT_ID('bronze.customers',            'U') IS NOT NULL DROP TABLE bronze.customers;
IF OBJECT_ID('bronze.deliveries',           'U') IS NOT NULL DROP TABLE bronze.deliveries;
IF OBJECT_ID('bronze.delivery_providers',   'U') IS NOT NULL DROP TABLE bronze.delivery_providers;
IF OBJECT_ID('bronze.departments',          'U') IS NOT NULL DROP TABLE bronze.departments;
IF OBJECT_ID('bronze.employees',            'U') IS NOT NULL DROP TABLE bronze.employees;
IF OBJECT_ID('bronze.inventory',            'U') IS NOT NULL DROP TABLE bronze.inventory;
IF OBJECT_ID('bronze.online_order_items',   'U') IS NOT NULL DROP TABLE bronze.online_order_items;
IF OBJECT_ID('bronze.online_orders',        'U') IS NOT NULL DROP TABLE bronze.online_orders;
IF OBJECT_ID('bronze.payments',             'U') IS NOT NULL DROP TABLE bronze.payments;
IF OBJECT_ID('bronze.pos_transactions',     'U') IS NOT NULL DROP TABLE bronze.pos_transactions;
IF OBJECT_ID('bronze.product_suppliers',    'U') IS NOT NULL DROP TABLE bronze.product_suppliers;
IF OBJECT_ID('bronze.products',             'U') IS NOT NULL DROP TABLE bronze.products;
IF OBJECT_ID('bronze.promotions',           'U') IS NOT NULL DROP TABLE bronze.promotions;
IF OBJECT_ID('bronze.registers',            'U') IS NOT NULL DROP TABLE bronze.registers;
IF OBJECT_ID('bronze.stores',               'U') IS NOT NULL DROP TABLE bronze.stores;
IF OBJECT_ID('bronze.suppliers',            'U') IS NOT NULL DROP TABLE bronze.suppliers;
IF OBJECT_ID('bronze.transaction_items',    'U') IS NOT NULL DROP TABLE bronze.transaction_items;
IF OBJECT_ID('bronze.warehouses',           'U') IS NOT NULL DROP TABLE bronze.warehouses;
GO

-- BRANDS (30 rows)
CREATE TABLE bronze.brands (
    Brand_ID    INT,
    Brand_Name  NVARCHAR(100)
);

-- CUSTOMERS (4000 rows)
CREATE TABLE bronze.customers (
    Customer_ID     INT,
    First_Name      NVARCHAR(100),
    Last_Name       NVARCHAR(100),
    Gender          NVARCHAR(10),
    City            NVARCHAR(100),
    Loyalty_Level   NVARCHAR(20),
    Email           NVARCHAR(200)
);

-- DELIVERIES (1927 rows)
CREATE TABLE bronze.deliveries (
    Delivery_ID      INT,
    Order_ID         INT,
    Provider_ID      INT,
    Ship_Date        NVARCHAR(50),   -- loaded as text to preserve raw value
    Delivery_Date    NVARCHAR(50),
    Delivery_Status  NVARCHAR(50)
);

-- DELIVERY_PROVIDERS (8 rows)
CREATE TABLE bronze.delivery_providers (
    Provider_ID    INT,
    Provider_Name  NVARCHAR(100),
    Phone          NVARCHAR(30)
);

-- DEPARTMENTS (12 rows)
CREATE TABLE bronze.departments (
    Department_ID    INT,
    Department_Name  NVARCHAR(100)
);

-- EMPLOYEES (800 rows)
CREATE TABLE bronze.employees (
    Employee_ID  INT,
    Name         NVARCHAR(150),
    Gender       NVARCHAR(10),
    Position     NVARCHAR(100),
    Store_ID     INT,
    Hire_Date    NVARCHAR(50)    -- loaded as text to preserve raw value
);

-- INVENTORY (3600 rows)
CREATE TABLE bronze.inventory (
    Inventory_ID  INT,
    Store_ID      INT,
    Product_ID    INT,
    Stock_Level   FLOAT,
    Last_Updated  NVARCHAR(50)
);

-- ONLINE_ORDER_ITEMS (7151 rows)
CREATE TABLE bronze.online_order_items (
    Order_Item_ID  INT,
    Order_ID       INT,
    Product_ID     INT,
    Promotion_ID   FLOAT,
    Quantity       FLOAT,
    Unit_Price     FLOAT
);

-- ONLINE_ORDERS (3000 rows)
CREATE TABLE bronze.online_orders (
    Order_ID      INT,
    Customer_ID   INT,
    Warehouse_ID  INT,
    Order_Time    NVARCHAR(50),
    Order_Status  NVARCHAR(50),
    Order_Total   FLOAT
);

-- PAYMENTS (3000 rows)
CREATE TABLE bronze.payments (
    Payment_ID      INT,
    Order_ID        INT,
    Payment_Method  NVARCHAR(50),
    Payment_Amount  FLOAT,
    Payment_Time    NVARCHAR(50)
);

-- POS_TRANSACTIONS (6000 rows)
CREATE TABLE bronze.pos_transactions (
    Transaction_ID    NVARCHAR(50),
    Store_ID          INT,
    Register_ID       INT,
    Employee_ID       INT,
    Customer_ID       INT,
    Transaction_Time  NVARCHAR(50)
);

-- PRODUCT_SUPPLIERS (1214 rows)
CREATE TABLE bronze.product_suppliers (
    Product_ID    INT,
    Supplier_ID   INT,
    Supply_Price  FLOAT
);

-- PRODUCTS (600 rows)
CREATE TABLE bronze.products (
    Product_ID     INT,
    SKU            NVARCHAR(50),
    Product_Name   NVARCHAR(200),
    Brand_ID       INT,
    Department_ID  INT,
    Package_Size   NVARCHAR(50)
);

-- PROMOTIONS (120 rows)
CREATE TABLE bronze.promotions (
    Promotion_ID      INT,
    Promo_Type        NVARCHAR(50),
    Discount_Percent  FLOAT,
    Start_Date        NVARCHAR(50),
    End_Date          NVARCHAR(50)
);

-- REGISTERS (218 rows)
CREATE TABLE bronze.registers (
    Register_ID      INT,
    Store_ID         INT,
    Register_Number  INT
);

-- STORES (64 rows)
CREATE TABLE bronze.stores (
    Store_ID      INT,
    Store_Name    NVARCHAR(100),
    City          NVARCHAR(100),
    State         NVARCHAR(10),
    Region        NVARCHAR(50),
    Opening_Date  NVARCHAR(50)
);

-- SUPPLIERS (80 rows)
CREATE TABLE bronze.suppliers (
    Supplier_ID    INT,
    Supplier_Name  NVARCHAR(100),
    Country        NVARCHAR(100),
    Phone          NVARCHAR(30)
);

-- TRANSACTION_ITEMS (14962 rows)
CREATE TABLE bronze.transaction_items (
    Line_ID         INT,
    Transaction_ID  NVARCHAR(50),
    Product_ID      INT,
    Promotion_ID    FLOAT,
    Quantity        FLOAT,
    Unit_Price      FLOAT
);

-- WAREHOUSES (8 rows)
CREATE TABLE bronze.warehouses (
    Warehouse_ID    INT,
    Warehouse_Name  NVARCHAR(100),
    City            NVARCHAR(100),
    State           NVARCHAR(10)
);
GO

-- ============================================================
-- STEP 4: Create Bronze Log Table
-- ============================================================
IF OBJECT_ID('bronze.load_log', 'U') IS NOT NULL DROP TABLE bronze.load_log;
GO

CREATE TABLE bronze.load_log (
    log_id          INT IDENTITY(1,1) PRIMARY KEY,
    table_name      NVARCHAR(100),
    rows_loaded     INT,
    load_status     NVARCHAR(20),    -- 'SUCCESS' or 'FAILED'
    error_message   NVARCHAR(MAX),
    loaded_at       DATETIME DEFAULT GETDATE()
);
GO

-- ============================================================
-- STEP 5: Stored Procedure - bronze.load_bronze
-- ============================================================
-- IMPORTANT: Before running this procedure, convert all your
-- .xlsx files to .csv (File > Save As > CSV in Excel).
-- Then update the file paths below to match your machine.
-- Example path: 'C:\DataWarehouse\SourceFiles\BRANDS.csv'
-- ============================================================

IF OBJECT_ID('bronze.load_bronze', 'P') IS NOT NULL
    DROP PROCEDURE bronze.load_bronze;
GO

CREATE PROCEDURE bronze.load_bronze
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @start_time   DATETIME;
    DECLARE @row_count    INT;
    DECLARE @error_msg    NVARCHAR(MAX);
    DECLARE @table_name   NVARCHAR(100);

    PRINT '============================================================';
    PRINT 'BRONZE LAYER LOAD STARTED: ' + CONVERT(NVARCHAR, GETDATE(), 120);
    PRINT '============================================================';

    -- ----------------------------------------------------------
    -- bronze.brands
    -- ----------------------------------------------------------
    SET @table_name = 'bronze.brands';
    SET @start_time = GETDATE();
    BEGIN TRY
        TRUNCATE TABLE bronze.brands;
        BULK INSERT bronze.brands
        FROM 'd:\GIU\6th Semester\Business Intelligence and Analytics\Project\Dataset\bi_full_dataset\BRANDS.csv'   -- << UPDATE PATH
        WITH (
            FIRSTROW        = 2,
            FIELDTERMINATOR = ',',
            ROWTERMINATOR   = '\n',
            TABLOCK
        );
        SELECT @row_count = COUNT(*) FROM bronze.brands;
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status)
        VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded ' + CAST(@row_count AS NVARCHAR) + ' rows into ' + @table_name;
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status, error_message)
        VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'ERROR loading ' + @table_name + ': ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- bronze.customers
    -- ----------------------------------------------------------
    SET @table_name = 'bronze.customers';
    SET @start_time = GETDATE();
    BEGIN TRY
        TRUNCATE TABLE bronze.customers;
        BULK INSERT bronze.customers
        FROM 'd:\GIU\6th Semester\Business Intelligence and Analytics\Project\Dataset\bi_full_dataset\CUSTOMERS.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
        SELECT @row_count = COUNT(*) FROM bronze.customers;
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status)
        VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded ' + CAST(@row_count AS NVARCHAR) + ' rows into ' + @table_name;
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status, error_message)
        VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'ERROR loading ' + @table_name + ': ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- bronze.deliveries
    -- ----------------------------------------------------------
    SET @table_name = 'bronze.deliveries';
    BEGIN TRY
        TRUNCATE TABLE bronze.deliveries;
        BULK INSERT bronze.deliveries
        FROM 'd:\GIU\6th Semester\Business Intelligence and Analytics\Project\Dataset\bi_full_dataset\DELIVERIES.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
        SELECT @row_count = COUNT(*) FROM bronze.deliveries;
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status)
        VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded ' + CAST(@row_count AS NVARCHAR) + ' rows into ' + @table_name;
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status, error_message)
        VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'ERROR loading ' + @table_name + ': ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- bronze.delivery_providers
    -- ----------------------------------------------------------
    SET @table_name = 'bronze.delivery_providers';
    BEGIN TRY
        TRUNCATE TABLE bronze.delivery_providers;
        BULK INSERT bronze.delivery_providers
        FROM 'd:\GIU\6th Semester\Business Intelligence and Analytics\Project\Dataset\bi_full_dataset\DELIVERY_PROVIDERS.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
        SELECT @row_count = COUNT(*) FROM bronze.delivery_providers;
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status)
        VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded ' + CAST(@row_count AS NVARCHAR) + ' rows into ' + @table_name;
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status, error_message)
        VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'ERROR loading ' + @table_name + ': ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- bronze.departments
    -- ----------------------------------------------------------
    SET @table_name = 'bronze.departments';
    BEGIN TRY
        TRUNCATE TABLE bronze.departments;
        BULK INSERT bronze.departments
        FROM 'd:\GIU\6th Semester\Business Intelligence and Analytics\Project\Dataset\bi_full_dataset\DEPARTMENTS.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
        SELECT @row_count = COUNT(*) FROM bronze.departments;
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status)
        VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded ' + CAST(@row_count AS NVARCHAR) + ' rows into ' + @table_name;
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status, error_message)
        VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'ERROR loading ' + @table_name + ': ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- bronze.employees
    -- ----------------------------------------------------------
    SET @table_name = 'bronze.employees';
    BEGIN TRY
        TRUNCATE TABLE bronze.employees;
        BULK INSERT bronze.employees
        FROM 'd:\GIU\6th Semester\Business Intelligence and Analytics\Project\Dataset\bi_full_dataset\EMPLOYEES.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
        SELECT @row_count = COUNT(*) FROM bronze.employees;
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status)
        VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded ' + CAST(@row_count AS NVARCHAR) + ' rows into ' + @table_name;
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status, error_message)
        VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'ERROR loading ' + @table_name + ': ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- bronze.inventory
    -- ----------------------------------------------------------
    SET @table_name = 'bronze.inventory';
    BEGIN TRY
        TRUNCATE TABLE bronze.inventory;
        BULK INSERT bronze.inventory
        FROM 'd:\GIU\6th Semester\Business Intelligence and Analytics\Project\Dataset\bi_full_dataset\INVENTORY.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
        SELECT @row_count = COUNT(*) FROM bronze.inventory;
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status)
        VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded ' + CAST(@row_count AS NVARCHAR) + ' rows into ' + @table_name;
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status, error_message)
        VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'ERROR loading ' + @table_name + ': ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- bronze.online_order_items
    -- ----------------------------------------------------------
    SET @table_name = 'bronze.online_order_items';
    BEGIN TRY
        TRUNCATE TABLE bronze.online_order_items;
        BULK INSERT bronze.online_order_items
        FROM 'd:\GIU\6th Semester\Business Intelligence and Analytics\Project\Dataset\bi_full_dataset\ONLINE_ORDER_ITEMS.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
        SELECT @row_count = COUNT(*) FROM bronze.online_order_items;
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status)
        VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded ' + CAST(@row_count AS NVARCHAR) + ' rows into ' + @table_name;
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status, error_message)
        VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'ERROR loading ' + @table_name + ': ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- bronze.online_orders
    -- ----------------------------------------------------------
    SET @table_name = 'bronze.online_orders';
    BEGIN TRY
        TRUNCATE TABLE bronze.online_orders;
        BULK INSERT bronze.online_orders
        FROM 'd:\GIU\6th Semester\Business Intelligence and Analytics\Project\Dataset\bi_full_dataset\ONLINE_ORDERS.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
        SELECT @row_count = COUNT(*) FROM bronze.online_orders;
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status)
        VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded ' + CAST(@row_count AS NVARCHAR) + ' rows into ' + @table_name;
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status, error_message)
        VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'ERROR loading ' + @table_name + ': ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- bronze.payments
    -- ----------------------------------------------------------
    SET @table_name = 'bronze.payments';
    BEGIN TRY
        TRUNCATE TABLE bronze.payments;
        BULK INSERT bronze.payments
        FROM 'd:\GIU\6th Semester\Business Intelligence and Analytics\Project\Dataset\bi_full_dataset\PAYMENTS.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
        SELECT @row_count = COUNT(*) FROM bronze.payments;
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status)
        VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded ' + CAST(@row_count AS NVARCHAR) + ' rows into ' + @table_name;
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status, error_message)
        VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'ERROR loading ' + @table_name + ': ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- bronze.pos_transactions
    -- ----------------------------------------------------------
    SET @table_name = 'bronze.pos_transactions';
    BEGIN TRY
        TRUNCATE TABLE bronze.pos_transactions;
        BULK INSERT bronze.pos_transactions
        FROM 'd:\GIU\6th Semester\Business Intelligence and Analytics\Project\Dataset\bi_full_dataset\POS_TRANSACTIONS.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
        SELECT @row_count = COUNT(*) FROM bronze.pos_transactions;
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status)
        VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded ' + CAST(@row_count AS NVARCHAR) + ' rows into ' + @table_name;
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status, error_message)
        VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'ERROR loading ' + @table_name + ': ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- bronze.product_suppliers
    -- ----------------------------------------------------------
    SET @table_name = 'bronze.product_suppliers';
    BEGIN TRY
        TRUNCATE TABLE bronze.product_suppliers;
        BULK INSERT bronze.product_suppliers
        FROM 'd:\GIU\6th Semester\Business Intelligence and Analytics\Project\Dataset\bi_full_dataset\PRODUCT_SUPPLIERS.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
        SELECT @row_count = COUNT(*) FROM bronze.product_suppliers;
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status)
        VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded ' + CAST(@row_count AS NVARCHAR) + ' rows into ' + @table_name;
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status, error_message)
        VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'ERROR loading ' + @table_name + ': ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- bronze.products
    -- ----------------------------------------------------------
    SET @table_name = 'bronze.products';
    BEGIN TRY
        TRUNCATE TABLE bronze.products;
        BULK INSERT bronze.products
        FROM 'd:\GIU\6th Semester\Business Intelligence and Analytics\Project\Dataset\bi_full_dataset\PRODUCTS.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
        SELECT @row_count = COUNT(*) FROM bronze.products;
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status)
        VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded ' + CAST(@row_count AS NVARCHAR) + ' rows into ' + @table_name;
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status, error_message)
        VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'ERROR loading ' + @table_name + ': ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- bronze.promotions
    -- ----------------------------------------------------------
    SET @table_name = 'bronze.promotions';
    BEGIN TRY
        TRUNCATE TABLE bronze.promotions;
        BULK INSERT bronze.promotions
        FROM 'd:\GIU\6th Semester\Business Intelligence and Analytics\Project\Dataset\bi_full_dataset\PROMOTIONS.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
        SELECT @row_count = COUNT(*) FROM bronze.promotions;
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status)
        VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded ' + CAST(@row_count AS NVARCHAR) + ' rows into ' + @table_name;
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status, error_message)
        VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'ERROR loading ' + @table_name + ': ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- bronze.registers
    -- ----------------------------------------------------------
    SET @table_name = 'bronze.registers';
    BEGIN TRY
        TRUNCATE TABLE bronze.registers;
        BULK INSERT bronze.registers
        FROM 'd:\GIU\6th Semester\Business Intelligence and Analytics\Project\Dataset\bi_full_dataset\REGISTERS.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
        SELECT @row_count = COUNT(*) FROM bronze.registers;
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status)
        VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded ' + CAST(@row_count AS NVARCHAR) + ' rows into ' + @table_name;
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status, error_message)
        VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'ERROR loading ' + @table_name + ': ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- bronze.stores
    -- ----------------------------------------------------------
    SET @table_name = 'bronze.stores';
    BEGIN TRY
        TRUNCATE TABLE bronze.stores;
        BULK INSERT bronze.stores
        FROM 'd:\GIU\6th Semester\Business Intelligence and Analytics\Project\Dataset\bi_full_dataset\STORES.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
        SELECT @row_count = COUNT(*) FROM bronze.stores;
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status)
        VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded ' + CAST(@row_count AS NVARCHAR) + ' rows into ' + @table_name;
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status, error_message)
        VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'ERROR loading ' + @table_name + ': ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- bronze.suppliers
    -- ----------------------------------------------------------
    SET @table_name = 'bronze.suppliers';
    BEGIN TRY
        TRUNCATE TABLE bronze.suppliers;
        BULK INSERT bronze.suppliers
        FROM 'd:\GIU\6th Semester\Business Intelligence and Analytics\Project\Dataset\bi_full_dataset\SUPPLIERS.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
        SELECT @row_count = COUNT(*) FROM bronze.suppliers;
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status)
        VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded ' + CAST(@row_count AS NVARCHAR) + ' rows into ' + @table_name;
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status, error_message)
        VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'ERROR loading ' + @table_name + ': ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- bronze.transaction_items
    -- ----------------------------------------------------------
    SET @table_name = 'bronze.transaction_items';
    BEGIN TRY
        TRUNCATE TABLE bronze.transaction_items;
        BULK INSERT bronze.transaction_items
        FROM 'd:\GIU\6th Semester\Business Intelligence and Analytics\Project\Dataset\bi_full_dataset\TRANSACTION_ITEMS.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
        SELECT @row_count = COUNT(*) FROM bronze.transaction_items;
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status)
        VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded ' + CAST(@row_count AS NVARCHAR) + ' rows into ' + @table_name;
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status, error_message)
        VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'ERROR loading ' + @table_name + ': ' + @error_msg;
    END CATCH;

    -- ----------------------------------------------------------
    -- bronze.warehouses
    -- ----------------------------------------------------------
    SET @table_name = 'bronze.warehouses';
    BEGIN TRY
        TRUNCATE TABLE bronze.warehouses;
        BULK INSERT bronze.warehouses
        FROM 'd:\GIU\6th Semester\Business Intelligence and Analytics\Project\Dataset\bi_full_dataset\WAREHOUSES.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);
        SELECT @row_count = COUNT(*) FROM bronze.warehouses;
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status)
        VALUES (@table_name, @row_count, 'SUCCESS');
        PRINT 'Loaded ' + CAST(@row_count AS NVARCHAR) + ' rows into ' + @table_name;
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO bronze.load_log (table_name, rows_loaded, load_status, error_message)
        VALUES (@table_name, 0, 'FAILED', @error_msg);
        PRINT 'ERROR loading ' + @table_name + ': ' + @error_msg;
    END CATCH;

    PRINT '============================================================';
    PRINT 'BRONZE LAYER LOAD COMPLETED: ' + CONVERT(NVARCHAR, GETDATE(), 120);
    PRINT '============================================================';
END;
GO

-- ============================================================
-- STEP 6: Execute the procedure
-- ============================================================
EXEC bronze.load_bronze;
GO

-- ============================================================
-- STEP 7: Validation Queries — Row counts vs expected
-- ============================================================
SELECT 'bronze.brands'             AS table_name, COUNT(*) AS loaded_rows, 30    AS expected FROM bronze.brands
UNION ALL
SELECT 'bronze.customers',          COUNT(*), 4000  FROM bronze.customers
UNION ALL
SELECT 'bronze.deliveries',         COUNT(*), 1927  FROM bronze.deliveries
UNION ALL
SELECT 'bronze.delivery_providers', COUNT(*), 8     FROM bronze.delivery_providers
UNION ALL
SELECT 'bronze.departments',        COUNT(*), 12    FROM bronze.departments
UNION ALL
SELECT 'bronze.employees',          COUNT(*), 800   FROM bronze.employees
UNION ALL
SELECT 'bronze.inventory',          COUNT(*), 3600  FROM bronze.inventory
UNION ALL
SELECT 'bronze.online_order_items', COUNT(*), 7151  FROM bronze.online_order_items
UNION ALL
SELECT 'bronze.online_orders',      COUNT(*), 3000  FROM bronze.online_orders
UNION ALL
SELECT 'bronze.payments',           COUNT(*), 3000  FROM bronze.payments
UNION ALL
SELECT 'bronze.pos_transactions',   COUNT(*), 6000  FROM bronze.pos_transactions
UNION ALL
SELECT 'bronze.product_suppliers',  COUNT(*), 1214  FROM bronze.product_suppliers
UNION ALL
SELECT 'bronze.products',           COUNT(*), 600   FROM bronze.products
UNION ALL
SELECT 'bronze.promotions',         COUNT(*), 120   FROM bronze.promotions
UNION ALL
SELECT 'bronze.registers',          COUNT(*), 218   FROM bronze.registers
UNION ALL
SELECT 'bronze.stores',             COUNT(*), 64    FROM bronze.stores
UNION ALL
SELECT 'bronze.suppliers',          COUNT(*), 80    FROM bronze.suppliers
UNION ALL
SELECT 'bronze.transaction_items',  COUNT(*), 14962 FROM bronze.transaction_items
UNION ALL
SELECT 'bronze.warehouses',         COUNT(*), 8     FROM bronze.warehouses
ORDER BY table_name;

-- View the load log
SELECT * FROM bronze.load_log ORDER BY loaded_at;
