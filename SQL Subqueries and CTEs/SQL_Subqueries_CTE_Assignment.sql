-- SQL Subqueries & CTE Assignment (MySQL 8.0)

-- ==================================================
-- Database Creation
-- ==================================================

CREATE DATABASE subqueries_cte;
USE subqueries_cte;

CREATE TABLE company (
    company_id   INT         PRIMARY KEY,
    company_name VARCHAR(50) NOT NULL
);

CREATE TABLE items (
    item_id    INT            PRIMARY KEY,
    item_name  VARCHAR(100)   NOT NULL,
    price      DECIMAL(10, 2) NOT NULL,
    company_id INT            NOT NULL,
    FOREIGN KEY (company_id) REFERENCES company (company_id)
);

CREATE TABLE departments_new (
    dept_code   INT            PRIMARY KEY,
    dept_name   VARCHAR(50)    NOT NULL,
    dept_budget DECIMAL(12, 2) NOT NULL
);

CREATE TABLE employees_new (
    emp_id    INT         PRIMARY KEY,
    emp_fname VARCHAR(50) NOT NULL,
    emp_lname VARCHAR(50) NOT NULL,
    emp_dept  INT         NOT NULL,
    FOREIGN KEY (emp_dept) REFERENCES departments_new (dept_code)
);

-- ==================================================
-- Data Insertion
-- ==================================================

INSERT INTO company (company_id, company_name) VALUES
(21, 'TechZone'),
(22, 'MegaSoft'),
(23, 'NextGen'),
(24, 'ElectroMax'),
(25, 'VisionTech');

INSERT INTO items (item_id, item_name, price, company_id) VALUES
(201, 'Smart Monitor', 4200, 21),
(202, 'Wireless Keyboard', 650, 22),
(203, 'External SSD', 1800, 23),
(204, 'Bluetooth Speaker', 900, 24),
(205, 'Gaming Mouse', 550, 22),
(206, 'Laser Printer', 3500, 25),
(207, 'Webcam HD', 1200, 21),
(208, 'Noise Cancelling Headset', 2300, 24);

INSERT INTO departments_new (dept_code, dept_name, dept_budget) VALUES
(71, 'IT', 80000),
(72, 'Finance', 50000),
(73, 'HR', 60000),
(74, 'R&D', 90000),
(75, 'Quality', 70000);

INSERT INTO employees_new (emp_id, emp_fname, emp_lname, emp_dept) VALUES
(9001, 'Ali', 'Mahmoud', 71),
(9002, 'Nour', 'Hassan', 73),
(9003, 'Khaled', 'Mostafa', 71),
(9004, 'Mariam', 'Saad', 72),
(9005, 'Youssef', 'Adel', 74),
(9006, 'Salma', 'Fathy', 73),
(9007, 'Omar', 'Tarek', 75),
(9008, 'Lina', 'Samir', 72);

-- ==================================================
-- Part 1: Subqueries
-- ==================================================

-- 1. Average price of each company's products (subquery in SELECT)
SELECT c.company_name,
       (SELECT ROUND(AVG(i.price), 2)
        FROM items i
        WHERE i.company_id = c.company_id) AS average_price
FROM company c;

-- 2. Companies whose average price is greater than the overall average (subquery in HAVING)
SELECT c.company_name,
       ROUND(AVG(i.price), 2) AS average_price
FROM company c
JOIN items i ON i.company_id = c.company_id
GROUP BY c.company_id, c.company_name
HAVING AVG(i.price) > (SELECT AVG(price) FROM items);

-- 3. Items whose price is greater than the average price of all items (subquery in WHERE)
SELECT item_id, item_name, price, company_id
FROM items
WHERE price > (SELECT AVG(price) FROM items);

-- 4. Employees in departments whose budget is greater than the average budget
SELECT emp_id, emp_fname, emp_lname, emp_dept AS dept_code
FROM employees_new
WHERE emp_dept IN (
    SELECT dept_code
    FROM departments_new
    WHERE dept_budget > (SELECT AVG(dept_budget) FROM departments_new)
);

-- 5. Departments with more employees than the average per department (subquery in FROM)
-- LEFT JOIN: a department with no employees would count as 0 in the average.
SELECT d.dept_code, d.dept_name
FROM departments_new d
JOIN employees_new e ON e.emp_dept = d.dept_code
GROUP BY d.dept_code, d.dept_name
HAVING COUNT(e.emp_id) > (
    SELECT AVG(emp_count)
    FROM (
        SELECT COUNT(e2.emp_id) AS emp_count
        FROM departments_new d2
        LEFT JOIN employees_new e2 ON e2.emp_dept = d2.dept_code
        GROUP BY d2.dept_code
    ) AS dept_counts
);

-- 6. Items cheaper than the average price of their own company (correlated subquery)
SELECT i.item_id, i.item_name, i.price, i.company_id
FROM items i
WHERE i.price < (
    SELECT AVG(i2.price)
    FROM items i2
    WHERE i2.company_id = i.company_id
);

-- 7. Departments with only one employee (subquery in FROM)
SELECT d.dept_code, d.dept_name, ec.employee_count
FROM departments_new d
JOIN (
    SELECT emp_dept, COUNT(*) AS employee_count
    FROM employees_new
    GROUP BY emp_dept
) AS ec ON ec.emp_dept = d.dept_code
WHERE ec.employee_count = 1;

-- 8. Companies whose average price equals the minimum average among all companies
SELECT c.company_name,
       ROUND(AVG(i.price), 2) AS average_price
FROM company c
JOIN items i ON i.company_id = c.company_id
GROUP BY c.company_id, c.company_name
HAVING AVG(i.price) = (
    SELECT MIN(avg_price)
    FROM (
        SELECT AVG(price) AS avg_price
        FROM items
        GROUP BY company_id
    ) AS company_averages
);

-- 9. Employees whose department budget is less than the average budget
SELECT emp_id, emp_fname, emp_lname, emp_dept AS dept_code
FROM employees_new
WHERE emp_dept IN (
    SELECT dept_code
    FROM departments_new
    WHERE dept_budget < (SELECT AVG(dept_budget) FROM departments_new)
);

-- ==================================================
-- Part 2: CTEs
-- ==================================================

-- Q1. Items whose price is greater than the average item price
WITH avg_item_price AS (
    SELECT AVG(price) AS avg_price
    FROM items
)
SELECT i.item_id, i.item_name, i.price, i.company_id
FROM items i
CROSS JOIN avg_item_price a
WHERE i.price > a.avg_price;

-- Q2. Number of items per company
WITH items_per_company AS (
    SELECT company_id, COUNT(*) AS item_count
    FROM items
    GROUP BY company_id
)
SELECT c.company_name, ic.item_count
FROM company c
JOIN items_per_company ic ON ic.company_id = c.company_id;

-- Q3. Companies whose average price is greater than 2000
WITH company_avg AS (
    SELECT company_id, AVG(price) AS avg_price
    FROM items
    GROUP BY company_id
)
SELECT c.company_name, ROUND(ca.avg_price, 2) AS average_price
FROM company c
JOIN company_avg ca ON ca.company_id = c.company_id
WHERE ca.avg_price > 2000;

-- Q4. Employee full name and department name
WITH employee_departments AS (
    SELECT CONCAT(e.emp_fname, ' ', e.emp_lname) AS full_name,
           d.dept_name
    FROM employees_new e
    JOIN departments_new d ON d.dept_code = e.emp_dept
)
SELECT full_name, dept_name
FROM employee_departments;

-- Q5. Departments whose budget is greater than the average budget
WITH avg_budget AS (
    SELECT AVG(dept_budget) AS avg_dept_budget
    FROM departments_new
)
SELECT d.dept_code, d.dept_name, d.dept_budget
FROM departments_new d
CROSS JOIN avg_budget a
WHERE d.dept_budget > a.avg_dept_budget;

-- Q6. Departments with more than one employee
WITH employees_per_department AS (
    SELECT emp_dept, COUNT(*) AS employee_count
    FROM employees_new
    GROUP BY emp_dept
)
SELECT d.dept_code, d.dept_name, ed.employee_count
FROM departments_new d
JOIN employees_per_department ed ON ed.emp_dept = d.dept_code
WHERE ed.employee_count > 1;

-- Q7. Companies whose average price is below the overall average (two CTEs)
WITH overall_avg AS (
    SELECT AVG(price) AS avg_price
    FROM items
),
company_avg AS (
    SELECT company_id, AVG(price) AS avg_price
    FROM items
    GROUP BY company_id
)
SELECT c.company_name, ROUND(ca.avg_price, 2) AS average_price
FROM company c
JOIN company_avg ca ON ca.company_id = c.company_id
CROSS JOIN overall_avg o
WHERE ca.avg_price < o.avg_price;
