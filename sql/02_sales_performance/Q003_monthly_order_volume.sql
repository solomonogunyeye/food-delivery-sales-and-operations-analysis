-- Q003: Monthly Order Volume Trend
-- Purpose: Track monthly order counts to identify volume changes
-- Metric: M008, M009, M010 (monthly)
-- Tables: core.orders
-- Business Question: What was the monthly order volume trend (total and completed)?

SELECT 
    DATE_TRUNC('month', order_date)::DATE as month_start,
    COUNT(*) as total_orders,
    COUNT(*) FILTER (WHERE fulfillment_status = 'completed') as completed_orders,
    COUNT(*) FILTER (WHERE fulfillment_status = 'cancelled') as cancelled_orders,
    COUNT(*) FILTER (WHERE fulfillment_status = 'failed') as failed_orders,
    COUNT(*) FILTER (WHERE fulfillment_status = 'pending') as pending_orders,
    COUNT(*) FILTER (WHERE fulfillment_status = 'completed')::numeric / COUNT(*) as completion_rate
FROM core.orders
WHERE order_date BETWEEN '2025-01-01' AND '2026-06-30'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month_start;