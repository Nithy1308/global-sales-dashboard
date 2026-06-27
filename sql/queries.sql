-- ============================================================
-- Global Sales Performance Dashboard — SQL Queries
-- Database: SQL Server / PostgreSQL compatible
-- ============================================================

-- ─────────────────────────────────────────
-- 1. STAR SCHEMA TABLE DEFINITIONS
-- ─────────────────────────────────────────

CREATE TABLE Dim_Date (
    DateKey     INT PRIMARY KEY,         -- e.g. 20240115
    Date        DATE,
    Day         INT,
    Month       INT,
    MonthName   VARCHAR(20),
    Quarter     VARCHAR(5),
    Year        INT,
    WeekNumber  INT,
    IsWeekend   BIT
);

CREATE TABLE Dim_Product (
    ProductKey  INT PRIMARY KEY IDENTITY,
    ProductName VARCHAR(100),
    Category    VARCHAR(50)
);

CREATE TABLE Dim_Customer (
    CustomerKey  INT PRIMARY KEY IDENTITY,
    CustomerName VARCHAR(100),
    Region       VARCHAR(50),
    Country      VARCHAR(50)
);

CREATE TABLE Dim_SalesRep (
    SalesRepKey  INT PRIMARY KEY IDENTITY,
    SalesRepName VARCHAR(100)
);

CREATE TABLE Fact_Sales (
    SaleID       INT PRIMARY KEY,
    DateKey      INT REFERENCES Dim_Date(DateKey),
    ProductKey   INT REFERENCES Dim_Product(ProductKey),
    CustomerKey  INT REFERENCES Dim_Customer(CustomerKey),
    SalesRepKey  INT REFERENCES Dim_SalesRep(SalesRepKey),
    Quantity     INT,
    UnitPrice    DECIMAL(10,2),
    Discount     DECIMAL(4,2),
    Sales        DECIMAL(12,2),
    COGS         DECIMAL(12,2),
    Profit       DECIMAL(12,2),
    ProfitMargin DECIMAL(6,2)
);

-- ─────────────────────────────────────────
-- 2. KPI QUERIES
-- ─────────────────────────────────────────

-- Total Sales
SELECT
    SUM(Sales)        AS Total_Sales,
    SUM(Profit)       AS Total_Profit,
    SUM(COGS)         AS Total_COGS,
    AVG(ProfitMargin) AS Avg_Profit_Margin,
    COUNT(SaleID)     AS Total_Transactions
FROM Fact_Sales;

-- Sales Growth YoY
SELECT
    d.Year,
    SUM(f.Sales) AS Annual_Sales,
    LAG(SUM(f.Sales)) OVER (ORDER BY d.Year) AS Prev_Year_Sales,
    ROUND(
        (SUM(f.Sales) - LAG(SUM(f.Sales)) OVER (ORDER BY d.Year))
        / LAG(SUM(f.Sales)) OVER (ORDER BY d.Year) * 100, 2
    ) AS Growth_Pct
FROM Fact_Sales f
JOIN Dim_Date d ON f.DateKey = d.DateKey
GROUP BY d.Year
ORDER BY d.Year;

-- Monthly Sales Trend
SELECT
    d.Year,
    d.Month,
    d.MonthName,
    SUM(f.Sales)  AS Monthly_Sales,
    SUM(f.Profit) AS Monthly_Profit
FROM Fact_Sales f
JOIN Dim_Date d ON f.DateKey = d.DateKey
GROUP BY d.Year, d.Month, d.MonthName
ORDER BY d.Year, d.Month;

-- ─────────────────────────────────────────
-- 3. REGION-WISE ANALYSIS
-- ─────────────────────────────────────────

SELECT
    c.Region,
    COUNT(DISTINCT c.CustomerKey) AS Customers,
    SUM(f.Sales)                  AS Total_Sales,
    SUM(f.Profit)                 AS Total_Profit,
    ROUND(SUM(f.Profit)/SUM(f.Sales)*100, 2) AS Margin_Pct,
    ROUND(SUM(f.Sales)*100.0 / SUM(SUM(f.Sales)) OVER (), 2) AS Sales_Share_Pct
FROM Fact_Sales f
JOIN Dim_Customer c ON f.CustomerKey = c.CustomerKey
GROUP BY c.Region
ORDER BY Total_Sales DESC;

-- ─────────────────────────────────────────
-- 4. PRODUCT-WISE ANALYSIS
-- ─────────────────────────────────────────

SELECT
    p.ProductName,
    p.Category,
    SUM(f.Quantity)               AS Units_Sold,
    SUM(f.Sales)                  AS Total_Sales,
    SUM(f.Profit)                 AS Total_Profit,
    ROUND(AVG(f.ProfitMargin), 2) AS Avg_Margin,
    ROUND(SUM(f.Sales)*100.0 / SUM(SUM(f.Sales)) OVER (), 2) AS Revenue_Share_Pct
FROM Fact_Sales f
JOIN Dim_Product p ON f.ProductKey = p.ProductKey
GROUP BY p.ProductName, p.Category
ORDER BY Total_Sales DESC;

-- ─────────────────────────────────────────
-- 5. TOP 10 CUSTOMERS
-- ─────────────────────────────────────────

SELECT TOP 10
    c.CustomerName,
    c.Region,
    c.Country,
    SUM(f.Sales)   AS Total_Sales,
    SUM(f.Profit)  AS Total_Profit,
    COUNT(f.SaleID) AS Order_Count,
    ROUND(AVG(f.Sales), 2) AS Avg_Order_Value
FROM Fact_Sales f
JOIN Dim_Customer c ON f.CustomerKey = c.CustomerKey
GROUP BY c.CustomerName, c.Region, c.Country
ORDER BY Total_Sales DESC;

-- ─────────────────────────────────────────
-- 6. SALES REP PERFORMANCE
-- ─────────────────────────────────────────

SELECT
    sr.SalesRepName,
    COUNT(f.SaleID)               AS Deals_Closed,
    SUM(f.Sales)                  AS Total_Sales,
    SUM(f.Profit)                 AS Total_Profit,
    ROUND(AVG(f.Sales), 2)        AS Avg_Deal_Size,
    ROUND(AVG(f.ProfitMargin), 2) AS Avg_Margin
FROM Fact_Sales f
JOIN Dim_SalesRep sr ON f.SalesRepKey = sr.SalesRepKey
GROUP BY sr.SalesRepName
ORDER BY Total_Sales DESC;

-- ─────────────────────────────────────────
-- 7. QUARTERLY PERFORMANCE
-- ─────────────────────────────────────────

SELECT
    d.Year,
    d.Quarter,
    SUM(f.Sales)  AS Quarterly_Sales,
    SUM(f.Profit) AS Quarterly_Profit,
    ROUND(SUM(f.Profit)/SUM(f.Sales)*100, 2) AS Margin_Pct
FROM Fact_Sales f
JOIN Dim_Date d ON f.DateKey = d.DateKey
GROUP BY d.Year, d.Quarter
ORDER BY d.Year, d.Quarter;

-- ─────────────────────────────────────────
-- 8. DISCOUNT IMPACT ANALYSIS
-- ─────────────────────────────────────────

SELECT
    CASE
        WHEN Discount = 0    THEN 'No Discount'
        WHEN Discount <= 0.05 THEN '5%'
        WHEN Discount <= 0.10 THEN '10%'
        ELSE '15%+'
    END AS Discount_Band,
    COUNT(SaleID)          AS Transactions,
    SUM(Sales)             AS Total_Sales,
    ROUND(AVG(ProfitMargin), 2) AS Avg_Margin
FROM Fact_Sales
GROUP BY
    CASE
        WHEN Discount = 0    THEN 'No Discount'
        WHEN Discount <= 0.05 THEN '5%'
        WHEN Discount <= 0.10 THEN '10%'
        ELSE '15%+'
    END
ORDER BY Avg_Margin DESC;
