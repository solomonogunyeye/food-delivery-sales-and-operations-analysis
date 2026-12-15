-- Q045: Second Kitchen Opening Impact (Sep 15 2025)
-- Purpose: Assess kitchen expansion impact on sales and operations
-- Metric: Kitchen performance, zone coverage, order routing
-- Tables: core.orders, core.kitchens, core.delivery_zones
-- Business Question: How did performance change around the second kitchen opening (Sep 15 2025)?

-- Kitchen performance (post-migration only, as kitchen_id only available post-migration)
SELECT 
    DATE_TRUNC('month', order_date)::DATE as month_start,
    kitchen_id,
    COUNT(*) as total_orders,
    COUNT(*) FILTER (WHERE fulfillment_status = 'completed') as completed_orders,
    SUM(total_ngn) as gross_revenue_ngn,
    AVG(total_ngn) as avg_order_value_ngn
FROM core.orders
WHERE order_date BETWEEN '2025-11-01' AND '2026-06-30'  -- Post-migration only
  AND kitchen_id IS NOT NULL
GROUP BY DATE_TRUNC('month', order_date), kitchen_id
ORDER BY month_start, kitchen_id;

-- Kitchen share of orders/revenue
SELECT 
    DATE_TRUNC('month', order_date)::DATE as month_start,
    kitchen_id,
    COUNT(*) as orders,
    SUM(total_ngn) as revenue_ngn,
    COUNT(*)::numeric / SUM(COUNT(*)) OVER (PARTITION BY DATE_TRUNC('month', order_date)) as kitchen_order_share,
    SUM(total_ngn)::numeric / SUM(SUM(total_ngn)) OVER (PARTITION BY DATE_TRUNC('month', order_date)) as kitchen_revenue_share
FROM core.orders
WHERE order_date BETWEEN '2025-11-01' AND '2026-06-30'
  AND kitchen_id IS NOT NULL
GROUP BY DATE_TRUNC('month', order_date), kitchen_id
ORDER BY month_start, kitchen_id;

-- Zone coverage by kitchen (pre vs post Sep 2025)
-- Pre-migration: all orders assigned to KIT-001
-- Post-migration: check zone distribution
SELECT 
    CASE 
        WHEN order_date < '2025-09-15' THEN 'pre_kitchen2'
        ELSE 'post_kitchen2'
    END as period,
    kitchen_id,
    delivery_area_norm,
    COUNT(*) as orders,
    SUM(total_ngn) as revenue_ngn
FROM core.orders
WHERE order_date BETWEEN '2025-08-01' AND '2025-11-30'
  AND kitchen_id IS NOT NULL
GROUP BY period, kitchen_id, delivery_area_norm
ORDER BY period, kitchen_id, delivery_area_norm;

-- Zone coverage expansion
SELECT 
    delivery_area_norm,
    MIN(order_date) as first_order_date,
    COUNT(*) as total_orders
FROM core.orders
WHERE delivery_area_norm IS NOT NULL
GROUP BY delivery_area_norm
ORDER BY first_order_date;