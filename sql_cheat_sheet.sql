-- =====================================================================
-- SQL CHEAT SHEET (MySQL 8.0+)
-- Ordered roughly from most to least used in everyday work.
-- Sample tables: customers, orders, order_items, products,
--                categories, employees, departments
-- Read and copy single statements. Do not run the whole file at once.
-- =====================================================================


-- =====================================================================
-- 1. SELECT BASICS
-- =====================================================================

-- Get every column and row from a table.
SELECT *
FROM customers;

-- Get only the columns you need (faster and clearer than *).
SELECT
    first_name,
    last_name,
    email
FROM customers;

-- Rename columns in the output with aliases.
SELECT
    first_name AS given_name,
    last_name AS family_name
FROM customers;

-- Use a short table alias to qualify columns.
SELECT
    c.id,
    c.email
FROM customers AS c;

-- Remove duplicate values.
SELECT DISTINCT country
FROM customers;

-- Remove duplicate combinations of columns.
SELECT DISTINCT
    country,
    city
FROM customers;

-- Peek at the first few rows of a table.
SELECT *
FROM customers
LIMIT 10;

-- Calculate a new column from existing ones.
SELECT
    order_id,
    product_id,
    quantity * unit_price AS line_total
FROM order_items;

-- Add a constant column to the results.
SELECT
    email,
    'newsletter' AS source
FROM customers;

-- Evaluate an expression without any table.
SELECT 2 + 3 * 4 AS result;


-- =====================================================================
-- 2. FILTERING WITH WHERE
-- =====================================================================

-- Filter rows by an exact value.
SELECT *
FROM customers
WHERE country = 'Canada';

-- Find a single row by its primary key.
SELECT *
FROM customers
WHERE id = 42;

-- Exclude a value (<> and != both work).
SELECT *
FROM orders
WHERE status <> 'cancelled';

-- Compare numbers.
SELECT *
FROM products
WHERE price > 100;

-- Include the boundary value.
SELECT *
FROM products
WHERE stock <= 5;

-- Require every condition to be true.
SELECT *
FROM orders
WHERE status = 'paid'
  AND total > 50;

-- Require at least one condition to be true.
SELECT *
FROM customers
WHERE country = 'Canada'
   OR country = 'Mexico';

-- Use parentheses because AND binds tighter than OR.
SELECT *
FROM orders
WHERE (status = 'paid' OR status = 'shipped')
  AND total > 100;

-- Negate a condition.
SELECT *
FROM customers
WHERE NOT (country = 'Canada');

-- Match any value in a list.
SELECT *
FROM customers
WHERE country IN ('Canada', 'Mexico', 'Brazil');

-- Exclude a list of values.
SELECT *
FROM orders
WHERE status NOT IN ('cancelled', 'refunded');

-- Match an inclusive range.
SELECT *
FROM products
WHERE price BETWEEN 10 AND 50;

-- Match values outside a range.
SELECT *
FROM products
WHERE price NOT BETWEEN 10 AND 50;

-- Find text that starts with a prefix (can use an index).
SELECT *
FROM customers
WHERE last_name LIKE 'Sm%';

-- Find text that contains a substring (usually a full scan).
SELECT *
FROM products
WHERE name LIKE '%phone%';

-- Match exactly one unknown character with an underscore.
SELECT *
FROM products
WHERE sku LIKE 'AB_100';

-- Exclude a text pattern.
SELECT *
FROM customers
WHERE email NOT LIKE '%@example.com';

-- Find missing values (never use = NULL).
SELECT *
FROM customers
WHERE city IS NULL;

-- Find values that are present.
SELECT *
FROM customers
WHERE city IS NOT NULL;

-- Filter a whole day safely, even with times stored.
SELECT *
FROM orders
WHERE created_at >= '2026-01-15'
  AND created_at < '2026-01-16';


-- =====================================================================
-- 3. SORTING AND PAGING
-- =====================================================================

-- Sort ascending (the default).
SELECT *
FROM products
ORDER BY price;

-- Sort descending.
SELECT *
FROM products
ORDER BY price DESC;

-- Sort by several columns in priority order.
SELECT *
FROM customers
ORDER BY
    country ASC,
    last_name ASC,
    first_name ASC;

-- Get the top 5 largest orders.
SELECT *
FROM orders
ORDER BY total DESC
LIMIT 5;

-- Page 3 of results, 20 per page.
SELECT *
FROM products
ORDER BY id
LIMIT 20 OFFSET 40;

-- Faster paging: continue after the last id you saw.
SELECT *
FROM products
WHERE id > 1000
ORDER BY id
LIMIT 20;

-- Put NULL values last when sorting.
SELECT *
FROM customers
ORDER BY
    city IS NULL,
    city;

-- Use a custom sort order.
SELECT *
FROM orders
ORDER BY FIELD(status, 'pending', 'paid', 'shipped');

-- Pick random rows (slow on large tables).
SELECT *
FROM products
ORDER BY RAND()
LIMIT 3;


-- =====================================================================
-- 4. JOINS
-- =====================================================================

-- Return only rows that match in both tables.
SELECT
    o.id,
    c.email,
    o.total
FROM orders AS o
INNER JOIN customers AS c
    ON c.id = o.customer_id;

-- Keep all customers, even those with no orders.
SELECT
    c.email,
    o.id AS order_id
FROM customers AS c
LEFT JOIN orders AS o
    ON o.customer_id = c.id;

-- Find rows with no match (customers who never ordered).
SELECT c.*
FROM customers AS c
LEFT JOIN orders AS o
    ON o.customer_id = c.id
WHERE o.id IS NULL;

-- Filter the joined table in ON to keep unmatched left rows.
SELECT
    c.email,
    o.total
FROM customers AS c
LEFT JOIN orders AS o
    ON o.customer_id = c.id
   AND o.status = 'paid';

-- Keep all rows from the right-hand table.
SELECT
    c.email,
    o.id
FROM customers AS c
RIGHT JOIN orders AS o
    ON o.customer_id = c.id;

-- Join three or more tables.
SELECT
    o.id,
    p.name,
    oi.quantity
FROM orders AS o
JOIN order_items AS oi
    ON oi.order_id = o.id
JOIN products AS p
    ON p.id = oi.product_id;

-- Shorthand when both tables share the column name.
SELECT
    order_id,
    oi.quantity,
    s.shipped_at
FROM order_items AS oi
JOIN shipments AS s
    USING (order_id);

-- Join a table to itself (employees and their managers).
SELECT
    e.name AS employee,
    m.name AS manager
FROM employees AS e
LEFT JOIN employees AS m
    ON m.id = e.manager_id;

-- Make every combination of two tables.
SELECT
    c.name AS category,
    d.name AS department
FROM categories AS c
CROSS JOIN departments AS d;

-- Emulate a FULL OUTER JOIN, which MySQL lacks.
SELECT
    c.id AS customer_id,
    o.id AS order_id
FROM customers AS c
LEFT JOIN orders AS o
    ON o.customer_id = c.id
UNION ALL
SELECT
    c.id,
    o.id
FROM customers AS c
RIGHT JOIN orders AS o
    ON o.customer_id = c.id
WHERE c.id IS NULL;


-- =====================================================================
-- 5. AGGREGATES AND GROUPING
-- =====================================================================

-- Count all rows.
SELECT COUNT(*) AS total_rows
FROM orders;

-- Count non-NULL values in a column.
SELECT COUNT(city) AS with_city
FROM customers;

-- Count unique values.
SELECT COUNT(DISTINCT customer_id) AS buyers
FROM orders;

-- Add up a column.
SELECT SUM(total) AS revenue
FROM orders;

-- Find the average.
SELECT AVG(total) AS average_order
FROM orders;

-- Find the smallest and largest values.
SELECT
    MIN(price) AS cheapest,
    MAX(price) AS priciest
FROM products;

-- Count rows per group.
SELECT
    status,
    COUNT(*) AS order_count
FROM orders
GROUP BY status;

-- Total per group, biggest first.
SELECT
    customer_id,
    SUM(total) AS spent
FROM orders
GROUP BY customer_id
ORDER BY spent DESC;

-- Group by more than one column.
SELECT
    country,
    city,
    COUNT(*) AS customers
FROM customers
GROUP BY
    country,
    city;

-- Filter groups after aggregating.
SELECT
    customer_id,
    COUNT(*) AS orders
FROM orders
GROUP BY customer_id
HAVING COUNT(*) > 3;

-- Filter rows first with WHERE, then groups with HAVING.
SELECT
    customer_id,
    SUM(total) AS spent
FROM orders
WHERE status = 'paid'
GROUP BY customer_id
HAVING SUM(total) >= 500;

-- Find duplicate values.
SELECT
    email,
    COUNT(*) AS copies
FROM customers
GROUP BY email
HAVING COUNT(*) > 1;

-- Count conditionally to build a pivot.
SELECT
    customer_id,
    SUM(status = 'paid') AS paid,
    SUM(status = 'cancelled') AS cancelled
FROM orders
GROUP BY customer_id;

-- Add subtotal and grand total rows.
SELECT
    country,
    city,
    COUNT(*) AS customers
FROM customers
GROUP BY
    country,
    city WITH ROLLUP;

-- Combine a group's values into one string.
SELECT
    category_id,
    GROUP_CONCAT(name ORDER BY name SEPARATOR ', ') AS items
FROM products
GROUP BY category_id;


-- =====================================================================
-- 6. INSERTING DATA
-- =====================================================================

-- Add one row, naming the columns.
INSERT INTO customers (first_name, last_name, email)
VALUES ('Ada', 'Lovelace', 'ada@example.com');

-- Add several rows in one statement.
INSERT INTO categories (name)
VALUES
    ('Books'),
    ('Games'),
    ('Music');

-- Copy query results into an existing table.
INSERT INTO archived_orders (id, customer_id, total)
SELECT
    id,
    customer_id,
    total
FROM orders
WHERE created_at < '2025-01-01';

-- Get the auto-generated id of your last insert.
SELECT LAST_INSERT_ID();

-- Insert, or update if a unique key already exists (8.0.19+).
INSERT INTO products (sku, name, stock)
VALUES ('AB1100', 'Desk Lamp', 10) AS new
ON DUPLICATE KEY UPDATE
    stock = products.stock + new.stock;

-- Skip rows that collide (also hides some other errors).
INSERT IGNORE INTO categories (name)
VALUES ('Books');

-- Delete and reinsert on a key collision (use with care).
REPLACE INTO categories (id, name)
VALUES (1, 'Books');


-- =====================================================================
-- 7. UPDATING DATA
-- Tip: run a SELECT with the same WHERE before UPDATE or DELETE.
-- =====================================================================

-- Change one column in one row.
UPDATE customers
SET email = 'new@example.com'
WHERE id = 42;

-- Change several columns at once.
UPDATE customers
SET
    city = 'Toronto',
    country = 'Canada'
WHERE id = 42;

-- Update using the current value (raise prices 5%).
UPDATE products
SET price = price * 1.05
WHERE category_id = 3;

-- Update using data from another table.
UPDATE products AS p
JOIN categories AS c
    ON c.id = p.category_id
SET p.price = p.price * 0.90
WHERE c.name = 'Books';

-- Set different values per row in one statement.
UPDATE products
SET price = CASE id
    WHEN 1 THEN 9.99
    WHEN 2 THEN 19.99
    ELSE price
END
WHERE id IN (1, 2);

-- Clear a value.
UPDATE customers
SET city = NULL
WHERE id = 42;

-- Update in small batches to limit locking.
UPDATE orders
SET status = 'archived'
WHERE created_at < '2024-01-01'
  AND status = 'shipped'
LIMIT 1000;


-- =====================================================================
-- 8. DELETING DATA
-- =====================================================================

-- Delete one row.
DELETE FROM customers
WHERE id = 42;

-- Delete all rows matching a condition.
DELETE FROM orders
WHERE status = 'cancelled'
  AND created_at < '2025-01-01';

-- Delete using a join (only rows from alias o).
DELETE o
FROM orders AS o
JOIN customers AS c
    ON c.id = o.customer_id
WHERE c.status = 'closed';

-- Delete rows that have no parent.
DELETE oi
FROM order_items AS oi
LEFT JOIN orders AS o
    ON o.id = oi.order_id
WHERE o.id IS NULL;

-- Delete duplicates, keeping the lowest id.
DELETE c1
FROM customers AS c1
JOIN customers AS c2
    ON c1.email = c2.email
   AND c1.id > c2.id;

-- Empty a table fast and reset AUTO_INCREMENT (no rollback).
TRUNCATE TABLE staging_imports;


-- =====================================================================
-- 9. SUBQUERIES
-- =====================================================================

-- Compare each row to a single calculated value.
SELECT *
FROM products
WHERE price > (
    SELECT AVG(price)
    FROM products
);

-- Filter by a list produced by another query.
SELECT *
FROM customers
WHERE id IN (
    SELECT customer_id
    FROM orders
    WHERE total > 500
);

-- Check that at least one related row exists.
SELECT *
FROM customers AS c
WHERE EXISTS (
    SELECT 1
    FROM orders AS o
    WHERE o.customer_id = c.id
);

-- Check that no related row exists (safe with NULLs).
SELECT *
FROM products AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM order_items AS oi
    WHERE oi.product_id = p.id
);

-- Put a subquery in the column list.
SELECT
    c.email,
    (
        SELECT COUNT(*)
        FROM orders AS o
        WHERE o.customer_id = c.id
    ) AS order_count
FROM customers AS c;

-- Query the result of another query (derived table).
SELECT AVG(t.spent) AS average_spend
FROM (
    SELECT
        customer_id,
        SUM(total) AS spent
    FROM orders
    GROUP BY customer_id
) AS t;

-- Find the top earner in each department.
SELECT *
FROM employees AS e
WHERE e.salary = (
    SELECT MAX(salary)
    FROM employees
    WHERE department_id = e.department_id
);

-- Find the second highest salary.
SELECT MAX(salary) AS second_highest
FROM employees
WHERE salary < (
    SELECT MAX(salary)
    FROM employees
);

-- Greater than every value in a list.
SELECT *
FROM products
WHERE price > ALL (
    SELECT price
    FROM products
    WHERE category_id = 2
);

-- Greater than at least one value in a list.
SELECT *
FROM products
WHERE price > ANY (
    SELECT price
    FROM products
    WHERE category_id = 2
);

-- Let a subquery refer to earlier tables with LATERAL (8.0.14+).
SELECT
    c.email,
    recent.total
FROM customers AS c
JOIN LATERAL (
    SELECT total
    FROM orders
    WHERE customer_id = c.id
    ORDER BY created_at DESC
    LIMIT 1
) AS recent ON TRUE;


-- =====================================================================
-- 10. CONDITIONALS AND NULL HANDLING
-- =====================================================================

-- Label rows with if/else logic.
SELECT
    name,
    CASE
        WHEN price < 20 THEN 'budget'
        WHEN price < 100 THEN 'mid'
        ELSE 'premium'
    END AS tier
FROM products;

-- Map exact values to labels.
SELECT
    id,
    CASE status
        WHEN 'paid' THEN 'Done'
        WHEN 'pending' THEN 'Waiting'
        ELSE 'Other'
    END AS label
FROM orders;

-- Two-way condition.
SELECT
    name,
    IF(stock > 0, 'in stock', 'sold out') AS availability
FROM products;

-- Use the first non-NULL value.
SELECT COALESCE(city, country, 'unknown') AS location
FROM customers;

-- Replace NULL with a default.
SELECT IFNULL(city, 'n/a') AS city
FROM customers;

-- Return NULL to avoid dividing by zero.
SELECT total / NULLIF(item_count, 0) AS average_item
FROM order_summaries;

-- Compare two values, treating NULL as equal to NULL.
SELECT *
FROM customers
WHERE city <=> NULL;


-- =====================================================================
-- 11. STRING FUNCTIONS
-- =====================================================================

-- Join strings together.
SELECT CONCAT(first_name, ' ', last_name) AS full_name
FROM customers;

-- Join with a separator, skipping NULLs.
SELECT CONCAT_WS(', ', city, country) AS place
FROM customers;

-- Change letter case.
SELECT
    UPPER(last_name) AS shouting,
    LOWER(email) AS normalized
FROM customers;

-- Remove surrounding spaces.
SELECT TRIM(name) AS clean_name
FROM products;

-- Remove specific leading characters.
SELECT TRIM(LEADING '0' FROM sku) AS short_sku
FROM products;

-- Count characters (LENGTH counts bytes instead).
SELECT CHAR_LENGTH(name) AS characters
FROM products;

-- Extract part of a string (positions start at 1).
SELECT SUBSTRING(sku, 1, 3) AS prefix
FROM products;

-- Take characters from either end.
SELECT
    LEFT(sku, 2) AS head,
    RIGHT(sku, 4) AS tail
FROM products;

-- Get the domain from an email address.
SELECT SUBSTRING_INDEX(email, '@', -1) AS domain
FROM customers;

-- Find where text appears (0 means not found).
SELECT LOCATE('@', email) AS at_position
FROM customers;

-- Replace every occurrence of some text.
SELECT REPLACE(name, 'Colour', 'Color') AS fixed
FROM products;

-- Pad a number with leading zeros.
SELECT LPAD(id, 6, '0') AS invoice_number
FROM orders;

-- Format a number with commas and 2 decimals.
SELECT FORMAT(total, 2) AS pretty_total
FROM orders;

-- Match a regular expression.
SELECT *
FROM customers
WHERE email REGEXP '^[a-z]+[.][a-z]+@';

-- Rewrite text with a regular expression (8.0+).
SELECT REGEXP_REPLACE(name, ' +', ' ') AS single_spaced
FROM products;


-- =====================================================================
-- 12. NUMERIC FUNCTIONS
-- =====================================================================

-- Round to a number of decimal places.
SELECT ROUND(price, 1) AS rounded
FROM products;

-- Round up or down to a whole number.
SELECT
    CEIL(price) AS up,
    FLOOR(price) AS down
FROM products;

-- Cut off decimals without rounding.
SELECT TRUNCATE(price, 1) AS cut
FROM products;

-- Get the remainder (find even ids).
SELECT *
FROM orders
WHERE MOD(id, 2) = 0;

-- Get the absolute value.
SELECT ABS(stock - 100) AS distance
FROM products;

-- Raise to a power and take a square root.
SELECT
    POW(2, 10) AS kilo,
    SQRT(144) AS root;

-- Pick the largest or smallest value within a row.
SELECT
    GREATEST(price, 5) AS at_least_five,
    LEAST(price, 500) AS at_most_500
FROM products;


-- =====================================================================
-- 13. DATES AND TIMES
-- =====================================================================

-- Get the current date and time.
SELECT
    NOW() AS date_time,
    CURDATE() AS today,
    CURTIME() AS time_now;

-- Find rows from the last 7 days.
SELECT *
FROM orders
WHERE created_at >= NOW() - INTERVAL 7 DAY;

-- Find rows from the current month.
SELECT *
FROM orders
WHERE created_at >= DATE_FORMAT(CURDATE(), '%Y-%m-01');

-- Add or subtract time.
SELECT
    DATE_ADD(CURDATE(), INTERVAL 1 MONTH) AS next_month,
    DATE_SUB(CURDATE(), INTERVAL 1 YEAR) AS last_year;

-- Count days between two dates.
SELECT DATEDIFF(CURDATE(), created_at) AS age_in_days
FROM orders;

-- Difference in any unit.
SELECT TIMESTAMPDIFF(YEAR, hired_on, CURDATE()) AS years_employed
FROM employees;

-- Extract parts of a date.
SELECT
    YEAR(created_at) AS y,
    MONTH(created_at) AS m,
    DAY(created_at) AS d
FROM orders;

-- Get the weekday name.
SELECT DAYNAME(created_at) AS weekday
FROM orders;

-- Format a date for display.
SELECT DATE_FORMAT(created_at, '%M %e, %Y') AS pretty_date
FROM orders;

-- Parse text into a date.
SELECT STR_TO_DATE('12/22/2026', '%m/%d/%Y') AS parsed;

-- Strip the time from a datetime.
SELECT DATE(created_at) AS order_date
FROM orders;

-- Get the last day of the month.
SELECT LAST_DAY(CURDATE()) AS month_end;

-- Total sales by month.
SELECT
    DATE_FORMAT(created_at, '%Y-%m') AS month,
    SUM(total) AS revenue
FROM orders
GROUP BY month
ORDER BY month;

-- Convert between time zones using fixed offsets.
SELECT CONVERT_TZ(created_at, '+00:00', '-05:00') AS eastern_standard
FROM orders;

-- Convert to and from Unix timestamps.
SELECT
    UNIX_TIMESTAMP() AS seconds,
    FROM_UNIXTIME(1750000000) AS moment;


-- =====================================================================
-- 14. SET OPERATIONS
-- =====================================================================

-- Stack results and remove duplicates.
SELECT city
FROM customers
UNION
SELECT city
FROM suppliers;

-- Stack results and keep duplicates (faster).
SELECT email
FROM customers
UNION ALL
SELECT email
FROM newsletter_signups;

-- Rows found in both results (8.0.31+).
SELECT email
FROM customers
INTERSECT
SELECT email
FROM newsletter_signups;

-- Rows in the first result but not the second (8.0.31+).
SELECT email
FROM customers
EXCEPT
SELECT email
FROM newsletter_signups;


-- =====================================================================
-- 15. CREATING TABLES
-- =====================================================================

-- Create a new database.
CREATE DATABASE IF NOT EXISTS shop
    CHARACTER SET utf8mb4;

-- Choose which database to work in.
USE shop;

-- Create a table with a primary key.
CREATE TABLE departments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

-- Create a table with defaults and a timestamp.
CREATE TABLE IF NOT EXISTS customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    city VARCHAR(100),
    country VARCHAR(100),
    status VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Link tables with a foreign key.
CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    total DECIMAL(10,2) NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'pending',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id)
        REFERENCES customers (id)
);

-- Use a composite key and cascade deletes.
CREATE TABLE order_items (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id)
        REFERENCES orders (id)
        ON DELETE CASCADE
);

-- Validate values with CHECK constraints (8.0.16+).
CREATE TABLE coupons (
    code VARCHAR(20) PRIMARY KEY,
    percent_off INT NOT NULL,
    CHECK (percent_off BETWEEN 1 AND 90)
);

-- Restrict a column to a fixed list.
CREATE TABLE tickets (
    id INT AUTO_INCREMENT PRIMARY KEY,
    priority ENUM('low', 'medium', 'high') DEFAULT 'low'
);

-- Compute a column automatically.
CREATE TABLE invoice_lines (
    qty INT,
    price DECIMAL(10,2),
    amount DECIMAL(12,2)
        GENERATED ALWAYS AS (qty * price) STORED
);

-- Copy a table's structure only.
CREATE TABLE orders_backup LIKE orders;

-- Create a table from a query (indexes are not copied).
CREATE TABLE big_orders AS
SELECT *
FROM orders
WHERE total > 1000;

-- Make a table that vanishes when your session ends.
CREATE TEMPORARY TABLE top_buyers AS
SELECT
    customer_id,
    SUM(total) AS spent
FROM orders
GROUP BY customer_id;


-- =====================================================================
-- 16. ALTERING AND DROPPING
-- =====================================================================

-- Add a column.
ALTER TABLE customers
ADD COLUMN phone VARCHAR(30);

-- Add a column in a specific position.
ALTER TABLE customers
ADD COLUMN middle_name VARCHAR(50) AFTER first_name;

-- Change a column's type (restate NOT NULL and defaults).
ALTER TABLE customers
MODIFY COLUMN phone VARCHAR(40);

-- Rename a column (8.0+).
ALTER TABLE customers
RENAME COLUMN phone TO mobile;

-- Change a default value.
ALTER TABLE customers
ALTER COLUMN status SET DEFAULT 'new';

-- Remove a column and its data.
ALTER TABLE customers
DROP COLUMN middle_name;

-- Add a unique constraint.
ALTER TABLE products
ADD CONSTRAINT uq_products_sku UNIQUE (sku);

-- Add a foreign key.
ALTER TABLE products
ADD CONSTRAINT fk_products_category
    FOREIGN KEY (category_id)
    REFERENCES categories (id);

-- Remove a foreign key.
ALTER TABLE products
DROP FOREIGN KEY fk_products_category;

-- Add a CHECK constraint.
ALTER TABLE products
ADD CONSTRAINT chk_price CHECK (price >= 0);

-- Remove a CHECK constraint.
ALTER TABLE products
DROP CHECK chk_price;

-- Rename a table.
RENAME TABLE big_orders TO large_orders;

-- Delete a table and all its data.
DROP TABLE IF EXISTS large_orders;

-- Delete a temporary table only.
DROP TEMPORARY TABLE IF EXISTS top_buyers;

-- Delete an entire database. There is no undo.
DROP DATABASE IF EXISTS old_shop;


-- =====================================================================
-- 17. INSPECTING A DATABASE
-- =====================================================================

-- List all databases.
SHOW DATABASES;

-- List tables in the current database.
SHOW TABLES;

-- Show a table's columns and types.
DESCRIBE customers;

-- Show the full statement that would recreate a table.
SHOW CREATE TABLE orders;

-- List a table's indexes.
SHOW INDEX FROM orders;

-- Find every table that has a certain column.
SELECT
    table_schema,
    table_name
FROM information_schema.columns
WHERE column_name = 'customer_id';

-- Find the largest tables.
SELECT
    table_name,
    ROUND((data_length + index_length) / 1048576, 1) AS size_mb
FROM information_schema.tables
WHERE table_schema = DATABASE()
ORDER BY size_mb DESC;


-- =====================================================================
-- 18. INDEXES AND PERFORMANCE
-- =====================================================================

-- Index a column you often filter or join on.
CREATE INDEX idx_orders_customer
ON orders (customer_id);

-- Index several columns (leftmost columns matter most).
CREATE INDEX idx_orders_status_date
ON orders (status, created_at);

-- Enforce uniqueness with an index.
CREATE UNIQUE INDEX idx_categories_name
ON categories (name);

-- Index an expression (8.0.13+).
CREATE INDEX idx_customers_lower_last
ON customers ((LOWER(last_name)));

-- Add a full-text index for word searches.
CREATE FULLTEXT INDEX idx_products_name
ON products (name);

-- Search using the full-text index.
SELECT *
FROM products
WHERE MATCH(name) AGAINST('wireless keyboard');

-- Remove an index.
DROP INDEX idx_customers_lower_last
ON customers;

-- See how MySQL plans to run a query.
EXPLAIN
SELECT *
FROM orders
WHERE customer_id = 42;

-- Run the query and report real timings (8.0.18+).
EXPLAIN ANALYZE
SELECT *
FROM orders
WHERE status = 'paid';

-- Refresh the statistics the optimizer uses.
ANALYZE TABLE orders;


-- =====================================================================
-- 19. TRANSACTIONS AND LOCKING
-- =====================================================================

-- Begin a group of changes that succeed or fail together.
START TRANSACTION;

-- Make a change inside the transaction.
UPDATE accounts
SET balance = balance - 100
WHERE id = 1;

-- Make the matching change.
UPDATE accounts
SET balance = balance + 100
WHERE id = 2;

-- Save all changes permanently.
COMMIT;

-- Or undo everything since the transaction began.
ROLLBACK;

-- Mark a point you can return to.
SAVEPOINT before_discount;

-- Undo back to that point only.
ROLLBACK TO SAVEPOINT before_discount;

-- Forget a savepoint you no longer need.
RELEASE SAVEPOINT before_discount;

-- Lock rows you plan to update.
SELECT *
FROM accounts
WHERE id = 1
FOR UPDATE;

-- Lock rows so others can read but not change them.
SELECT *
FROM accounts
WHERE id = 1
FOR SHARE;

-- Claim a job without waiting on other workers.
SELECT *
FROM jobs
WHERE status = 'queued'
ORDER BY id
LIMIT 1
FOR UPDATE SKIP LOCKED;

-- Set the isolation level for the next transaction.
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;


-- =====================================================================
-- 20. COMMON TABLE EXPRESSIONS (WITH)
-- =====================================================================

-- Name a subquery to make a query readable.
WITH paid AS (
    SELECT *
    FROM orders
    WHERE status = 'paid'
)
SELECT
    customer_id,
    SUM(total) AS spent
FROM paid
GROUP BY customer_id;

-- Chain several CTEs.
WITH spend AS (
    SELECT
        customer_id,
        SUM(total) AS spent
    FROM orders
    GROUP BY customer_id
),
average AS (
    SELECT AVG(spent) AS avg_spent
    FROM spend
)
SELECT s.*
FROM spend AS s
CROSS JOIN average AS a
WHERE s.spent > a.avg_spent;

-- Generate a number sequence with recursion.
WITH RECURSIVE numbers AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1
    FROM numbers
    WHERE n < 10
)
SELECT n
FROM numbers;

-- Walk an organization chart from the top down.
WITH RECURSIVE chain AS (
    SELECT
        id,
        name,
        1 AS depth
    FROM employees
    WHERE manager_id IS NULL
    UNION ALL
    SELECT
        e.id,
        e.name,
        c.depth + 1
    FROM employees AS e
    JOIN chain AS c
        ON e.manager_id = c.id
)
SELECT *
FROM chain;

-- List every date in a range, useful for filling gaps.
WITH RECURSIVE days AS (
    SELECT DATE('2026-01-01') AS d
    UNION ALL
    SELECT d + INTERVAL 1 DAY
    FROM days
    WHERE d < '2026-01-31'
)
SELECT
    days.d,
    COUNT(o.id) AS orders
FROM days
LEFT JOIN orders AS o
    ON DATE(o.created_at) = days.d
GROUP BY days.d;


-- =====================================================================
-- 21. WINDOW FUNCTIONS
-- =====================================================================

-- Number rows in order.
SELECT
    name,
    price,
    ROW_NUMBER() OVER (ORDER BY price DESC) AS row_num
FROM products;

-- Rank with gaps after ties.
SELECT
    name,
    salary,
    RANK() OVER (ORDER BY salary DESC) AS salary_rank
FROM employees;

-- Rank without gaps.
SELECT
    name,
    salary,
    DENSE_RANK() OVER (ORDER BY salary DESC) AS salary_rank
FROM employees;

-- Get the top 3 per group.
WITH ranked AS (
    SELECT
        name,
        category_id,
        price,
        ROW_NUMBER() OVER (
            PARTITION BY category_id
            ORDER BY price DESC
        ) AS rn
    FROM products
)
SELECT *
FROM ranked
WHERE rn <= 3;

-- Show a group total beside each row.
SELECT
    id,
    customer_id,
    total,
    SUM(total) OVER (PARTITION BY customer_id) AS customer_total
FROM orders;

-- Running total over time.
SELECT
    created_at,
    total,
    SUM(total) OVER (ORDER BY created_at, id) AS running_total
FROM orders;

-- Moving average of the last 7 rows.
SELECT
    sale_date,
    amount,
    AVG(amount) OVER (
        ORDER BY sale_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS moving_average
FROM daily_sales;

-- Compare with the previous row.
SELECT
    sale_date,
    amount - LAG(amount) OVER (ORDER BY sale_date) AS change_amount
FROM daily_sales;

-- Look ahead to the next row.
SELECT
    customer_id,
    created_at,
    LEAD(created_at) OVER (
        PARTITION BY customer_id
        ORDER BY created_at
    ) AS next_order
FROM orders;

-- Split rows into four equal groups.
SELECT
    name,
    NTILE(4) OVER (ORDER BY salary) AS quartile
FROM employees;

-- Get the first value in each group.
SELECT
    name,
    category_id,
    FIRST_VALUE(name) OVER (
        PARTITION BY category_id
        ORDER BY price
    ) AS cheapest_in_category
FROM products;

-- Get each row's relative standing from 0 to 1.
SELECT
    name,
    PERCENT_RANK() OVER (ORDER BY salary) AS percentile
FROM employees;

-- Reuse one window definition.
SELECT
    id,
    SUM(total) OVER w AS running_sum,
    COUNT(*) OVER w AS running_count
FROM orders
WINDOW w AS (ORDER BY id);


-- =====================================================================
-- 22. VIEWS
-- =====================================================================

-- Save a query as a virtual table.
CREATE VIEW active_customers AS
SELECT
    id,
    email
FROM customers
WHERE status = 'active';

-- Query a view like any table.
SELECT *
FROM active_customers;

-- Redefine an existing view.
CREATE OR REPLACE VIEW active_customers AS
SELECT
    id,
    email,
    country
FROM customers
WHERE status = 'active';

-- Block writes that would fall outside the view.
CREATE VIEW cheap_products AS
SELECT *
FROM products
WHERE price < 20
WITH CHECK OPTION;

-- Remove a view.
DROP VIEW IF EXISTS cheap_products;


-- =====================================================================
-- 23. TYPE CONVERSION AND JSON
-- =====================================================================

-- Convert text to a whole number.
SELECT CAST('42' AS UNSIGNED) AS number_value;

-- Convert to an exact decimal.
SELECT CAST(total AS DECIMAL(12,2)) AS exact_total
FROM orders;

-- Convert a number to text.
SELECT CONVERT(id, CHAR) AS id_text
FROM orders;

-- Create a table with a JSON column.
CREATE TABLE events (
    id INT AUTO_INCREMENT PRIMARY KEY,
    data JSON
);

-- Insert a JSON document.
INSERT INTO events (data)
VALUES ('{"type": "click", "tags": ["a", "b"]}');

-- Extract a JSON value as plain text.
SELECT data->>'$.type' AS event_type
FROM events;

-- Filter on a JSON field.
SELECT *
FROM events
WHERE data->>'$.type' = 'click';

-- Change a value inside a JSON document.
UPDATE events
SET data = JSON_SET(data, '$.type', 'tap')
WHERE id = 1;

-- Remove a key from a JSON document.
UPDATE events
SET data = JSON_REMOVE(data, '$.tags')
WHERE id = 1;

-- Check whether an array contains a value.
SELECT *
FROM events
WHERE JSON_CONTAINS(data, '"a"', '$.tags');

-- Build JSON from columns.
SELECT JSON_OBJECT('id', id, 'email', email) AS doc
FROM customers;

-- Collect rows into a JSON array.
SELECT
    customer_id,
    JSON_ARRAYAGG(id) AS order_ids
FROM orders
GROUP BY customer_id;

-- Turn a JSON array into rows.
SELECT
    e.id,
    t.tag
FROM events AS e
JOIN JSON_TABLE(
    e.data,
    '$.tags[*]' COLUMNS (tag VARCHAR(50) PATH '$')
) AS t;


-- =====================================================================
-- 24. USERS AND PERMISSIONS
-- =====================================================================

-- Create a user (use your own strong password).
CREATE USER 'app'@'localhost'
IDENTIFIED BY 'CHANGE_ME';

-- Grant only the access an application needs.
GRANT SELECT, INSERT, UPDATE, DELETE
ON shop.*
TO 'app'@'localhost';

-- Grant read-only access to one table.
GRANT SELECT
ON shop.products
TO 'app'@'localhost';

-- See what a user can do.
SHOW GRANTS FOR 'app'@'localhost';

-- Take a permission away.
REVOKE DELETE
ON shop.*
FROM 'app'@'localhost';

-- Change a password.
ALTER USER 'app'@'localhost'
IDENTIFIED BY 'CHANGE_ME_AGAIN';

-- Create a reusable role.
CREATE ROLE 'reporting';

-- Give the role its permissions.
GRANT SELECT
ON shop.*
TO 'reporting';

-- Assign the role to a user.
GRANT 'reporting'
TO 'app'@'localhost';

-- Activate the role at login.
SET DEFAULT ROLE 'reporting'
TO 'app'@'localhost';

-- Remove a user.
DROP USER IF EXISTS 'app'@'localhost';


-- =====================================================================
-- 25. VARIABLES AND PREPARED STATEMENTS
-- =====================================================================

-- Store a value for your session.
SET @min_total = 100;

-- Use the variable in a query.
SELECT *
FROM orders
WHERE total > @min_total;

-- Save a query result into a variable.
SELECT COUNT(*)
INTO @order_count
FROM orders;

-- Prepare a statement with a placeholder.
PREPARE find_customer
FROM 'SELECT * FROM customers WHERE id = ?';

-- Run it with a value, which prevents SQL injection.
SET @id = 42;
EXECUTE find_customer USING @id;

-- Free the prepared statement.
DEALLOCATE PREPARE find_customer;


-- =====================================================================
-- 26. STORED PROCEDURES, FUNCTIONS, TRIGGERS, EVENTS
-- DELIMITER is a mysql client command, not server SQL.
-- =====================================================================

-- Create a procedure that takes a parameter.
DELIMITER //
CREATE PROCEDURE get_orders(IN p_customer INT)
BEGIN
    SELECT *
    FROM orders
    WHERE customer_id = p_customer;
END //
DELIMITER ;

-- Run a procedure.
CALL get_orders(42);

-- Return a value through an OUT parameter.
DELIMITER //
CREATE PROCEDURE count_orders(OUT p_count INT)
BEGIN
    SELECT COUNT(*)
    INTO p_count
    FROM orders;
END //
DELIMITER ;

-- Create a function usable inside queries.
CREATE FUNCTION with_tax(amount DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
RETURN amount * 1.08;

-- Call your function.
SELECT with_tax(total) AS gross
FROM orders;

-- Run logic automatically before an insert.
CREATE TRIGGER lower_email
BEFORE INSERT ON customers
FOR EACH ROW
SET NEW.email = LOWER(NEW.email);

-- Log changes after an update.
CREATE TRIGGER log_price
AFTER UPDATE ON products
FOR EACH ROW
INSERT INTO price_log (product_id, old_price, new_price)
VALUES (OLD.id, OLD.price, NEW.price);

-- Schedule a recurring cleanup.
CREATE EVENT purge_sessions
ON SCHEDULE EVERY 1 DAY
DO
    DELETE FROM sessions
    WHERE expires_at < NOW();

-- Remove stored objects.
DROP PROCEDURE IF EXISTS get_orders;
DROP FUNCTION IF EXISTS with_tax;
DROP TRIGGER IF EXISTS log_price;
DROP EVENT IF EXISTS purge_sessions;


-- =====================================================================
-- 27. ADMINISTRATION AND BULK DATA (LEAST FREQUENT)
-- =====================================================================

-- Load a CSV file from your computer (local_infile must be on).
LOAD DATA LOCAL INFILE 'customers.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
    OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(first_name, last_name, email);

-- Export results to a CSV on the database server.
SELECT *
INTO OUTFILE '/var/lib/mysql-files/orders.csv'
FIELDS TERMINATED BY ','
    OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
FROM orders;

-- See running queries.
SHOW FULL PROCESSLIST;

-- Stop a runaway query (replace 123 with its id).
KILL QUERY 123;

-- Check the server version.
SELECT VERSION();

-- See who you are connected as.
SELECT CURRENT_USER();

-- Read a server setting.
SHOW VARIABLES LIKE 'max_connections';

-- View server activity counters.
SHOW STATUS LIKE 'Threads_connected';

-- Check a table for corruption.
CHECK TABLE orders;

-- Rebuild a table to reclaim space.
OPTIMIZE TABLE orders;

-- Split a large table by year.
CREATE TABLE logs (
    id BIGINT NOT NULL,
    logged_at DATE NOT NULL,
    PRIMARY KEY (id, logged_at)
)
PARTITION BY RANGE (YEAR(logged_at)) (
    PARTITION p2025 VALUES LESS THAN (2026),
    PARTITION p2026 VALUES LESS THAN (2027),
    PARTITION pmax VALUES LESS THAN MAXVALUE
);


-- =====================================================================
-- 28. BONUS: REAL-WORLD QUERY RECIPES
-- Not ranked by frequency. These combine the commands above.
-- =====================================================================

-- Get each customer's most recent order.
WITH latest AS (
    SELECT
        o.*,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY created_at DESC, id DESC
        ) AS rn
    FROM orders AS o
)
SELECT *
FROM latest
WHERE rn = 1;

-- Find the best-selling products by units.
SELECT
    p.id,
    p.name,
    SUM(oi.quantity) AS units_sold
FROM products AS p
JOIN order_items AS oi
    ON oi.product_id = p.id
GROUP BY
    p.id,
    p.name
ORDER BY units_sold DESC
LIMIT 10;

-- Show revenue by category.
SELECT
    c.name AS category,
    SUM(oi.quantity * oi.unit_price) AS revenue
FROM categories AS c
JOIN products AS p
    ON p.category_id = c.id
JOIN order_items AS oi
    ON oi.product_id = p.id
GROUP BY
    c.id,
    c.name
ORDER BY revenue DESC;

-- Count orders per customer, including zeros.
SELECT
    c.id,
    c.email,
    COUNT(o.id) AS order_count
FROM customers AS c
LEFT JOIN orders AS o
    ON o.customer_id = c.id
GROUP BY
    c.id,
    c.email;

-- Find customers inactive for 90 days.
SELECT
    c.id,
    c.email,
    MAX(o.created_at) AS last_order
FROM customers AS c
JOIN orders AS o
    ON o.customer_id = c.id
GROUP BY
    c.id,
    c.email
HAVING last_order < NOW() - INTERVAL 90 DAY;

-- Calculate month-over-month growth.
WITH monthly AS (
    SELECT
        DATE_FORMAT(created_at, '%Y-%m') AS month,
        SUM(total) AS revenue
    FROM orders
    GROUP BY month
)
SELECT
    month,
    revenue,
    ROUND(
        100 * (revenue - LAG(revenue) OVER (ORDER BY month))
        / NULLIF(LAG(revenue) OVER (ORDER BY month), 0),
        1
    ) AS growth_percent
FROM monthly;

-- Show each status as a share of all orders.
SELECT
    status,
    COUNT(*) AS orders,
    ROUND(
        100 * COUNT(*) / SUM(COUNT(*)) OVER (),
        1
    ) AS percent_of_total
FROM orders
GROUP BY status;

-- Find the median salary.
WITH ordered AS (
    SELECT
        salary,
        ROW_NUMBER() OVER (ORDER BY salary) AS rn,
        COUNT(*) OVER () AS cnt
    FROM employees
    WHERE salary IS NOT NULL
)
SELECT AVG(salary) AS median_salary
FROM ordered
WHERE rn IN (
    FLOOR((cnt + 1) / 2),
    CEIL((cnt + 1) / 2)
);

-- Find gaps in a sequence of ids.
WITH next_ids AS (
    SELECT
        id,
        LEAD(id) OVER (ORDER BY id) AS next_id
    FROM orders
)
SELECT
    id + 1 AS gap_start,
    next_id - 1 AS gap_end
FROM next_ids
WHERE next_id > id + 1;

-- Find consecutive login streaks per user.
WITH days AS (
    SELECT DISTINCT
        user_id,
        DATE(logged_in_at) AS login_day
    FROM logins
),
grouped AS (
    SELECT
        user_id,
        login_day,
        DATE_SUB(
            login_day,
            INTERVAL ROW_NUMBER() OVER (
                PARTITION BY user_id
                ORDER BY login_day
            ) DAY
        ) AS streak_key
    FROM days
)
SELECT
    user_id,
    MIN(login_day) AS streak_start,
    MAX(login_day) AS streak_end,
    COUNT(*) AS streak_length
FROM grouped
GROUP BY
    user_id,
    streak_key;

-- Turn monthly rows into quarterly columns.
SELECT
    YEAR(created_at) AS order_year,
    SUM(IF(QUARTER(created_at) = 1, total, 0)) AS q1,
    SUM(IF(QUARTER(created_at) = 2, total, 0)) AS q2,
    SUM(IF(QUARTER(created_at) = 3, total, 0)) AS q3,
    SUM(IF(QUARTER(created_at) = 4, total, 0)) AS q4
FROM orders
GROUP BY order_year;

-- Turn columns into rows (unpivot).
SELECT
    id,
    'first_name' AS field,
    first_name AS value
FROM customers
UNION ALL
SELECT
    id,
    'last_name',
    last_name
FROM customers;

-- Find products frequently bought together.
SELECT
    a.product_id AS product_a,
    b.product_id AS product_b,
    COUNT(*) AS times_together
FROM order_items AS a
JOIN order_items AS b
    ON a.order_id = b.order_id
   AND a.product_id < b.product_id
GROUP BY
    a.product_id,
    b.product_id
ORDER BY times_together DESC
LIMIT 10;

-- Keep only the newest 1000 rows of a log table.
DELETE FROM audit_log
WHERE id < (
    SELECT cutoff
    FROM (
        SELECT id AS cutoff
        FROM audit_log
        ORDER BY id DESC
        LIMIT 1 OFFSET 999
    ) AS t
);

-- Find overlapping bookings for the same room.
SELECT
    a.id AS first_booking,
    b.id AS second_booking
FROM bookings AS a
JOIN bookings AS b
    ON a.room_id = b.room_id
   AND a.id < b.id
   AND a.starts_at < b.ends_at
   AND b.starts_at < a.ends_at;

-- Find customers who bought every product in a category.
SELECT o.customer_id
FROM orders AS o
JOIN order_items AS oi
    ON oi.order_id = o.id
JOIN products AS p
    ON p.id = oi.product_id
WHERE p.category_id = 3
GROUP BY o.customer_id
HAVING COUNT(DISTINCT p.id) = (
    SELECT COUNT(*)
    FROM products
    WHERE category_id = 3
);

-- =====================================================================
-- END OF CHEAT SHEET
-- =====================================================================
