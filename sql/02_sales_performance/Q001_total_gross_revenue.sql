-- Q001: Total Gross Revenue Over Reporting Period
-- Purpose: Calculate total gross revenue across all channels for the full reporting period
-- Metric: M001 (Gross Order Value)
-- Tables: core.orders
-- Business Question: What was the total gross revenue over the reporting period (Jan 2025 - Jun 2026)?

SELECT 
    'Total Gross Revenue' as metric,
    SUM(total_ngn) as value_ngn,
    COUNT(*) as order_count,
    MIN(order_date) as period_start,
    MAX(order_date) as period_end
FROM core.orders
WHERE order_date BETWEEN '2025-01-01' AND '2026-06-30';