-- Q002: Monthly Gross Revenue Trend
-- Purpose: Track monthly gross revenue to identify growth patterns
-- Metric: M001 (monthly)
-- Tables: core.orders
-- Business Question: What was the monthly gross revenue trend over the reporting period?

SELECT 
    DATE_TRUNC('month', order_date)::DATE as month_start,
    COUNT(*) as total_orders,
    COUNT(*) FILTER (WHERE fulfillment_status = 'completed') as completed_orders,
    SUM(total_ngn) as gross_revenue_ngn,
    SUM(subtotal_ngn) as subtotal_ngn,
    SUM(delivery_fee_ngn) as delivery_fees_ngn,
    SUM(service_fee_ngn) as service_fees_ngn,
    SUM(discount_ngn) as discounts_ngn,
    AVG(total_ngn) as avg_order_value_ngn,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY total_ngn) as median_order_value_ngn
FROM core.orders
WHERE order_date BETWEEN '2025-01-01' AND '2026-06-30'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month_start;