-- TASK 1: Top 5 Customers by Total Spend
WITH item_totals AS (
    SELECT
        o.customer_id,
        (oi.quantity * oi.unit_price) AS line_total
    FROM order_items AS oi
    JOIN orders AS o
        ON o.id = oi.order_id
)
SELECT
    (c.first_name || ' ' || c.last_name) AS customer_full_name,
    ROUND(SUM(it.line_total), 2) AS total_spend
FROM item_totals AS it
JOIN customers AS c
    ON c.id = it.customer_id
GROUP BY c.id, c.first_name, c.last_name
ORDER BY total_spend DESC
LIMIT 5;

-- TASK 2: Total Revenue by Product Category (All Order Statuses)
SELECT
    p.category AS category,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM order_items AS oi
JOIN products AS p
    ON p.id = oi.product_id
GROUP BY p.category
ORDER BY revenue DESC;

-- TASK 2 (OPTIONAL VARIANT): Revenue by Category for Delivered Orders Only
SELECT
    p.category AS category,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS delivered_revenue
FROM order_items AS oi
JOIN orders AS o
    ON o.id = oi.order_id
JOIN products AS p
    ON p.id = oi.product_id
WHERE o.status = 'Delivered'
GROUP BY p.category
ORDER BY delivered_revenue DESC;

-- TASK 3: Employees Earning Above Their Department Average
WITH department_averages AS (
    SELECT
        e.department_id,
        AVG(e.salary) AS department_avg_salary
    FROM employees AS e
    GROUP BY e.department_id
)
SELECT
    e.first_name,
    e.last_name,
    d.name AS department_name,
    e.salary AS employee_salary,
    ROUND(da.department_avg_salary, 2) AS department_average_salary
FROM employees AS e
JOIN departments AS d
    ON d.id = e.department_id
JOIN department_averages AS da
    ON da.department_id = e.department_id
WHERE e.salary > da.department_avg_salary
ORDER BY d.name ASC, e.salary DESC;

-- TASK 4: Cities with the Most Loyal (Gold) Customers
SELECT
    c.city,
    COUNT(*) AS gold_customer_count
FROM customers AS c
WHERE c.loyalty_level = 'Gold'
GROUP BY c.city
ORDER BY gold_customer_count DESC, c.city ASC;

-- TASK 4 (EXTENSION): Loyalty Distribution by City (Gold/Silver/Bronze)
SELECT
    c.city,
    SUM(CASE WHEN c.loyalty_level = 'Gold' THEN 1 ELSE 0 END) AS gold_count,
    SUM(CASE WHEN c.loyalty_level = 'Silver' THEN 1 ELSE 0 END) AS silver_count,
    SUM(CASE WHEN c.loyalty_level = 'Bronze' THEN 1 ELSE 0 END) AS bronze_count
FROM customers AS c
GROUP BY c.city
ORDER BY gold_count DESC, c.city ASC;
