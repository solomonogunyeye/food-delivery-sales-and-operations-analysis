-- Q007: Daily and Weekly Sales Pattern
-- Purpose: Identify weekday/weekend patterns and anomalies
-- Metric: M001, M008, M009 (daily/weekly)
-- Tables: core.orders
-- Business Question: What was the daily and weekly sales pattern?

-- Daily pattern
SELECT 
    order_date,
    EXTRACT(DOW FROM order_date)::INT as day_of_week, -- 0=Sun, 6=Sat
    TO_CHAR(order_date, 'Day') as day_name,
    COUNT(*) as total_orders,
    COUNT(*) FILTER (WHERE fulfillment_status = 'completed') as completed_orders,
    SUM(total_ngn) as gross_revenue_ngn,
    AVG(total_ngn) as avg_order_value_ngn
FROM core.orders
WHERE order_date BETWEEN '2025-01-01' AND '2026-06-30'
GROUP BY order_date
ORDER BY order_date;

-- Weekly aggregation
SELECT 
    DATE_TRUNC('week', order_date)::DATE as week_start,
    COUNT(*) as total_orders,
    COUNT(*) FILTER (WHERE fulfillment_status = 'completed') as completed_orders,
    SUM(total_ngn) as gross_revenue_ngn,
    AVG(total_ngn) as avg_order_value_ngn
FROM core.orders
WHERE order_date BETWEEN '2025-01-01' AND '2026-06-30'
GROUP BY DATE_TRUNC('week', order_date)
ORDER BY week_start;

-- Day of week aggregation
SELECT 
    EXTRACT(DOW FROM order_date)::INT as day_of_week,
    TO_CHAR(order_date, 'Day') as day_name,
    COUNT(*) as total_orders,
    COUNT(*) FILTER (WHERE fulfillment_status = 'completed') as completed_orders,
    SUM(total_ngn) as gross_revenue_ngn,
    AVG(total_ngn) as avg_order_value_ngn,
    COUNT(DISTINCT order_date) as num_days
FROM core.orders
WHERE order_date BETWEEN '2025-01-01' AND '2026-06-30'
GROUP BY EXTRACT(DOW FROM order_date), TO_CHAR(order_date, 'Day')
ORDER BY day_of_week;