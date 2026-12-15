-- Q044: App Launch Impact Analysis (Apr 2025)
-- Purpose: Assess mobile app launch impact on sales
-- Metric: Channel mix, app orders, customer acquisition
-- Tables: core.orders
-- Business Question: How did performance change around the mobile app launch (Apr 2025)?

-- Monthly channel performance
SELECT 
    DATE_TRUNC('month', order_date)::DATE as month_start,
    channel,
    COUNT(*) as total_orders,
    COUNT(*) FILTER (WHERE fulfillment_status = 'completed') as completed_orders,
    SUM(total_ngn) as gross_revenue_ngn,
    AVG(total_ngn) as avg_order_value_ngn
FROM core.orders
WHERE order_date BETWEEN '2025-01-01' AND '2026-06-30'
GROUP BY DATE_TRUNC('month', order_date), channel
ORDER BY month_start, channel;

-- App channel specific metrics
SELECT 
    DATE_TRUNC('month', order_date)::DATE as month_start,
    COUNT(*) FILTER (WHERE channel = 'app') as app_orders,
    COUNT(*) FILTER (WHERE channel = 'app' AND fulfillment_status = 'completed') as app_completed,
    SUM(total_ngn) FILTER (WHERE channel = 'app') as app_revenue,
    AVG(total_ngn) FILTER (WHERE channel = 'app') as app_aov,
    COUNT(*) FILTER (WHERE channel = 'app')::numeric / COUNT(*) as app_share_orders,
    SUM(total_ngn) FILTER (WHERE channel = 'app')::numeric / SUM(total_ngn) as app_share_revenue
FROM core.orders
WHERE order_date BETWEEN '2025-01-01' AND '2026-06-30'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month_start;

-- App customer analysis (customers who ordered via app)
SELECT 
    DATE_TRUNC('month', order_date)::DATE as month_start,
    COUNT(DISTINCT customer_id) FILTER (WHERE channel = 'app') as app_customers,
    COUNT(DISTINCT customer_id) FILTER (WHERE channel = 'app' AND customer_id IN (
        SELECT customer_id FROM core.orders WHERE channel != 'app'
    )) as app_cross_channel_customers
FROM core.orders
WHERE channel = 'app' AND customer_id IS NOT NULL
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month_start;