-- ============================================================
-- SILVER LAYER - Full Script
-- Project: Business Intelligence & Data Analytics
-- Database: DataWarehouse
-- Schema: silver
-- ============================================================

USE DataWarehouse;
GO

-- ============================================================
-- STEP 1: Create the Silver Schema
-- ============================================================
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'silver')
    EXEC('CREATE SCHEMA silver');
GO

-- ============================================================
-- STEP 2: Create Silver Tables
-- ============================================================

-- Drop tables if they exist (for re-runs)
IF OBJECT_ID('silver.brands',               'U') IS NOT NULL DROP TABLE silver.brands;
IF OBJECT_ID('silver.customers',            'U') IS NOT NULL DROP TABLE silver.customers;
IF OBJECT_ID('silver.deliveries',           'U') IS NOT NULL DROP TABLE silver.deliveries;
IF OBJECT_ID('silver.delivery_providers',   'U') IS NOT NULL DROP TABLE silver.delivery_providers;
IF OBJECT_ID('silver.departments',          'U') IS NOT NULL DROP TABLE silver.departments;
IF OBJECT_ID('silver.employees',            'U') IS NOT NULL DROP TABLE silver.employees;
IF OBJECT_ID('silver.inventory',            'U') IS NOT NULL DROP TABLE silver.inventory;
IF OBJECT_ID('silver.online_order_items',   'U') IS NOT NULL DROP TABLE silver.online_order_items;
IF OBJECT_ID('silver.online_orders',        'U') IS NOT NULL DROP TABLE silver.online_orders;
IF OBJECT_ID('silver.payments',             'U') IS NOT NULL DROP TABLE silver.payments;
IF OBJECT_ID('silver.pos_transactions',     'U') IS NOT NULL DROP TABLE silver.pos_transactions;
IF OBJECT_ID('silver.product_suppliers',    'U') IS NOT NULL DROP TABLE silver.product_suppliers;
IF OBJECT_ID('silver.products',             'U') IS NOT NULL DROP TABLE silver.products;
IF OBJECT_ID('silver.promotions',           'U') IS NOT NULL DROP TABLE silver.promotions;
IF OBJECT_ID('silver.registers',            'U') IS NOT NULL DROP TABLE silver.registers;
IF OBJECT_ID('silver.stores',               'U') IS NOT NULL DROP TABLE silver.stores;
IF OBJECT_ID('silver.suppliers',            'U') IS NOT NULL DROP TABLE silver.suppliers;
IF OBJECT_ID('silver.transaction_items',    'U') IS NOT NULL DROP TABLE silver.transaction_items;
IF OBJECT_ID('silver.warehouses',           'U') IS NOT NULL DROP TABLE silver.warehouses;
GO

-- BRANDS
CREATE TABLE silver.brands (
    Brand_ID    INT,
    Brand_Name  NVARCHAR(100)
);

-- CUSTOMERS (Includes Derived Columns and Cleansed Data)
CREATE TABLE silver.customers (
    Customer_ID     INT,
    First_Name      NVARCHAR(100),
    Last_Name       NVARCHAR(100),
    Full_Name       NVARCHAR(200), -- Derived Column
    Gender          NVARCHAR(10),  -- Standardized values
    City            NVARCHAR(100),
    Loyalty_Level   NVARCHAR(20),  -- NULLs Handled
    Email           NVARCHAR(200)  -- Standardized (Lower Case)
);

-- DELIVERIES (Dates Standardized)
CREATE TABLE silver.deliveries (
    Delivery_ID      INT,
    Order_ID         INT,
    Provider_ID      INT,
    Ship_Date        DATE,           -- Cleansed from text
    Delivery_Date    DATE,           -- Cleansed from text
    Delivery_Status  NVARCHAR(50)
);

-- DELIVERY PROVIDERS
CREATE TABLE silver.delivery_providers (
    Provider_ID    INT,
    Provider_Name  NVARCHAR(100),
    Phone          NVARCHAR(30)
);

-- DEPARTMENTS
CREATE TABLE silver.departments (
    Department_ID    INT,
    Department_Name  NVARCHAR(100)
);

-- EMPLOYEES (Gender & Dates Standardized)
CREATE TABLE silver.employees (
    Employee_ID  INT,
    Name         NVARCHAR(150),
    Gender       NVARCHAR(10),    -- Standardized values
    Position     NVARCHAR(100),
    Store_ID     INT,
    Hire_Date    DATE             -- Cleansed from text
);

-- INVENTORY (Dates Standardized)
CREATE TABLE silver.inventory (
    Inventory_ID  INT,
    Store_ID      INT,
    Product_ID    INT,
    Stock_Level   INT,
    Last_Updated  DATETIME        -- Cleansed from text
);

-- ONLINE ORDER ITEMS (Derived Column Added)
CREATE TABLE silver.online_order_items (
    Order_Item_ID  INT,
    Order_ID       INT,
    Product_ID     INT,
    Promotion_ID   INT,
    Quantity       INT,
    Unit_Price     FLOAT,
    Line_Total     FLOAT          -- Derived Column (Quantity * Unit Price)
);

-- ONLINE ORDERS (Dates Standardized)
CREATE TABLE silver.online_orders (
    Order_ID      INT,
    Customer_ID   INT,
    Warehouse_ID  INT,
    Order_Time    DATETIME,       -- Cleansed from text
    Order_Status  NVARCHAR(50),
    Order_Total   FLOAT
);

-- PAYMENTS (Dates Standardized)
CREATE TABLE silver.payments (
    Payment_ID      INT,
    Order_ID        INT,
    Payment_Method  NVARCHAR(50),
    Payment_Amount  FLOAT,
    Payment_Time    DATETIME        -- Cleansed from text
);

-- POS TRANSACTIONS (Dates Standardized)
CREATE TABLE silver.pos_transactions (
    Transaction_ID    NVARCHAR(50),
    Store_ID          INT,
    Register_ID       INT,
    Employee_ID       INT,
    Customer_ID       INT,
    Transaction_Time  DATETIME        -- Cleansed from text
);

-- PRODUCT SUPPLIERS
CREATE TABLE silver.product_suppliers (
    Product_ID    INT,
    Supplier_ID   INT,
    Supply_Price  FLOAT
);

-- PRODUCTS
CREATE TABLE silver.products (
    Product_ID     INT,
    SKU            NVARCHAR(50),
    Product_Name   NVARCHAR(200),
    Brand_ID       INT,
    Department_ID  INT,
    Package_Size   NVARCHAR(50)
);

-- PROMOTIONS (Dates Standardized)
CREATE TABLE silver.promotions (
    Promotion_ID      INT,
    Promo_Type        NVARCHAR(50),
    Discount_Percent  FLOAT,
    Start_Date        DATE,           -- Cleansed from text
    End_Date          DATE            -- Cleansed from text
);

-- REGISTERS
CREATE TABLE silver.registers (
    Register_ID      INT,
    Store_ID         INT,
    Register_Number  INT
);

-- STORES (Dates Standardized)
CREATE TABLE silver.stores (
    Store_ID      INT,
    Store_Name    NVARCHAR(100),
    City          NVARCHAR(100),
    State         NVARCHAR(10),
    Region        NVARCHAR(50),
    Opening_Date  DATE            -- Cleansed from text
);

-- SUPPLIERS
CREATE TABLE silver.suppliers (
    Supplier_ID    INT,
    Supplier_Name  NVARCHAR(100),
    Country        NVARCHAR(100),
    Phone          NVARCHAR(30)
);

-- TRANSACTION ITEMS (Derived Column Added)
CREATE TABLE silver.transaction_items (
    Line_ID         INT,
    Transaction_ID  NVARCHAR(50),
    Product_ID      INT,
    Promotion_ID    INT,
    Quantity        INT,
    Unit_Price      FLOAT,
    Line_Total      FLOAT         -- Derived Column (Quantity * Unit Price)
);

-- WAREHOUSES
CREATE TABLE silver.warehouses (
    Warehouse_ID    INT,
    Warehouse_Name  NVARCHAR(100),
    City            NVARCHAR(100),
    State           NVARCHAR(10)
);
GO

-- ============================================================
-- STEP 3: Create Silver Log Table
-- ============================================================
IF OBJECT_ID('silver.load_log', 'U') IS NOT NULL DROP TABLE silver.load_log;
GO

CREATE TABLE silver.load_log (
    log_id          INT IDENTITY(1,1) PRIMARY KEY,
    table_name      NVARCHAR(100),
    rows_loaded     INT,
    load_status     NVARCHAR(20),    -- 'SUCCESS' or 'FAILED'
    error_message   NVARCHAR(MAX),
    loaded_at       DATETIME DEFAULT GETDATE()
);
GO

-- ============================================================
-- STEP 4: Stored Procedure - silver.load_silver
-- ============================================================
IF OBJECT_ID('silver.load_silver', 'P') IS NOT NULL
    DROP PROCEDURE silver.load_silver;
GO

CREATE PROCEDURE silver.load_silver
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @start_time   DATETIME;
    DECLARE @row_count    INT;
    DECLARE @error_msg    NVARCHAR(MAX);
    DECLARE @table_name   NVARCHAR(100);

    PRINT '============================================================';
    PRINT 'SILVER LAYER LOAD STARTED: ' + CONVERT(NVARCHAR, GETDATE(), 120);
    PRINT '============================================================';

    -- ----------------------------------------------------------
    -- silver.brands
    -- ----------------------------------------------------------
    SET @table_name = 'silver.brands';
    BEGIN TRY
        TRUNCATE TABLE silver.brands;
        INSERT INTO silver.brands (Brand_ID, Brand_Name)
        SELECT DISTINCT
            Brand_ID, 
            TRIM(Brand_Name)
        FROM bronze.brands;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
    END CATCH;

    -- ----------------------------------------------------------
    -- silver.customers
    -- ----------------------------------------------------------
    SET @table_name = 'silver.customers';
    BEGIN TRY
        TRUNCATE TABLE silver.customers;
        INSERT INTO silver.customers (Customer_ID, First_Name, Last_Name, Full_Name, Gender, City, Loyalty_Level, Email)
        SELECT 
            Customer_ID,
            TRIM(First_Name),
            TRIM(Last_Name),
            CONCAT(TRIM(First_Name), ' ', TRIM(Last_Name)), -- Derived: Full Name
            CASE 
                WHEN TRIM(Gender) IN ('M', 'Male') THEN 'Male'
                WHEN TRIM(Gender) IN ('F', 'Female') THEN 'Female'
                ELSE 'Unknown'
            END, -- Standardized: Gender
            TRIM(City),
            ISNULL(TRIM(Loyalty_Level), 'Standard'), -- Handle NULLs: Provide default Loyalty Level
            LOWER(TRIM(Email)) -- Standardized: Lowercase Email
        FROM bronze.customers;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
    END CATCH;

    -- ----------------------------------------------------------
    -- silver.deliveries
    -- ----------------------------------------------------------
    SET @table_name = 'silver.deliveries';
    BEGIN TRY
        TRUNCATE TABLE silver.deliveries;
        INSERT INTO silver.deliveries (Delivery_ID, Order_ID, Provider_ID, Ship_Date, Delivery_Date, Delivery_Status)
        SELECT 
            Delivery_ID,
            Order_ID,
            Provider_ID,
            TRY_CAST(Ship_Date AS DATE), -- Standardized: String to DATE
            TRY_CAST(Delivery_Date AS DATE), -- Standardized: String to DATE
            TRIM(Delivery_Status)
        FROM bronze.deliveries;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
    END CATCH;

    -- ----------------------------------------------------------
    -- silver.delivery_providers
    -- ----------------------------------------------------------
    SET @table_name = 'silver.delivery_providers';
    BEGIN TRY
        TRUNCATE TABLE silver.delivery_providers;
        INSERT INTO silver.delivery_providers (Provider_ID, Provider_Name, Phone)
        SELECT DISTINCT
            Provider_ID,
            TRIM(Provider_Name),
            TRIM(Phone)
        FROM bronze.delivery_providers;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
    END CATCH;

    -- ----------------------------------------------------------
    -- silver.departments
    -- ----------------------------------------------------------
    SET @table_name = 'silver.departments';
    BEGIN TRY
        TRUNCATE TABLE silver.departments;
        INSERT INTO silver.departments (Department_ID, Department_Name)
        SELECT DISTINCT
            Department_ID,
            TRIM(Department_Name)
        FROM bronze.departments;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
    END CATCH;

    -- ----------------------------------------------------------
    -- silver.employees
    -- ----------------------------------------------------------
    SET @table_name = 'silver.employees';
    BEGIN TRY
        TRUNCATE TABLE silver.employees;
        INSERT INTO silver.employees (Employee_ID, Name, Gender, Position, Store_ID, Hire_Date)
        SELECT 
            Employee_ID,
            TRIM(Name),
            CASE 
                WHEN TRIM(Gender) IN ('M', 'Male') THEN 'Male'
                WHEN TRIM(Gender) IN ('F', 'Female') THEN 'Female'
                ELSE 'Unknown'
            END, -- Standardized: Gender
            TRIM(Position),
            Store_ID,
            TRY_CAST(Hire_Date AS DATE) -- Standardized: String to DATE
        FROM bronze.employees;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
    END CATCH;

    -- ----------------------------------------------------------
    -- silver.inventory
    -- ----------------------------------------------------------
    SET @table_name = 'silver.inventory';
    BEGIN TRY
        TRUNCATE TABLE silver.inventory;
        INSERT INTO silver.inventory (Inventory_ID, Store_ID, Product_ID, Stock_Level, Last_Updated)
        SELECT 
            Inventory_ID,
            Store_ID,
            Product_ID,
            Stock_Level,
            TRY_CAST(Last_Updated AS DATETIME) -- Standardized: String to DATETIME
        FROM bronze.inventory;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
    END CATCH;

    -- ----------------------------------------------------------
    -- silver.online_order_items
    -- ----------------------------------------------------------
    SET @table_name = 'silver.online_order_items';
    BEGIN TRY
        TRUNCATE TABLE silver.online_order_items;
        INSERT INTO silver.online_order_items (Order_Item_ID, Order_ID, Product_ID, Promotion_ID, Quantity, Unit_Price, Line_Total)
        SELECT 
            Order_Item_ID,
            Order_ID,
            Product_ID,
            Promotion_ID,
            Quantity,
            Unit_Price,
            ROUND((Quantity * Unit_Price), 2) AS Line_Total -- Derived: Line Total
        FROM bronze.online_order_items;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
    END CATCH;

    -- ----------------------------------------------------------
    -- silver.online_orders
    -- ----------------------------------------------------------
    SET @table_name = 'silver.online_orders';
    BEGIN TRY
        TRUNCATE TABLE silver.online_orders;
        INSERT INTO silver.online_orders (Order_ID, Customer_ID, Warehouse_ID, Order_Time, Order_Status, Order_Total)
        SELECT 
            Order_ID,
            Customer_ID,
            Warehouse_ID,
            TRY_CAST(Order_Time AS DATETIME), -- Standardized: String to DATETIME
            TRIM(Order_Status),
            Order_Total
        FROM bronze.online_orders;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
    END CATCH;

    -- ----------------------------------------------------------
    -- silver.payments
    -- ----------------------------------------------------------
    SET @table_name = 'silver.payments';
    BEGIN TRY
        TRUNCATE TABLE silver.payments;
        INSERT INTO silver.payments (Payment_ID, Order_ID, Payment_Method, Payment_Amount, Payment_Time)
        SELECT 
            Payment_ID,
            Order_ID,
            TRIM(Payment_Method),
            Payment_Amount,
            TRY_CAST(Payment_Time AS DATETIME) -- Standardized: String to DATETIME
        FROM bronze.payments;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
    END CATCH;

    -- ----------------------------------------------------------
    -- silver.pos_transactions
    -- ----------------------------------------------------------
    SET @table_name = 'silver.pos_transactions';
    BEGIN TRY
        TRUNCATE TABLE silver.pos_transactions;
        INSERT INTO silver.pos_transactions (Transaction_ID, Store_ID, Register_ID, Employee_ID, Customer_ID, Transaction_Time)
        SELECT 
            TRIM(Transaction_ID),
            Store_ID,
            Register_ID,
            Employee_ID,
            Customer_ID,
            TRY_CAST(Transaction_Time AS DATETIME) -- Standardized: String to DATETIME
        FROM bronze.pos_transactions;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
    END CATCH;

    -- ----------------------------------------------------------
    -- silver.product_suppliers
    -- ----------------------------------------------------------
    SET @table_name = 'silver.product_suppliers';
    BEGIN TRY
        TRUNCATE TABLE silver.product_suppliers;
        INSERT INTO silver.product_suppliers (Product_ID, Supplier_ID, Supply_Price)
        SELECT 
            Product_ID,
            Supplier_ID,
            Supply_Price
        FROM bronze.product_suppliers;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
    END CATCH;

    -- ----------------------------------------------------------
    -- silver.products
    -- ----------------------------------------------------------
    SET @table_name = 'silver.products';
    BEGIN TRY
        TRUNCATE TABLE silver.products;
        INSERT INTO silver.products (Product_ID, SKU, Product_Name, Brand_ID, Department_ID, Package_Size)
        SELECT 
            Product_ID,
            TRIM(SKU),
            TRIM(Product_Name),
            Brand_ID,
            Department_ID,
            TRIM(Package_Size)
        FROM bronze.products;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
    END CATCH;

    -- ----------------------------------------------------------
    -- silver.promotions
    -- ----------------------------------------------------------
    SET @table_name = 'silver.promotions';
    BEGIN TRY
        TRUNCATE TABLE silver.promotions;
        INSERT INTO silver.promotions (Promotion_ID, Promo_Type, Discount_Percent, Start_Date, End_Date)
        SELECT 
            Promotion_ID,
            TRIM(Promo_Type),
            Discount_Percent,
            TRY_CAST(Start_Date AS DATE), -- Standardized: String to DATE
            TRY_CAST(End_Date AS DATE)    -- Standardized: String to DATE
        FROM bronze.promotions;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
    END CATCH;

    -- ----------------------------------------------------------
    -- silver.registers
    -- ----------------------------------------------------------
    SET @table_name = 'silver.registers';
    BEGIN TRY
        TRUNCATE TABLE silver.registers;
        INSERT INTO silver.registers (Register_ID, Store_ID, Register_Number)
        SELECT 
            Register_ID,
            Store_ID,
            Register_Number
        FROM bronze.registers;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
    END CATCH;

    -- ----------------------------------------------------------
    -- silver.stores
    -- ----------------------------------------------------------
    SET @table_name = 'silver.stores';
    BEGIN TRY
        TRUNCATE TABLE silver.stores;
        INSERT INTO silver.stores (Store_ID, Store_Name, City, State, Region, Opening_Date)
        SELECT 
            Store_ID,
            TRIM(Store_Name),
            TRIM(City),
            TRIM(State),
            TRIM(Region),
            TRY_CAST(Opening_Date AS DATE) -- Standardized: String to DATE
        FROM bronze.stores;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
    END CATCH;

    -- ----------------------------------------------------------
    -- silver.suppliers
    -- ----------------------------------------------------------
    SET @table_name = 'silver.suppliers';
    BEGIN TRY
        TRUNCATE TABLE silver.suppliers;
        INSERT INTO silver.suppliers (Supplier_ID, Supplier_Name, Country, Phone)
        SELECT DISTINCT
            Supplier_ID,
            TRIM(Supplier_Name),
            TRIM(Country),
            TRIM(Phone)
        FROM bronze.suppliers;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
    END CATCH;

    -- ----------------------------------------------------------
    -- silver.transaction_items
    -- ----------------------------------------------------------
    SET @table_name = 'silver.transaction_items';
    BEGIN TRY
        TRUNCATE TABLE silver.transaction_items;
        INSERT INTO silver.transaction_items (Line_ID, Transaction_ID, Product_ID, Promotion_ID, Quantity, Unit_Price, Line_Total)
        SELECT 
            Line_ID,
            TRIM(Transaction_ID),
            Product_ID,
            Promotion_ID,
            Quantity,
            Unit_Price,
            ROUND((Quantity * Unit_Price), 2) AS Line_Total -- Derived: Line Total
        FROM bronze.transaction_items;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
    END CATCH;

    -- ----------------------------------------------------------
    -- silver.warehouses
    -- ----------------------------------------------------------
    SET @table_name = 'silver.warehouses';
    BEGIN TRY
        TRUNCATE TABLE silver.warehouses;
        INSERT INTO silver.warehouses (Warehouse_ID, Warehouse_Name, City, State)
        SELECT DISTINCT
            Warehouse_ID,
            TRIM(Warehouse_Name),
            TRIM(City),
            TRIM(State)
        FROM bronze.warehouses;
        SELECT @row_count = @@ROWCOUNT;
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status) VALUES (@table_name, @row_count, 'SUCCESS');
    END TRY
    BEGIN CATCH
        SET @error_msg = ERROR_MESSAGE();
        INSERT INTO silver.load_log (table_name, rows_loaded, load_status, error_message) VALUES (@table_name, 0, 'FAILED', @error_msg);
    END CATCH;

    PRINT '============================================================';
    PRINT 'SILVER LAYER LOAD COMPLETED: ' + CONVERT(NVARCHAR, GETDATE(), 120);
    PRINT '============================================================';
END;
GO

-- ============================================================
-- STEP 5: Execute the procedure
-- ============================================================
EXEC silver.load_silver;
GO

-- ============================================================
-- STEP 6: Validation Queries
-- ============================================================
SELECT 'silver.brands'             AS table_name, COUNT(*) AS loaded_rows, 30    AS expected FROM silver.brands
UNION ALL
SELECT 'silver.customers',          COUNT(*), 4000  FROM silver.customers
UNION ALL
SELECT 'silver.deliveries',         COUNT(*), 1927  FROM silver.deliveries
UNION ALL
SELECT 'silver.delivery_providers', COUNT(*), 8     FROM silver.delivery_providers
UNION ALL
SELECT 'silver.departments',        COUNT(*), 12    FROM silver.departments
UNION ALL
SELECT 'silver.employees',          COUNT(*), 800   FROM silver.employees
UNION ALL
SELECT 'silver.inventory',          COUNT(*), 3600  FROM silver.inventory
UNION ALL
SELECT 'silver.online_order_items', COUNT(*), 7151  FROM silver.online_order_items
UNION ALL
SELECT 'silver.online_orders',      COUNT(*), 3000  FROM silver.online_orders
UNION ALL
SELECT 'silver.payments',           COUNT(*), 3000  FROM silver.payments
UNION ALL
SELECT 'silver.pos_transactions',   COUNT(*), 6000  FROM silver.pos_transactions
UNION ALL
SELECT 'silver.product_suppliers',  COUNT(*), 1214  FROM silver.product_suppliers
UNION ALL
SELECT 'silver.products',           COUNT(*), 600   FROM silver.products
UNION ALL
SELECT 'silver.promotions',         COUNT(*), 120   FROM silver.promotions
UNION ALL
SELECT 'silver.registers',          COUNT(*), 218   FROM silver.registers
UNION ALL
SELECT 'silver.stores',             COUNT(*), 64    FROM silver.stores
UNION ALL
SELECT 'silver.suppliers',          COUNT(*), 80    FROM silver.suppliers
UNION ALL
SELECT 'silver.transaction_items',  COUNT(*), 14962 FROM silver.transaction_items
UNION ALL
SELECT 'silver.warehouses',         COUNT(*), 8     FROM silver.warehouses
ORDER BY table_name;

-- View the load log
SELECT * FROM silver.load_log ORDER BY loaded_at;
