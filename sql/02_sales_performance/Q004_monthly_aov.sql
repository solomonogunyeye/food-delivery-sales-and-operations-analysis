-- Q004: Monthly Average Order Value (AOV) Trend
-- Purpose: Track AOV trends to distinguish volume vs value growth
-- Metric: M009 (monthly)
-- Tables: core.orders
-- Business Question: How did average order value (AOV) change month over month?

SELECT 
    DATE_TRUNC('month', order_date)::DATE as month_start,
    AVG(total_ngn) as avg_order_value_ngn,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY total_ngn) as median_order_value_ngn,
    MIN(total_ngn) as min_order_value_ngn,
    MAX(total_ngn) as max_order_value_ngn,
    STDDEV(total_ngn) as stddev_order_value_ngn
FROM core.orders
WHERE order_date BETWEEN '2025-01-01' AND '2026-06-30'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month_start;