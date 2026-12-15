-- Q043: Growth Decomposition - Revenue vs Order Volume vs AOV vs Fees
-- Purpose: Decompose revenue growth into components
-- Metric: Revenue decomposition components
-- Tables: core.orders
-- Business Question: Was the sales increase driven by volume, AOV, fees, or mix?

WITH monthly_base AS (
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
decomposition AS (
    SELECT 
        month_start,
        completed_orders,
        avg_order_value_ngn,
        gross_revenue_ngn,
        subtotal_ngn,
        service_fees_ngn,
        delivery_fees_ngn,
        discounts_ngn,
        FIRST_VALUE(completed_orders) OVER (ORDER BY month_start) as base_orders,
        FIRST_VALUE(avg_order_value_ngn) OVER (ORDER BY month_start) as base_aov,
        FIRST_VALUE(gross_revenue_ngn) OVER (ORDER BY month_start) as base_revenue
    FROM monthly_base
)
SELECT 
    month_start,
    completed_orders,
    avg_order_value_ngn,
    gross_revenue_ngn as actual_revenue,
    base_orders,
    base_aov,
    base_revenue,
    -- Volume effect: what if AOV stayed at baseline but orders changed?
    (completed_orders - base_orders) * base_aov as volume_effect,
    -- AOV effect: what if orders stayed at baseline but AOV changed?
    base_orders * (avg_order_value_ngn - base_aov) as aov_effect,
    -- Interaction effect
    (completed_orders - base_orders) * (avg_order_value_ngn - base_aov) as interaction_effect,
    -- Total change
    gross_revenue_ngn - base_revenue as total_change,
    -- Verify: volume + aov + interaction = total
    ((completed_orders - base_orders) * base_aov) + 
    (base_orders * (avg_order_value_ngn - base_aov)) + 
    ((completed_orders - base_orders) * (avg_order_value_ngn - base_aov)) as decomposed_total
FROM decomposition
ORDER BY month_start;