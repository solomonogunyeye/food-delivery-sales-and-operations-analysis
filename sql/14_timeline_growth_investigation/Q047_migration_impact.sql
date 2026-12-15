-- Q047: Migration Impact Analysis (Nov 8 2025)
-- Purpose: Assess platform migration measurement risk
-- Metric: Pre/post migration comparison, data capture changes
-- Tables: core.orders, staging.website_orders
-- Business Question: How did the Nov 2025 migration affect data capture and reporting?

-- Pre vs Post migration comparison
SELECT 
    CASE WHEN is_post_migration THEN 'post_migration' ELSE 'pre_migration' END as period,
    COUNT(*) as total_orders,
    COUNT(*) FILTER (WHERE fulfillment_status = 'completed') as completed_orders,
    SUM(total_ngn) as gross_revenue_ngn,
    AVG(total_ngn) as avg_order_value_ngn,
    COUNT(DISTINCT channel) as active_channels,
    COUNT(DISTINCT delivery_area_norm) as active_zones,
    COUNT(DISTINCT customer_id) as unique_customers
FROM core.orders
WHERE order_date BETWEEN '2025-10-01' AND '2025-12-31'
GROUP BY CASE WHEN is_post_migration THEN 'post_migration' ELSE 'pre_migration' END;

-- Monthly comparison around migration
SELECT 
    DATE_TRUNC('month', order_date)::DATE as month_start,
    is_post_migration,
    COUNT(*) as total_orders,
    COUNT(*) FILTER (WHERE fulfillment_status = 'completed') as completed_orders,
    SUM(total_ngn) as gross_revenue_ngn,
    AVG(total_ngn) as avg_order_value_ngn,
    COUNT(DISTINCT channel) as channels,
    COUNT(DISTINCT delivery_area_norm) as zones
FROM core.orders
WHERE order_date BETWEEN '2025-10-01' AND '2025-12-31'
GROUP BY DATE_TRUNC('month', order_date), is_post_migration
ORDER BY month_start, is_post_migration;

-- Channel distribution pre/post migration
SELECT 
    is_post_migration,
    channel,
    COUNT(*) as orders,
    COUNT(*) FILTER (WHERE fulfillment_status = 'completed') as completed,
    SUM(total_ngn) as revenue_ngn
FROM core.orders
WHERE order_date BETWEEN '2025-10-01' AND '2025-12-31'
GROUP BY is_post_migration, channel
ORDER BY is_post_migration, channel;

-- Order ID format change
SELECT 
    is_post_migration,
    CASE 
        WHEN order_id ~ '^ORD-\d{6}$' THEN 'OLD_FORMAT'
        WHEN order_id ~ '^ORD-\d{4}-\d{6}$' THEN 'NEW_FORMAT'
        ELSE 'OTHER'
    END as id_format,
    COUNT(*) as count
FROM core.orders
WHERE order_date BETWEEN '2025-10-01' AND '2025-12-31'
GROUP BY is_post_migration, id_format
ORDER BY is_post_migration, count DESC;

-- Status distribution pre/post
SELECT 
    is_post_migration,
    fulfillment_status,
    COUNT(*) as count
FROM core.orders
WHERE order_date BETWEEN '2025-10-01' AND '2025-12-31'
GROUP BY is_post_migration, fulfillment_status
ORDER BY is_post_migration, count DESC;