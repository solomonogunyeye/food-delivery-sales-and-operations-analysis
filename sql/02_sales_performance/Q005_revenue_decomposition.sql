-- Q005: Monthly Revenue Decomposition
-- Purpose: Decompose revenue to understand drivers of growth
-- Metric: M002, M005, M006, M007 (monthly)
-- Tables: core.orders
-- Business Question: What was the revenue decomposition (subtotal, delivery fees, service fees, discounts) by month?

SELECT 
    DATE_TRUNC('month', order_date)::DATE as month_start,
    SUM(subtotal_ngn) as subtotal_ngn,
    SUM(delivery_fee_ngn) as delivery_fees_ngn,
    SUM(service_fee_ngn) as service_fees_ngn,
    SUM(discount_ngn) as discounts_ngn,
    SUM(total_ngn) as gross_revenue_ngn,
    SUM(total_ngn - discount_ngn) as net_revenue_ngn,
    SUM(subtotal_ngn)::numeric / NULLIF(SUM(total_ngn), 0) as subtotal_share,
    SUM(delivery_fee_ngn)::numeric / NULLIF(SUM(total_ngn), 0) as delivery_fee_share,
    SUM(service_fee_ngn)::numeric / NULLIF(SUM(total_ngn), 0) as service_fee_share,
    SUM(discount_ngn)::numeric / NULLIF(SUM(total_ngn), 0) as discount_share
FROM core.orders
WHERE order_date BETWEEN '2025-01-01' AND '2026-06-30'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month_start;