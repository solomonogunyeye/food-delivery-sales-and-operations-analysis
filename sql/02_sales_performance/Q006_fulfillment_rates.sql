-- Q006: Monthly Fulfillment Rates
-- Purpose: Track order fulfillment quality over time
-- Metric: M014, M015, M016 (monthly)
-- Tables: core.orders
-- Business Question: What were the cancellation, refund, and pending rates by month?

SELECT 
    DATE_TRUNC('month', order_date)::DATE as month_start,
    COUNT(*) as total_orders,
    COUNT(*) FILTER (WHERE fulfillment_status = 'completed') as completed,
    COUNT(*) FILTER (WHERE fulfillment_status = 'cancelled') as cancelled,
    COUNT(*) FILTER (WHERE fulfillment_status = 'failed') as failed,
    COUNT(*) FILTER (WHERE fulfillment_status = 'pending') as pending,
    COUNT(*) FILTER (WHERE fulfillment_status = 'completed')::numeric / COUNT(*) as completion_rate,
    COUNT(*) FILTER (WHERE fulfillment_status = 'cancelled')::numeric / COUNT(*) as cancellation_rate,
    COUNT(*) FILTER (WHERE fulfillment_status = 'failed')::numeric / COUNT(*) as failure_rate,
    COUNT(*) FILTER (WHERE fulfillment_status = 'pending')::numeric / COUNT(*) as pending_rate
FROM core.orders
WHERE order_date BETWEEN '2025-01-01' AND '2026-06-30'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month_start;