-- Q042: Change Point Detection - Monthly Revenue and Order Volume
-- Purpose: Identify change points in sales time series
-- Metric: Monthly revenue and order volume changes
-- Tables: core.orders
-- Business Question: When did a meaningful sales increase begin?

WITH monthly_metrics AS (
    SELECT 
        DATE_TRUNC('month', order_date)::DATE as month_start,
        COUNT(*) as total_orders,
        COUNT(*) FILTER (WHERE fulfillment_status = 'completed') as completed_orders,
        SUM(total_ngn) as gross_revenue_ngn,
        SUM(subtotal_ngn) as subtotal_ngn,
        SUM(service_fee_ngn) as service_fees_ngn,
        SUM(delivery_fee_ngn) as delivery_fees_ngn,
        SUM(discount_ngn) as discounts_ngn,
        AVG(total_ngn) as avg_order_value_ngn
    FROM core.orders
    WHERE order_date BETWEEN '2025-01-01' AND '2026-06-30'
    GROUP BY DATE_TRUNC('month', order_date)
),
changes AS (
    SELECT 
        month_start,
        total_orders,
        completed_orders,
        gross_revenue_ngn,
        avg_order_value_ngn,
        -- Month-over-month changes
        total_orders - LAG(total_orders) OVER (ORDER BY month_start) as orders_mom_change,
        completed_orders - LAG(completed_orders) OVER (ORDER BY month_start) as completed_mom_change,
        gross_revenue_ngn - LAG(gross_revenue_ngn) OVER (ORDER BY month_start) as revenue_mom_change,
        avg_order_value_ngn - LAG(avg_order_value_ngn) OVER (ORDER BY month_start) as aov_mom_change,
        -- Month-over-month percentage changes
        CASE WHEN LAG(total_orders) OVER (ORDER BY month_start) > 0 
             THEN (total_orders - LAG(total_orders) OVER (ORDER BY month_start))::numeric 
                  / LAG(total_orders) OVER (ORDER BY month_start) * 100 
        END as orders_mom_pct,
        CASE WHEN LAG(completed_orders) OVER (ORDER BY month_start) > 0 
             THEN (completed_orders - LAG(completed_orders) OVER (ORDER BY month_start))::numeric 
                  / LAG(completed_orders) OVER (ORDER BY month_start) * 100 
        END as completed_mom_pct,
        CASE WHEN LAG(gross_revenue_ngn) OVER (ORDER BY month_start) > 0 
             THEN (gross_revenue_ngn - LAG(gross_revenue_ngn) OVER (ORDER BY month_start))::numeric 
                  / LAG(gross_revenue_ngn) OVER (ORDER BY month_start) * 100 
        END as revenue_mom_pct,
        CASE WHEN LAG(avg_order_value_ngn) OVER (ORDER BY month_start) > 0 
             THEN (avg_order_value_ngn - LAG(avg_order_value_ngn) OVER (ORDER BY month_start))::numeric 
                  / LAG(avg_order_value_ngn) OVER (ORDER BY month_start) * 100 
        END as aov_mom_pct
    FROM monthly_metrics
)
SELECT 
    month_start,
    total_orders,
    completed_orders,
    gross_revenue_ngn,
    avg_order_value_ngn,
    orders_mom_change,
    orders_mom_pct,
    completed_mom_change,
    completed_mom_pct,
    revenue_mom_change,
    revenue_mom_pct,
    aov_mom_change,
    aov_mom_pct
FROM changes
ORDER BY month_start;