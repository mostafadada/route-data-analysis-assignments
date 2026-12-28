-- SQL Window Functions & CTE Assignment (SQL Server)
-- Database: Northwind (restored from Northwind.bak)
--
-- Order value = UnitPrice * Quantity * (1 - Discount), using the prices saved in
-- [Order Details], because they are the prices at the time of the order.

USE NORTHWND;   -- change this name if you restored the database under another name
GO

-- 1. Rank customers by the total value of their orders (1 = highest)
-- LEFT JOIN keeps the customers who have no orders, with a total of 0.
WITH customer_totals AS (
    SELECT c.CustomerID,
           c.CompanyName,
           CAST(COALESCE(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 0) AS DECIMAL(12, 2)) AS TotalOrderValue
    FROM Customers c
    LEFT JOIN Orders o ON o.CustomerID = c.CustomerID
    LEFT JOIN [Order Details] od ON od.OrderID = o.OrderID
    GROUP BY c.CustomerID, c.CompanyName
)
SELECT CustomerID,
       CompanyName,
       TotalOrderValue,
       RANK() OVER (ORDER BY TotalOrderValue DESC) AS CustomerRank
FROM customer_totals
ORDER BY CustomerRank;
GO

-- 2. Second highest unit price in each category
-- DENSE_RANK gives equal prices the same rank, so rank 2 is always the second price.
WITH ranked_prices AS (
    SELECT c.CategoryName,
           p.ProductName,
           p.UnitPrice,
           DENSE_RANK() OVER (PARTITION BY p.CategoryID ORDER BY p.UnitPrice DESC) AS PriceRank
    FROM Products p
    JOIN Categories c ON c.CategoryID = p.CategoryID
)
SELECT CategoryName, ProductName, UnitPrice
FROM ranked_prices
WHERE PriceRank = 2
ORDER BY CategoryName;
GO

-- 3. Total sales of each employee, with a running total
WITH employee_sales AS (
    SELECT e.EmployeeID,
           CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
           CAST(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS DECIMAL(12, 2)) AS TotalSales
    FROM Employees e
    JOIN Orders o ON o.EmployeeID = e.EmployeeID
    JOIN [Order Details] od ON od.OrderID = o.OrderID
    GROUP BY e.EmployeeID, e.FirstName, e.LastName
)
SELECT EmployeeID,
       EmployeeName,
       TotalSales,
       SUM(TotalSales) OVER (ORDER BY EmployeeID ROWS UNBOUNDED PRECEDING) AS RunningTotal
FROM employee_sales
ORDER BY EmployeeID;
GO

-- 4. Employees whose average order value is higher than the overall average order value
WITH order_values AS (
    SELECT o.OrderID,
           o.EmployeeID,
           SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS OrderValue
    FROM Orders o
    JOIN [Order Details] od ON od.OrderID = o.OrderID
    GROUP BY o.OrderID, o.EmployeeID
)
SELECT e.EmployeeID,
       CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
       CAST(AVG(ov.OrderValue) AS DECIMAL(12, 2)) AS AvgOrderValue
FROM order_values ov
JOIN Employees e ON e.EmployeeID = ov.EmployeeID
GROUP BY e.EmployeeID, e.FirstName, e.LastName
HAVING AVG(ov.OrderValue) > (SELECT AVG(OrderValue) FROM order_values)
ORDER BY AvgOrderValue DESC;
GO

-- 5. Employee who processed the most orders each year
-- RANK shows all employees if there is a tie for first place.
WITH yearly_orders AS (
    SELECT YEAR(OrderDate) AS OrderYear,
           EmployeeID,
           COUNT(*) AS OrderCount
    FROM Orders
    GROUP BY YEAR(OrderDate), EmployeeID
),
ranked_employees AS (
    SELECT OrderYear,
           EmployeeID,
           OrderCount,
           RANK() OVER (PARTITION BY OrderYear ORDER BY OrderCount DESC) AS OrderRank
    FROM yearly_orders
)
SELECT r.OrderYear,
       e.EmployeeID,
       CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
       r.OrderCount
FROM ranked_employees r
JOIN Employees e ON e.EmployeeID = r.EmployeeID
WHERE r.OrderRank = 1
ORDER BY r.OrderYear;
GO

-- 6. Top 3 most expensive products in each category
WITH ranked_products AS (
    SELECT c.CategoryName,
           p.ProductName,
           p.UnitPrice,
           DENSE_RANK() OVER (PARTITION BY p.CategoryID ORDER BY p.UnitPrice DESC) AS PriceRank
    FROM Products p
    JOIN Categories c ON c.CategoryID = p.CategoryID
)
SELECT CategoryName, ProductName, UnitPrice, PriceRank
FROM ranked_products
WHERE PriceRank <= 3
ORDER BY CategoryName, PriceRank;
GO

-- 7. Rank products by total sales inside each category (1 = highest-selling)
WITH product_sales AS (
    SELECT c.CategoryName,
           p.ProductID,
           p.ProductName,
           CAST(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS DECIMAL(12, 2)) AS TotalSales
    FROM Products p
    JOIN Categories c ON c.CategoryID = p.CategoryID
    JOIN [Order Details] od ON od.ProductID = p.ProductID
    GROUP BY c.CategoryName, p.ProductID, p.ProductName
)
SELECT CategoryName,
       ProductName,
       TotalSales,
       RANK() OVER (PARTITION BY CategoryName ORDER BY TotalSales DESC) AS SalesRank
FROM product_sales
ORDER BY CategoryName, SalesRank;
GO

-- 8. Highest-value order handled by each employee
WITH order_values AS (
    SELECT o.OrderID,
           o.EmployeeID,
           o.CustomerID,
           o.OrderDate,
           CAST(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS DECIMAL(12, 2)) AS OrderValue
    FROM Orders o
    JOIN [Order Details] od ON od.OrderID = o.OrderID
    GROUP BY o.OrderID, o.EmployeeID, o.CustomerID, o.OrderDate
),
ranked_orders AS (
    SELECT OrderID,
           EmployeeID,
           CustomerID,
           OrderDate,
           OrderValue,
           RANK() OVER (PARTITION BY EmployeeID ORDER BY OrderValue DESC) AS OrderRank
    FROM order_values
)
SELECT e.EmployeeID,
       CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
       r.OrderID,
       r.CustomerID,
       r.OrderDate,
       r.OrderValue
FROM ranked_orders r
JOIN Employees e ON e.EmployeeID = r.EmployeeID
WHERE r.OrderRank = 1
ORDER BY e.EmployeeID;
GO

-- 9. Total sales per category and its percentage of all sales
WITH category_sales AS (
    SELECT c.CategoryName,
           CAST(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS DECIMAL(12, 2)) AS TotalSales
    FROM Categories c
    JOIN Products p ON p.CategoryID = c.CategoryID
    JOIN [Order Details] od ON od.ProductID = p.ProductID
    GROUP BY c.CategoryName
)
SELECT CategoryName,
       TotalSales,
       CAST(TotalSales * 100.0 / SUM(TotalSales) OVER () AS DECIMAL(5, 2)) AS SalesPercentage
FROM category_sales
ORDER BY TotalSales DESC;
GO

-- 10. Customers whose total order value is above the average customer total
-- The average is for the customers who placed at least one order.
WITH customer_totals AS (
    SELECT c.CustomerID,
           c.CompanyName,
           CAST(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS DECIMAL(12, 2)) AS TotalOrderValue
    FROM Customers c
    JOIN Orders o ON o.CustomerID = c.CustomerID
    JOIN [Order Details] od ON od.OrderID = o.OrderID
    GROUP BY c.CustomerID, c.CompanyName
)
SELECT CustomerID, CompanyName, TotalOrderValue
FROM customer_totals
WHERE TotalOrderValue > (SELECT AVG(TotalOrderValue) FROM customer_totals)
ORDER BY TotalOrderValue DESC;
GO

-- 11. Products that have never been ordered
SELECT p.ProductID, p.ProductName
FROM Products p
WHERE NOT EXISTS (
    SELECT 1
    FROM [Order Details] od
    WHERE od.ProductID = p.ProductID
);
GO

-- 12. Total sales of each employee per year
SELECT e.EmployeeID,
       CONCAT(e.FirstName, ' ', e.LastName) AS EmployeeName,
       YEAR(o.OrderDate) AS OrderYear,
       CAST(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS DECIMAL(12, 2)) AS TotalSales
FROM Employees e
JOIN Orders o ON o.EmployeeID = e.EmployeeID
JOIN [Order Details] od ON od.OrderID = o.OrderID
GROUP BY e.EmployeeID, e.FirstName, e.LastName, YEAR(o.OrderDate)
ORDER BY e.EmployeeID, OrderYear;
GO
