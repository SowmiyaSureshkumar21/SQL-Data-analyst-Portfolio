/*
Sales Data Analytics
Tables: fact_sales, dim_customers, dim_products
*/

USE sales_analytics;


-- =============================================
-- 1. DATABASE EXPLORATION
-- =============================================

-- All tables
SELECT TABLE_NAME, TABLE_TYPE FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'sales_analytics';

-- All columns
SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE, IS_NULLABLE
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'sales_analytics'
ORDER BY TABLE_NAME, ORDINAL_POSITION;


-- =============================================
-- 2. DIMENSIONS EXPLORATION
-- =============================================

-- Countries our customers come from
SELECT DISTINCT country FROM dim_customers ORDER BY country;

-- Product hierarchy
SELECT DISTINCT category, subcategory, product_name
FROM dim_products
ORDER BY category, subcategory, product_name;


-- =============================================
-- 3. DATE EXPLORATION
-- =============================================

-- Sales period
SELECT MIN(order_date) AS first_order, MAX(order_date) AS last_order,
       TIMESTAMPDIFF(MONTH, MIN(order_date), MAX(order_date)) AS months_of_sales
FROM fact_sales;

-- Youngest and oldest customer (age as of the last order date)
SELECT MIN(birthdate) AS oldest_birthdate,
       TIMESTAMPDIFF(YEAR, MIN(birthdate), (SELECT MAX(order_date) FROM fact_sales)) AS oldest_age,
       MAX(birthdate) AS youngest_birthdate,
       TIMESTAMPDIFF(YEAR, MAX(birthdate), (SELECT MAX(order_date) FROM fact_sales)) AS youngest_age
FROM dim_customers;


-- =============================================
-- 4. MEASURES EXPLORATION
-- =============================================

-- Key business metrics in one report
SELECT 'Total Sales' AS measure_name, SUM(sales_amount) AS measure_value FROM fact_sales
UNION ALL SELECT 'Total Quantity', SUM(quantity) FROM fact_sales
UNION ALL SELECT 'Average Price', ROUND(AVG(price), 2) FROM fact_sales
UNION ALL SELECT 'Total Orders', COUNT(DISTINCT order_number) FROM fact_sales
UNION ALL SELECT 'Total Products', COUNT(*) FROM dim_products
UNION ALL SELECT 'Total Customers', COUNT(*) FROM dim_customers
UNION ALL SELECT 'Customers With Orders', COUNT(DISTINCT customer_key) FROM fact_sales;


-- =============================================
-- 5. MAGNITUDE ANALYSIS
-- =============================================

-- Customers by country and gender
SELECT country, COUNT(*) AS customers FROM dim_customers
GROUP BY country ORDER BY customers DESC;
SELECT gender, COUNT(*) AS customers FROM dim_customers
GROUP BY gender ORDER BY customers DESC;

-- Products and average cost by category
SELECT category, COUNT(*) AS products, ROUND(AVG(cost), 2) AS avg_cost
FROM dim_products GROUP BY category ORDER BY products DESC;

-- Revenue by category
SELECT p.category, SUM(f.sales_amount) AS revenue
FROM fact_sales f LEFT JOIN dim_products p ON p.product_key = f.product_key
GROUP BY p.category ORDER BY revenue DESC;

-- Revenue and items sold by country
SELECT c.country, SUM(f.sales_amount) AS revenue, SUM(f.quantity) AS items_sold
FROM fact_sales f LEFT JOIN dim_customers c ON c.customer_key = f.customer_key
GROUP BY c.country ORDER BY revenue DESC;


-- =============================================
-- 6. RANKING ANALYSIS
-- =============================================

-- Top 5 products by revenue
SELECT p.product_name, SUM(f.sales_amount) AS revenue
FROM fact_sales f JOIN dim_products p ON p.product_key = f.product_key
GROUP BY p.product_name ORDER BY revenue DESC LIMIT 5;

-- Bottom 5 products by revenue (among products that sold)
SELECT p.product_name, SUM(f.sales_amount) AS revenue
FROM fact_sales f JOIN dim_products p ON p.product_key = f.product_key
GROUP BY p.product_name ORDER BY revenue LIMIT 5;

-- Top 5 subcategories using a window function
SELECT * FROM (
    SELECT p.subcategory, SUM(f.sales_amount) AS revenue,
           RANK() OVER (ORDER BY SUM(f.sales_amount) DESC) AS revenue_rank
    FROM fact_sales f JOIN dim_products p ON p.product_key = f.product_key
    GROUP BY p.subcategory
) t WHERE revenue_rank <= 5 ORDER BY revenue_rank;

-- Top 10 customers by revenue
SELECT c.customer_key, c.first_name, c.last_name, SUM(f.sales_amount) AS revenue
FROM fact_sales f JOIN dim_customers c ON c.customer_key = f.customer_key
GROUP BY c.customer_key, c.first_name, c.last_name
ORDER BY revenue DESC LIMIT 10;

-- 3 customers with the fewest orders (many tie at one order)
SELECT c.customer_key, c.first_name, c.last_name,
       COUNT(DISTINCT f.order_number) AS orders
FROM fact_sales f JOIN dim_customers c ON c.customer_key = f.customer_key
GROUP BY c.customer_key, c.first_name, c.last_name
ORDER BY orders, c.customer_key LIMIT 3;


-- =============================================
-- 7. CHANGE OVER TIME
-- =============================================

-- Yearly performance (2010 and 2014 are partial years)
SELECT YEAR(order_date) AS order_year, SUM(sales_amount) AS revenue,
       COUNT(DISTINCT customer_key) AS customers, SUM(quantity) AS quantity
FROM fact_sales WHERE order_date IS NOT NULL
GROUP BY YEAR(order_date) ORDER BY order_year;

-- Monthly performance
SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month, SUM(sales_amount) AS revenue,
       COUNT(DISTINCT customer_key) AS customers, SUM(quantity) AS quantity
FROM fact_sales WHERE order_date IS NOT NULL
GROUP BY DATE_FORMAT(order_date, '%Y-%m') ORDER BY order_month;


-- =============================================
-- 8. CUMULATIVE ANALYSIS
-- =============================================

-- Monthly revenue, running total and 3-month moving average of price
WITH monthly AS (
    SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month,
           SUM(sales_amount) AS revenue, AVG(price) AS avg_price
    FROM fact_sales WHERE order_date IS NOT NULL
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT order_month, revenue,
       SUM(revenue) OVER (ORDER BY order_month) AS running_total,
       ROUND(AVG(avg_price) OVER (ORDER BY order_month
             ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg_price
FROM monthly ORDER BY order_month;


-- =============================================
-- 9. PERFORMANCE ANALYSIS
-- =============================================

-- Each product's yearly revenue vs its average and the previous year
WITH yearly AS (
    SELECT YEAR(f.order_date) AS order_year, p.product_name,
           SUM(f.sales_amount) AS revenue
    FROM fact_sales f JOIN dim_products p ON p.product_key = f.product_key
    WHERE f.order_date IS NOT NULL
    GROUP BY YEAR(f.order_date), p.product_name
), compared AS (
    SELECT order_year, product_name, revenue,
           AVG(revenue) OVER (PARTITION BY product_name) AS avg_revenue,
           LAG(revenue) OVER (PARTITION BY product_name ORDER BY order_year) AS previous_revenue
    FROM yearly
)
SELECT order_year, product_name, revenue,
       ROUND(revenue - avg_revenue) AS diff_from_avg,
       CASE WHEN revenue > avg_revenue THEN 'Above Avg'
            WHEN revenue < avg_revenue THEN 'Below Avg' ELSE 'Avg' END AS avg_flag,
       previous_revenue,
       CASE WHEN previous_revenue IS NULL THEN 'No Previous'
            WHEN revenue > previous_revenue THEN 'Increase'
            WHEN revenue < previous_revenue THEN 'Decrease' ELSE 'No Change' END AS yoy_flag
FROM compared
ORDER BY product_name, order_year;
-- Note: "previous" means the previous year in which the product had sales.


-- =============================================
-- 10. DATA SEGMENTATION
-- =============================================

-- Products by cost range
SELECT CASE WHEN cost < 100 THEN 'Below 100'
            WHEN cost < 500 THEN '100-499'
            WHEN cost < 1000 THEN '500-999'
            ELSE '1000 and above' END AS cost_range,
       COUNT(*) AS products
FROM dim_products GROUP BY cost_range ORDER BY products DESC;

-- Customer segments:
-- VIP: 12+ months of history and spend above 5000
-- Regular: 12+ months and spend of 5000 or less
-- New: less than 12 months
WITH spending AS (
    SELECT customer_key, SUM(sales_amount) AS total_spending,
           TIMESTAMPDIFF(MONTH, MIN(order_date), MAX(order_date)) AS lifespan
    FROM fact_sales WHERE order_date IS NOT NULL
    GROUP BY customer_key
)
SELECT CASE WHEN lifespan >= 12 AND total_spending > 5000 THEN 'VIP'
            WHEN lifespan >= 12 THEN 'Regular'
            ELSE 'New' END AS segment,
       COUNT(*) AS customers
FROM spending GROUP BY segment ORDER BY customers DESC;


-- =============================================
-- 11. PART TO WHOLE
-- =============================================

-- Each category's share of total revenue
WITH category_sales AS (
    SELECT p.category, SUM(f.sales_amount) AS revenue
    FROM fact_sales f LEFT JOIN dim_products p ON p.product_key = f.product_key
    GROUP BY p.category
)
SELECT category, revenue, SUM(revenue) OVER () AS overall_revenue,
       ROUND(100 * revenue / SUM(revenue) OVER (), 2) AS share_pct
FROM category_sales ORDER BY revenue DESC;


-- =============================================
-- 12. REPORT CUSTOMERS
-- =============================================

-- One row per customer with segments and KPIs
CREATE OR REPLACE VIEW report_customers AS
WITH agg AS (
    SELECT c.customer_key, c.customer_number,
           CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
           TIMESTAMPDIFF(YEAR, c.birthdate, (SELECT MAX(order_date) FROM fact_sales)) AS age,
           COUNT(DISTINCT f.order_number) AS total_orders,
           SUM(f.sales_amount) AS total_sales,
           SUM(f.quantity) AS total_quantity,
           COUNT(DISTINCT f.product_key) AS total_products,
           MAX(f.order_date) AS last_order_date,
           TIMESTAMPDIFF(MONTH, MIN(f.order_date), MAX(f.order_date)) AS lifespan
    FROM fact_sales f JOIN dim_customers c ON c.customer_key = f.customer_key
    WHERE f.order_date IS NOT NULL
    GROUP BY c.customer_key, c.customer_number, c.first_name, c.last_name, c.birthdate
)
SELECT agg.*,
       CASE WHEN age IS NULL THEN 'Unknown' WHEN age < 30 THEN 'Under 30'
            WHEN age < 40 THEN '30-39' WHEN age < 50 THEN '40-49'
            ELSE '50 and above' END AS age_group,
       CASE WHEN lifespan >= 12 AND total_sales > 5000 THEN 'VIP'
            WHEN lifespan >= 12 THEN 'Regular' ELSE 'New' END AS segment,
       TIMESTAMPDIFF(MONTH, last_order_date,
                     (SELECT MAX(order_date) FROM fact_sales)) AS recency_months,
       ROUND(total_sales / NULLIF(total_orders, 0), 2) AS avg_order_value,
       ROUND(total_sales / GREATEST(lifespan, 1), 2) AS avg_monthly_spend
FROM agg;

SELECT * FROM report_customers LIMIT 20;


-- =============================================
-- 13. REPORT PRODUCTS
-- =============================================

-- One row per sold product with segments and KPIs
CREATE OR REPLACE VIEW report_products AS
WITH agg AS (
    SELECT p.product_key, p.product_name, p.category, p.subcategory, p.cost,
           COUNT(DISTINCT f.order_number) AS total_orders,
           SUM(f.sales_amount) AS total_sales,
           SUM(f.quantity) AS total_quantity,
           COUNT(DISTINCT f.customer_key) AS total_customers,
           MAX(f.order_date) AS last_sale_date,
           TIMESTAMPDIFF(MONTH, MIN(f.order_date), MAX(f.order_date)) AS lifespan,
           ROUND(AVG(f.price), 2) AS avg_selling_price
    FROM fact_sales f JOIN dim_products p ON p.product_key = f.product_key
    WHERE f.order_date IS NOT NULL
    GROUP BY p.product_key, p.product_name, p.category, p.subcategory, p.cost
)
SELECT agg.*,
       CASE WHEN total_sales > 50000 THEN 'High Performer'
            WHEN total_sales >= 10000 THEN 'Mid Range'
            ELSE 'Low Performer' END AS segment,
       TIMESTAMPDIFF(MONTH, last_sale_date,
                     (SELECT MAX(order_date) FROM fact_sales)) AS recency_months,
       ROUND(total_sales / NULLIF(total_orders, 0), 2) AS avg_order_revenue,
       ROUND(total_sales / GREATEST(lifespan, 1), 2) AS avg_monthly_revenue
FROM agg;

SELECT * FROM report_products ORDER BY total_sales DESC LIMIT 20;