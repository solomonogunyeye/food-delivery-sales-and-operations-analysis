-- Q049: Statistical Change Point Detection
-- Purpose: Apply statistical methods to detect significant changes in sales time series
-- Metric: CUSUM, rolling averages, structural breaks
-- Tables: core.orders
-- Business Question: Is the observed growth statistically significant?

-- CUSUM (Cumulative Sum) for revenue
WITH daily_revenue AS (
    SELECT 
        order_date,
        SUM(total_ngn) as daily_revenue,
        COUNT(*) as daily_orders
    FROM core.orders
    WHERE order_date BETWEEN '2025-01-01' AND '2026-06-30'
      AND fulfillment_status = 'completed'
    GROUP BY order_date
),
cusum AS (
    SELECT 
        order_date,
        daily_revenue,
        daily_orders,
        AVG(daily_revenue) OVER (ORDER BY order_date ROWS BETWEEN 29 PRECEDING AND CURRENT ROW) as ma30_revenue,
        AVG(daily_orders) OVER (ORDER BY order_date ROWS BETWEEN 29 PRECEDING AND CURRENT ROW) as ma30_orders,
        -- CUSUM for revenue
        SUM(daily_revenue - (SELECT AVG(daily_revenue) FROM daily_revenue)) OVER (ORDER BY order_date) as cusum_revenue,
        SUM(daily_orders - (SELECT AVG(daily_orders) FROM daily_orders)) OVER (ORDER BY order_date) as cusum_orders
    FROM daily_revenue
)
SELECT 
    order_date,
    daily_revenue,
    daily_orders,
    ma30_revenue,
    ma30_orders,
    cusum_revenue,
    cusum_orders
FROM cusum
ORDER BY order_date;

-- Rolling 7-day and 30-day averages for trend detection
WITH daily AS (
    SELECT 
        order_date,
        SUM(total_ngn) as daily_revenue,
        COUNT(*) as daily_orders
    FROM core.orders
    WHERE order_date BETWEEN '2025-01-01' AND '2026-06-30'
      AND fulfillment_status = 'completed'
    GROUP BY order_date
)
SELECT 
    order_date,
    daily_revenue,
    daily_orders,
    AVG(daily_revenue) OVER (ORDER BY order_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) as ma7_revenue,
    AVG(daily_revenue) OVER (ORDER BY order_date ROWS BETWEEN 29 PRECEDING AND CURRENT ROW) as ma30_revenue,
    AVG(daily_orders) OVER (ORDER BY order_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) as ma7_orders,
    AVG(daily_orders) OVER (ORDER BY order_date ROWS BETWEEN 29 PRECEDING AND CURRENT ROW) as ma30_orders
FROM daily
ORDER BY order_date;