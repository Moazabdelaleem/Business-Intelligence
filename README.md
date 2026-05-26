# End-to-End Enterprise Data Warehouse & Interactive Visual Analytics

An enterprise-grade Data Warehousing and Business Intelligence solution designed for the **Business Intelligence & Data Analytics (BIDA)** course (6th Semester) at GIU. 

This project implements a fully automated **Medallion Architecture** (Bronze, Silver, Gold layers) inside **Microsoft SQL Server**, serving as the semantic back-end for an interactive, analytical **Power BI Dashboard** that compares brick-and-mortar physical sales (POS) against digital e-commerce channels (Online).

---

## 🏗️ Architecture Overview

The system processes data from raw flat source files (ERP & CRM CSVs) and refines it through three successive database schemas inside SQL Server to isolate staging, ensure data quality, and model conformed analytics.

```mermaid
graph TD
    %% Source Layer
    subgraph Data_Sources["1. Raw Data Sources (CSVs)"]
        CSV["CRM & ERP Flat CSVs<br>(Customers, Orders, Stores, Products...)"]
    end

    %% SQL Server Medallion Layers
    subgraph SQL_Server["2. Microsoft SQL Server Data Warehouse"]
        
        %% Bronze Schema
        subgraph Bronze_Schema["Bronze Schema (Staging)"]
            B_Tables["19 Raw Tables<br>(Mirrors CSV schemas exactly)"]
            B_Log["bronze.load_log<br>(Auditing & Row Counts)"]
            B_SP["bronze.load_bronze<br>(Stored Procedure / BULK INSERT)"]
        end
        
        %% Silver Schema
        subgraph Silver_Schema["Silver Schema (Cleansing & Standardization)"]
            S_Tables["19 Cleansed Tables<br>(Typed, Trimmed, Standardized)"]
            S_Log["silver.load_log<br>(Transformation Auditing)"]
            S_SP["silver.load_silver<br>(Cleansing Stored Procedure)"]
        end
        
        %% Gold Schema
        subgraph Gold_Schema["Gold Schema (Galaxy dimensional modeling)"]
            D1["gold.dim_customer (Conformed)"]
            D2["gold.dim_product (Conformed)"]
            D3["gold.dim_date (Conformed)"]
            D4["gold.dim_promotion (Conformed)"]
            D5["gold.dim_store (Exclusive)"]
            
            F1["gold.fact_pos_sales<br>(Physical store transactions)"]
            F2["gold.fact_online_sales<br>(Digital order line items)"]
            
            G_Log["gold.load_log<br>(Dimensions & Facts Audit)"]
            G_SP["gold.load_gold<br>(Dimensional load procedure)"]
        end
    end

    %% Visual Analytics Layer
    subgraph BI_Dashboard["3. Analytical Power BI Dashboard"]
        PBI["Final Dashboard.pbix<br>(Semantic model & 4 Reporting Pages)"]
    end

    %% Connections
    CSV -->|BULK INSERT| B_Tables
    B_SP -.->|Manages| B_Tables
    B_Tables -->|Transform, Clean, Cast| S_Tables
    S_SP -.->|Manages| S_Tables
    S_Tables -->|Denormalize, SK mapping, Pivot| Gold_Schema
    G_SP -.->|Manages| Gold_Schema
    
    %% Relationships in Gold Schema
    D1 --> F1
    D1 --> F2
    D2 --> F1
    D2 --> F2
    D3 --> F1
    D3 --> F2
    D4 --> F1
    D4 --> F2
    D5 --> F1
    
    %% BI Link
    Gold_Schema -->|SQL Server Direct Import| PBI
```

---

## 🗂️ Project Repository Files

The repository consists of the following core deliverables:

*   **[bronze_layer.sql](./bronze_layer.sql)**: Sets up the SQL Server database `DataWarehouse`, configures the `bronze` schema, sets up raw staging tables, and implements the stored procedure for bulk ingestion auditing.
*   **[silver_layer.sql](./silver_layer.sql)**: Contains the definition of the `silver` schema, structured tables with appropriate SQL datatypes, and the stored procedure executing the formatting, normalization, and derived column rules.
*   **[gold_layer.sql](./gold_layer.sql)**: Creates the `gold` schema and models the dimensional Galaxy schema. It maps conformed dimensions, loads surrogate keys, sets up relationship constraints, and contains placeholder records for referential integrity.
*   **[Final Dashboard.pbix](./Final%20Dashboard.pbix)**: The Power BI report containing the semantic data model, DAX measures, KPIs, custom navigation, and the interactive visualizations.

---

## 🛠️ Medallion Layer Implementation Details

### 1. Ingestion & Staging (Bronze Layer)
The **Bronze Layer** acts as the staging area where data is captured exactly as received from CSV source files to preserve the audit trail and guarantee 100% data fidelity.
*   **Tables Implemented (19 tables)**: Covers all primary operational datasets (brands, customers, deliveries, departments, employees, inventory, online order items, payments, POS transactions, products, stores, suppliers, warehouses, etc.).
*   **Loading Procedure (`bronze.load_bronze`)**:
    1.  Uses `TRUNCATE TABLE` on all target staging tables to prevent duplicating static histories on re-runs.
    2.  Ingests CSV inputs via the `BULK INSERT` batch loading API.
    3.  Captures execution metadata, table row counts, execution success state (`SUCCESS`/`FAILED`), and detailed SQL error diagnostics, committing them to `bronze.load_log`.

### 2. Cleansing & Quality Enforcement (Silver Layer)
The **Silver Layer** enforces strict data type casting, structures schema relationships, standardizes string representations, and generates business-enriched columns.
*   **String Formatting**: Applies `TRIM()` to strip out trailing whitespace and pads created by raw exports.
*   **Standardization**: Standardizes gender flags (`M`, `Male`, `F`, `Female`) into consistent values (`Male`, `Female`), and lowercases email fields to streamline unique identifications.
*   **Derived Columns & Enrichment**:
    *   Creates a single conformed `Full_Name` (concatenating customer first and last names).
    *   Computes transaction line item totals (`Line_Total = Quantity * Unit_Price`).
*   **Data Integrity & Null Handling**: Replaces missing variables with default options (e.g., fallback default `'Standard'` for customer `Loyalty_Level`). Casts alphanumeric dates into native SQL `DATE` or `DATETIME` via `TRY_CAST()`.
*   **Auditing**: Details rows loaded and validation checks to `silver.load_log`.

### 3. Dimensional Modeling (Gold Layer)
The **Gold Layer** structures data into a conformed dimensional schema designed to answer business questions via cross-channel sales analytics (POS and Online channels).
*   **Dimension Tables (Conformed)**: Isolation from operational changes is maintained by utilizing integer auto-incrementing Surrogate Keys (`customer_sk`, `product_sk`, `date_sk`, `promotion_sk`).
    *   `gold.dim_customer`: Customer attributes, segments, and demography.
    *   `gold.dim_product`: Denormalized product classification (joins brand and department hierarchies).
    *   `gold.dim_date`: Time-intelligence dimension featuring YYYYMMDD surrogate integer keys.
    *   `gold.dim_promotion`: Marketing promotions catalog.
    *   `gold.dim_store`: Store location details (exclusive to the physical retail channel).
*   **Fact Tables (Galaxy Constellation)**:
    *   `gold.fact_pos_sales`: Tracks individual receipt line items sold at physical registers. Connects to customers, products, stores, dates, and promotions.
    *   `gold.fact_online_sales`: Tracks digital order line items. Connects to customers, products, dates, promotions, and incorporates payment method properties.
*   **Referential Integrity (Surrogate Key `-1` Strategy)**: 
    *   To prevent load breaks, dimension tables insert a placeholder row with a key of `-1` (indicating `Unknown` or `No Promotion`). 
    *   Fact table ingestion procedures dynamically map unmatched, empty, or orphan natural keys to `-1` using `ISNULL()`. This guarantees **100% referential integrity** and prevents visual dropouts in Power BI filters.
    *   Foreign key constraints are explicitly enforced at the database level.

---

## 📊 Business Analytics & Power BI Dashboard (PD3)

The visual layer connects directly to the SQL Server Gold Layer. It is designed around two corporate personas with distinct operational mandates and analytical goals. The dashboard supports cross-channel, cross-schema reporting, comparing physical retail operations (POS) and digital e-commerce channels (Online).

---

### 👤 Target User Personas

#### 1. Sarah Mitchell — Regional Sales Director
*   **Business Role**: Senior executive overseeing sales performance, channel operations, and regional growth targets.
*   **Analytical Focus**: Strategic channel mix, revenue targets, physical-vs-digital growth, and geographic distribution of sales.
*   **Business Needs**: High-level KPIs, MoM/YoY growth rates, time-intelligence calculations, and quick access to geographic performance clusters.

#### 2. Ahmed Karim — Marketing & CRM Analyst
*   **Business Role**: Mid-level analyst evaluating promotional campaign returns and customer lifetime behaviors.
*   **Analytical Focus**: Campaign conversion rates, department contributions, payment methods preference, and loyalty tier dynamics.
*   **Business Needs**: Detailed transaction trends, promotion performance comparisons, customer demographics, and ranked top-tier customer spending.

---

### 📊 Business Questions & User Stories Mapping

Across both personas, the dashboard answers **30 business questions** mapped from user stories. At least **3-4 questions per persona** utilize cross-schema integration (blending data from both the physical store transactions and digital e-commerce orders schemas).

#### Persona 1: Sarah Mitchell (Sales Operations)

| # | User Story | Business Question | Dashboard Visual Mapping | Channel Scope |
| :--- | :--- | :--- | :--- | :--- |
| **1** | As a Sales Director, I want to track total monthly sales trends to identify peaks. | *What is the total revenue trend month by month?* | **Total Revenue Trend** (Line Chart) | Global (All Channels) |
| **2** | As a Sales Director, I want to see regional contributions to check territorial targets. | *Which region generates the highest revenue?* | **Revenue by Region** (Donut Chart) | POS (Physical Stores) |
| **3** | As a Sales Director, I want to locate urban revenue clusters to target new stores. | *Which city contributes the most to overall sales?* | **Revenue by City** (Treemap Visual) | Global (All Channels) |
| **4** | As a Sales Director, I want to review product categories to see stock performance. | *What is the revenue breakdown by product department?* | **Revenue by Product Department** (Bar Chart) | Global (All Channels) |
| **5** | As a Sales Director, I want to compare sales channels to check online migration. | *How does POS revenue compare to Online revenue over time?* | **POS vs Online Channel Mix** (Stacked Bar Chart) | **Cross-Schema (Fact Union)** |
| **6** | As a Sales Director, I want to track immediate growth to report to the board. | *What is the MoM growth percentage for the current period?* | **MoM Growth %** (KPI Card with indicator) | Global (All Channels) |
| **7** | As a Sales Director, I want to monitor brand performance trends in the market. | *Which product brand drives the most revenue per month?* | **Revenue by Brand** (Trended Line Chart) | Global (All Channels) |
| **8** | As a Sales Director, I want to know overall transaction volume to monitor traffic. | *What is the total number of transactions across all channels?* | **Total Transactions Count** (KPI Card) | **Cross-Schema (Fact Count)** |
| **9** | As a Sales Director, I want to compare average basket sizes to evaluate customer spending. | *What is the average POS transaction value vs online order value?* | **Avg POS vs Avg Online Order Value** (Dual KPI Cards) | **Cross-Schema (Fact Ratios)** |
| **10** | As a Sales Director, I want to slice metrics by time periods for quarterly reviews. | *How does sales performance vary across years and quarters?* | **Year and Quarter Slicers** (Global Slicer Panel) | Global (All Channels) |
| **11** | As a Sales Director, I want to switch calculation metrics dynamically. | *How do YTD, MTD, and YoY figures compare dynamically?* | **Time Intelligence Metric Slicer** (Calculation Group) | Global (All Channels) |
| **12** | As a Sales Director, I want to evaluate customer loyalty spending habits across channels. | *How does loyalty level affect store vs online revenue?* | **Channel Revenue by Loyalty Level** (Clustered Bar) | **Cross-Schema (Fact-Dim Link)** |
| **13** | As a Sales Director, I want to track individual physical store performance. | *What is the revenue contribution of each physical store?* | **Store Revenue Performance** (Data Table) | POS (Physical Stores) |
| **14** | As a Sales Director, I want to monitor cashier throughput at registers. | *Which cash registers handle the highest transaction counts?* | **Register In-Store Throughput** (Ranked Table) | POS (Physical Stores) |
| **15** | As a Sales Director, I want to isolate specific categories on demand. | *Can I filter the entire sales dashboard by product department?* | **Department Dropdown Slicer** (Global Page Slicer) | Global (All Channels) |

#### Persona 2: Ahmed Karim (Marketing & CRM)

| # | User Story | Business Question | Dashboard Visual Mapping | Channel Scope |
| :--- | :--- | :--- | :--- | :--- |
| **1** | As a Marketer, I want to evaluate online campaign conversions to guide budgets. | *Which promotion type drives the most online units sold?* | **Online Units Sold by Promotion Type** (Bar Chart) | Online (E-commerce) |
| **2** | As a Marketer, I want to track e-commerce share to evaluate digital expansion. | *What is the digital contribution percentage to total revenue?* | **Digital Contribution %** (DAX KPI Card) | **Cross-Schema (Fact Share)** |
| **3** | As a Marketer, I want to track online growth trends to plan digital spending. | *How does online revenue trend month by month?* | **Online Revenue Trend** (Area Chart Visual) | Online (E-commerce) |
| **4** | As a Marketer, I want to measure campaign ROI to select optimal promotions. | *Which promotion type generates the highest overall revenue?* | **Total Revenue by Promo Type** (Trend Line Chart) | Global (All Channels) |
| **5** | As a Marketer, I want to set shopping cart thresholds for online delivery. | *What is the average online order value?* | **Avg Online Order Value** (KPI Card) | Online (E-commerce) |
| **6** | As a Marketer, I want to compare high-value segments to design VIP experiences. | *How do VIP and Gold customers compare in overall spending?* | **VIP vs Gold Revenue** (Dual Analytical KPI Cards) | **Cross-Schema (Fact-Dim Link)** |
| **7** | As a Marketer, I want to check loyalty tier distributions to segment campaigns. | *What is the revenue distribution by customer loyalty level?* | **Revenue by Loyalty Segment** (Clustered Bar Chart) | Global (All Channels) |
| **8** | As a Marketer, I want to analyze customer demographics to select marketing imagery. | *Which gender segment generates more revenue?* | **Revenue Share by Gender** (Donut Chart Visual) | Global (All Channels) |
| **9** | As a Marketer, I want to target high-value buyers with direct retention emails. | *Who are the top 10 customers by total revenue?* | **Top 10 Customers Ranked** (Horizontal Bar Chart) | Global (All Channels) |
| **10** | As a Marketer, I want to compare channel behavior to target app downloads. | *How does the loyalty level mix differ between in-store & online?* | **Shopper Counts by Loyalty and Channel** (Clustered Column) | **Cross-Schema (Fact Comparison)** |
| **11** | As a Marketer, I want to target seasonal buyers with holiday promotions. | *How does customer loyalty spending fluctuate by month?* | **Month Dropdown Slicer** (Time Filtering Panel) | Global (All Channels) |
| **12** | As a Marketer, I want to target geographic campaigns by regional density. | *What is the geographic distribution of customer spending?* | **Revenue by Customer State** (Map Visual / Bubble Plot) | Global (All Channels) |
| **13** | As a Marketer, I want to track purchasing frequency to adjust email campaigns. | *What is the average number of purchases per customer?* | **Avg Purchases per Customer** (DAX KPI Card) | Global (All Channels) |
| **14** | As a Marketer, I want to optimize checkout options to reduce cart abandonment. | *What is the online sales breakdown by payment method?* | **E-commerce Payment Method Mix** (Donut Chart) | Online (E-commerce) |
| **15** | As a Marketer, I want to isolate loyalty behaviors during campaign drops. | *Can I filter customer demographic metrics by loyalty segment?* | **Loyalty Segment Tile Slicer** (Interactive Filter) | Global (All Channels) |

---

### 🎨 Dashboard Layout & Interactive Features

The dashboard uses a modern, high-contrast, executive blue and gray theme. Interactive filtering propagates cross-filtering across all pages to prevent dead-ends.

#### Page 1: Executive Overview
*   **Target Audience**: Sarah Mitchell (Regional Sales Director).
*   **Core Purpose**: Summarize enterprise health across POS and Online channels in one screen.
*   **Key Visuals**:
    *   **KPI Cards**: Total Revenue, Transaction Count, Average Ticket Size, Digital Contribution %, and MoM Revenue Growth %.
    *   **Time Intelligence Slicer**: Utilizes DAX Calculation Groups to let users dynamically switch the entire page between *Current*, *Year-to-Date (YTD)*, *Month-to-Date (MTD)*, *Month-over-Month (MoM)*, and *Year-over-Year (YoY)* sales calculations.
    *   **POS vs Online Mix**: Stacked bar chart tracking in-store vs online monthly trends to identify digital migration.
    *   **Revenue by Product Department & Region**: Breaks down category-level performance and regional contributions (POS).

#### Page 2: Sales Performance
*   **Target Audience**: Sarah Mitchell (Regional Sales Director).
*   **Core Purpose**: Deeper analysis of sales drivers across products, stores, and regions.
*   **Key Visuals**:
    *   **Revenue by City Treemap**: Automatically sorts and groupings sales performance by city size.
    *   **Revenue by Month per Brand**: Trends brand popularity over time.
    *   **Store In-Store Performance & Registers Tables**: Provides raw performance numbers of brick-and-mortar cashiers and cash registers.

#### Page 3: Customer Analytics
*   **Target Audience**: Ahmed Karim (Marketing & CRM Analyst).
*   **Core Purpose**: Understand demographic characteristics, loyalty distributions, and customer spending habits.
*   **Key Visuals**:
    *   **Top 10 Customers**: Horizontal bar chart identifying high-value accounts, color-coded by loyalty tier.
    *   **Geographic Map**: Bubble map showing spending density based on customer states.
    *   **Revenue by Gender & Loyalty Segment**: Donut and bar charts tracking customer-base demographics.
    *   **Payment Method Share**: Donut chart detailing e-commerce transaction payment choices (Credit Card, PayPal, etc.).

#### Page 4: Promotions & Online Sales
*   **Target Audience**: Ahmed Karim (Marketing & CRM Analyst).
*   **Core Purpose**: Evaluate promotion returns, online delivery structures, and digital channel volume.
*   **Key Visuals**:
    *   **Promo Type Slicer**: Custom tile panel to filter the page by promotion method.
    *   **Online Units Sold & Revenue by Promo Type**: Identifies which discount strategies (e.g. BOGO, percentage discount) convert best for digital shoppers.
    *   **Online Revenue Area Chart**: Trends digital sales over time.

---

## 🚀 Setup & Execution Guide

---

## 🚀 Setup & Execution Guide

### Prerequisites
*   Microsoft SQL Server (Express, Developer, or Enterprise Edition)
*   SQL Server Management Studio (SSMS) or Azure Data Studio
*   Power BI Desktop

### Ingestion & Transformation Steps

1.  **Prepare the Source CSV Files**:
    Ensure the dataset CSV files are saved on your local machine.

2.  **Ingest Bronze Staging Schema**:
    *   Open [bronze_layer.sql](./bronze_layer.sql) in SSMS.
    *   Scroll down to the `bronze.load_bronze` stored procedure definition and **update the paths** in the `BULK INSERT` blocks to point to the location of the CSV files on your system.
    *   Execute the entire script (`F5`). This creates the database `DataWarehouse`, the schema `bronze`, sets up the tables, and runs the stored procedure to load raw source files.
    *   Review the validation counts outputted in the results tab.

3.  **Process Silver Schema transformations**:
    *   Open [silver_layer.sql](./silver_layer.sql) in SSMS.
    *   Execute the entire script (`F5`). This creates the `silver` schema, structures, and runs the cleansing transformation pipeline stored procedure (`silver.load_silver`).

4.  **Process Gold Schema Dimensional Model**:
    *   Open [gold_layer.sql](./gold_layer.sql) in SSMS.
    *   Execute the entire script (`F5`). This creates the conformed dimensions, sets up surrogate keys, creates the POS and Online fact tables, and sets up foreign key relationship constraints.

5.  **Audit the Ingestion Logs**:
    To verify that all layers loaded successfully and check row counts, run the following queries:
    ```sql
    USE DataWarehouse;
    SELECT * FROM bronze.load_log ORDER BY loaded_at DESC;
    SELECT * FROM silver.load_log ORDER BY loaded_at DESC;
    SELECT * FROM gold.load_log ORDER BY loaded_at DESC;
    ```

6.  **Load the Power BI Dashboard**:
    *   Double-click to open [Final Dashboard.pbix](./Final%20Dashboard.pbix) in Power BI Desktop.
    *   If prompted, go to **Home** > **Transform Data** > **Data Source Settings** to update the connection properties to point to your local SQL Server instance database `DataWarehouse`.
    *   Click **Refresh** to import the gold dimensions and fact tables into the dashboard.

---
*Created as part of the 6th Semester Business Intelligence & Data Analytics Course project.*
*Instructor: **Dr. Shaimaa Masry** | Mr. Ahmed El Naggar, Ms. Toka Alsayed, Ms. Gannatuallah Assad.*
