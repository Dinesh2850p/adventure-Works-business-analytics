CREATE DATABASE adventureworks;
USE adventureworks;

USE adventureworks;
SHOW tables;

SELECT*
FROM dimcustomer
LIMIT 10;

SELECT*
FROM dimproduct
LIMIT 10;

SELECT*
FROM dimdate
LIMIT 10;

SELECT*
FROM fact_internet_sales_new
LIMIT 10;

USE adventureworks;

SELECT COUNT(*) AS OldSales
FROM factinternetsales_mysql_ready;

SELECT COUNT(*) AS NewSales
FROM fact_internet_sales_new

SELECT*
FROM factinternetsales_mysql_ready

UNION ALL

SELECT*
FROM fact_internet_sales_new
LIMIT 20;

SELECT 
    s.*,
    p.EnglishProductName
FROM factinternetsales_mysql_ready s
LEFT JOIN dimproduct p 
    ON s.ProductKey = p.ProductKey
LIMIT 20;

SELECT 
    s.SalesOrderNumber,
    s.SalesOrderLineNumber,
    s.CustomerKey,
    CONCAT(IFNULL(c.FirstName, ''), ' ', IFNULL(c.MiddleName, ''), ' ', IFNULL(c.LastName, '')) AS CustomerFullName,
    s.ProductKey,
    p.UnitPrice AS Product_UnitPrice
FROM factinternetsales_mysql_ready s
LEFT JOIN dimcustomer c 
    ON s.CustomerKey = c.CustomerKey
LEFT JOIN dimproduct p 
    ON s.ProductKey = p.ProductKey
LIMIT 20;

SELECT 
    OrderDateKey,
    STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d') AS OrderDate,
    
    -- A. Year
    YEAR(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d')) AS Year,
    
    -- B. Monthno
    MONTH(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d')) AS Monthno,
    
    -- C. Monthfullname
    MONTHNAME(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d')) AS Monthfullname,
    
    -- D. Quarter (Q1, Q2, Q3, Q4)
    CONCAT('Q', QUARTER(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d'))) AS Quarter,
    
    -- E. YearMonth (YYYY-MMM)
    DATE_FORMAT(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d'), '%Y-%b') AS YearMonth,
    
    -- F. Weekdayno
    DAYOFWEEK(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d')) AS Weekdayno,
    
    -- G. Weekdayname
    DAYNAME(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d')) AS Weekdayname,
    
    -- H. FinancialMonth (April = Month 1)
    CASE 
        WHEN MONTH(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d')) >= 4 
        THEN MONTH(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d')) - 3
        ELSE MONTH(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d')) + 9
    END AS FinancialMonth,
    
    -- I. Financial Quarter (Apr-Jun = Q1, Jul-Sep = Q2, Oct-Dec = Q3, Jan-Mar = Q4)
    CASE 
        WHEN MONTH(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d')) BETWEEN 4 AND 6 THEN 'Q1'
        WHEN MONTH(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d')) BETWEEN 7 AND 9 THEN 'Q2'
        WHEN MONTH(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d')) BETWEEN 10 AND 12 THEN 'Q3'
        ELSE 'Q4'
    END AS FinancialQuarter

FROM factinternetsales_mysql_ready
LIMIT 20;

SELECT 
    SalesOrderNumber,
    UnitPrice,
    OrderQuantity,
    DiscountAmount,
    ProductStandardCost,
    
    -- Question 4: Sales Amount
    ((UnitPrice * OrderQuantity) - DiscountAmount) AS SalesAmount,
    
    -- Question 5: Production Cost
    (ProductStandardCost * OrderQuantity) AS ProductionCost,
    
    -- Question 6: Profit
    (((UnitPrice * OrderQuantity) - DiscountAmount) - (ProductStandardCost * OrderQuantity)) AS Profit

FROM factinternetsales_mysql_ready
LIMIT 20;

SELECT 
    MONTHNAME(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d')) AS MonthName,
    SUM((UnitPrice * OrderQuantity) - DiscountAmount) AS TotalSales
FROM factinternetsales_mysql_ready
WHERE YEAR(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d')) = 2012
GROUP BY MONTH(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d')), MonthName
ORDER BY MONTH(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d'));

SELECT 
    YEAR(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d')) AS SalesYear,
    SUM((UnitPrice * OrderQuantity) - DiscountAmount) AS TotalSales
FROM factinternetsales_mysql_ready
GROUP BY SalesYear
ORDER BY SalesYear;

SELECT 
    DATE_FORMAT(STR_TO_DATE(CAST(OrderDateKey AS CHAR), '%Y%m%d'), '%Y-%b') AS YearMonth,
    SUM((UnitPrice * OrderQuantity) - DiscountAmount) AS TotalSales,
    SUM(ProductStandardCost * OrderQuantity) AS TotalProductionCost
FROM factinternetsales_mysql_ready
GROUP BY YearMonth
ORDER BY YearMonth;

SELECT 
    p.EnglishProductName,
    SUM(s.OrderQuantity) AS TotalQuantitySold,
    SUM((s.UnitPrice * s.OrderQuantity) - s.DiscountAmount) AS TotalSales
FROM factinternetsales_mysql_ready s
LEFT JOIN dimproduct p 
    ON s.ProductKey = p.ProductKey
GROUP BY p.EnglishProductName
ORDER BY TotalSales DESC
LIMIT 10;

SELECT 
    CONCAT(IFNULL(c.FirstName, ''), ' ', IFNULL(c.LastName, '')) AS CustomerName,
    COUNT(s.SalesOrderNumber) AS TotalOrders,
    SUM((s.UnitPrice * s.OrderQuantity) - s.DiscountAmount) AS TotalSpent
FROM factinternetsales_mysql_ready s
LEFT JOIN dimcustomer c 
    ON s.CustomerKey = c.CustomerKey
GROUP BY c.CustomerKey, CustomerName
ORDER BY TotalSpent DESC
LIMIT 10;

SELECT 
    t.SalesTerritoryRegion,
    t.SalesTerritoryCountry,
    SUM((s.UnitPrice * s.OrderQuantity) - s.DiscountAmount) AS TotalSales
FROM factinternetsales_mysql_ready s
LEFT JOIN dimsalesterritory t 
    ON s.SalesTerritoryKey = t.SalesTerritoryKey
GROUP BY t.SalesTerritoryRegion, t.SalesTerritoryCountry
ORDER BY TotalSales DESC;

SELECT 
    COUNT(DISTINCT SalesOrderNumber) AS TotalOrders,
    SUM(OrderQuantity) AS TotalQuantitySold,
    SUM((UnitPrice * OrderQuantity) - DiscountAmount) AS TotalSalesAmount,
    SUM(ProductStandardCost * OrderQuantity) AS TotalProductionCost,
    SUM(((UnitPrice * OrderQuantity) - DiscountAmount) - (ProductStandardCost * OrderQuantity)) AS TotalProfit
FROM factinternetsales_mysql_ready;