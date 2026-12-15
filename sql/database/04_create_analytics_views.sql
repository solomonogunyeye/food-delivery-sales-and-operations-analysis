-- =============================================================================
-- Analytics Views and Materialised Tables
-- =============================================================================
-- Pre-computed analytical views for common query patterns.
-- These can be materialised for performance in Phase 3+.
-- =============================================================================

SET search_path = analytics, core, public;

-- =============================================================================
-- Daily Sales Summary
-- =============================================================================
CREATE OR REPLACE VIEW analytics.daily_sales AS
SELECT
    o.order_date,
    COUNT(DISTINCT o.order_id) AS order_count,
    COUNT(DISTINCT CASE WHEN o.fulfillment_status = 'completed' THEN o.order_id END) AS completed_orders,
    COUNT(DISTINCT CASE WHEN o.fulfillment_status = 'cancelled' THEN o.order_id END) AS cancelled_orders,
    COUNT(DISTINCT o.customer_id) AS unique_customers,
    SUM(o.subtotal_ngn) AS subtotal_ngn,
    SUM(o.discount_ngn) AS discount_ngn,
    SUM(o.delivery_fee_ngn) AS delivery_fees_ngn,
    SUM(o.service_fee_ngn) AS service_fees_ngn,
    SUM(o.total_ngn) AS gross_revenue_ngn,
    SUM(o.total_ngn - o.discount_ngn) AS net_revenue_ngn,
    AVG(o.total_ngn) AS avg_order_value_ngn,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY o.total_ngn) AS median_order_value_ngn,
    COUNT(DISTINCT o.channel) AS active_channels,
    COUNT(DISTINCT o.kitchen_id) AS active_kitchens
FROM core.orders o
GROUP BY o.order_date
ORDER BY o.order_date;

-- =============================================================================
-- Monthly Sales Summary
-- =============================================================================
CREATE OR REPLACE VIEW analytics.monthly_sales AS
SELECT
    DATE_TRUNC('month', o.order_date)::DATE AS month_start,
    COUNT(DISTINCT o.order_id) AS order_count,
    COUNT(DISTINCT CASE WHEN o.fulfillment_status = 'completed' THEN o.order_id END) AS completed_orders,
    COUNT(DISTINCT CASE WHEN o.fulfillment_status = 'cancelled' THEN o.order_id END) AS cancelled_orders,
    COUNT(DISTINCT o.customer_id) AS unique_customers,
    COUNT(DISTINCT CASE WHEN o.is_post_migration THEN o.order_id END) AS post_migration_orders,
    SUM(o.subtotal_ngn) AS subtotal_ngn,
    SUM(o.discount_ngn) AS discount_ngn,
    SUM(o.delivery_fee_ngn) AS delivery_fees_ngn,
    SUM(o.service_fee_ngn) AS service_fees_ngn,
    SUM(o.total_ngn) AS gross_revenue_ngn,
    SUM(o.total_ngn - o.discount_ngn) AS net_revenue_ngn,
    AVG(o.total_ngn) AS avg_order_value_ngn,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY o.total_ngn) AS median_order_value_ngn,
    COUNT(DISTINCT o.channel) AS active_channels,
    COUNT(DISTINCT o.kitchen_id) AS active_kitchens,
    COUNT(DISTINCT o.delivery_area_norm) AS active_zones
FROM core.orders o
GROUP BY DATE_TRUNC('month', o.order_date)
ORDER BY month_start;

-- =============================================================================
-- Channel Performance
-- =============================================================================
CREATE OR REPLACE VIEW analytics.channel_performance AS
SELECT
    o.channel,
    DATE_TRUNC('month', o.order_date)::DATE AS month_start,
    COUNT(DISTINCT o.order_id) AS order_count,
    COUNT(DISTINCT CASE WHEN o.fulfillment_status = 'completed' THEN o.order_id END) AS completed_orders,
    COUNT(DISTINCT o.customer_id) AS unique_customers,
    SUM(o.total_ngn) AS revenue_ngn,
    AVG(o.total_ngn) AS avg_order_value_ngn,
    SUM(o.service_fee_ngn) AS service_fees_ngn,
    SUM(o.delivery_fee_ngn) AS delivery_fees_ngn,
    SUM(o.discount_ngn) AS discounts_ngn
FROM core.orders o
GROUP BY o.channel, DATE_TRUNC('month', o.order_date)
ORDER BY o.channel, month_start;

-- =============================================================================
-- Kitchen Performance
-- =============================================================================
CREATE OR REPLACE VIEW analytics.kitchen_performance AS
SELECT
    o.kitchen_id,
    k.location AS kitchen_location,
    DATE_TRUNC('month', o.order_date)::DATE AS month_start,
    COUNT(DISTINCT o.order_id) AS order_count,
    COUNT(DISTINCT CASE WHEN o.fulfillment_status = 'completed' THEN o.order_id END) AS completed_orders,
    SUM(o.total_ngn) AS revenue_ngn,
    AVG(o.total_ngn) AS avg_order_value_ngn,
    COUNT(DISTINCT o.delivery_area_norm) AS zones_served
FROM core.orders o
LEFT JOIN core.kitchens k ON o.kitchen_id = k.kitchen_id
WHERE o.kitchen_id IS NOT NULL
GROUP BY o.kitchen_id, k.location, DATE_TRUNC('month', o.order_date)
ORDER BY o.kitchen_id, month_start;

-- =============================================================================
-- Zone Performance
-- =============================================================================
CREATE OR REPLACE VIEW analytics.zone_performance AS
SELECT
    o.delivery_area_norm AS zone_code,
    dz.zone_name,
    DATE_TRUNC('month', o.order_date)::DATE AS month_start,
    COUNT(DISTINCT o.order_id) AS order_count,
    COUNT(DISTINCT CASE WHEN o.fulfillment_status = 'completed' THEN o.order_id END) AS completed_orders,
    COUNT(DISTINCT o.customer_id) AS unique_customers,
    SUM(o.total_ngn) AS revenue_ngn,
    AVG(o.total_ngn) AS avg_order_value_ngn,
    AVG(o.delivery_fee_ngn) AS avg_delivery_fee_ngn,
    COUNT(DISTINCT o.kitchen_id) AS kitchens_serving
FROM core.orders o
LEFT JOIN core.delivery_zones dz ON o.delivery_area_norm = dz.zone_code
WHERE o.delivery_area_norm IS NOT NULL
GROUP BY o.delivery_area_norm, dz.zone_name, DATE_TRUNC('month', o.order_date)
ORDER BY zone_code, month_start;

-- =============================================================================
-- Product Performance
-- =============================================================================
CREATE OR REPLACE VIEW analytics.product_performance AS
SELECT
    oi.menu_id,
    p.item_name,
    p.category,
    DATE_TRUNC('month', o.order_date)::DATE AS month_start,
    SUM(oi.qty) AS total_quantity,
    SUM(oi.line_total_ngn) AS revenue_ngn,
    AVG(oi.unit_price_ngn) AS avg_unit_price_ngn,
    COUNT(DISTINCT oi.order_id) AS order_count,
    COUNT(DISTINCT o.customer_id) AS unique_customers
FROM core.order_items oi
JOIN core.orders o ON oi.order_id = o.order_id
LEFT JOIN core.products p ON oi.menu_id = p.menu_id
GROUP BY oi.menu_id, p.item_name, p.category, DATE_TRUNC('month', o.order_date)
ORDER BY oi.menu_id, month_start;

-- =============================================================================
-- Customer Cohorts (by first order month)
-- =============================================================================
CREATE OR REPLACE VIEW analytics.customer_cohorts AS
WITH first_orders AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', MIN(order_date))::DATE AS cohort_month
    FROM core.orders
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
),
customer_orders AS (
    SELECT
        f.cohort_month,
        f.customer_id,
        o.order_date,
        DATE_TRUNC('month', o.order_date)::DATE AS order_month,
        EXTRACT(MONTH FROM AGE(o.order_date, f.cohort_month))::INTEGER AS month_number,
        o.order_id,
        o.total_ngn
    FROM first_orders f
    JOIN core.orders o ON f.customer_id = o.customer_id
)
SELECT
    cohort_month,
    order_month,
    month_number,
    COUNT(DISTINCT customer_id) AS active_customers,
    COUNT(DISTINCT order_id) AS order_count,
    SUM(total_ngn) AS revenue_ngn
FROM customer_orders
GROUP BY cohort_month, order_month, month_number
ORDER BY cohort_month, month_number;

-- =============================================================================
-- Payment Reconciliation
-- =============================================================================
CREATE OR REPLACE VIEW analytics.payment_reconciliation AS
SELECT
    o.order_id,
    o.order_date,
    o.channel,
    o.total_ngn AS order_total_ngn,
    o.payment_status AS order_payment_status,
    o.fulfillment_status,
    p.payment_id,
    p.provider,
    p.channel AS payment_channel,
    p.amount_ngn AS payment_amount_ngn,
    p.fee_ngn AS payment_fee_ngn,
    p.status AS payment_status,
    p.payment_completed_at,
    CASE
        WHEN p.amount_ngn = o.total_ngn THEN 'matched'
        WHEN p.amount_ngn > o.total_ngn THEN 'overpayment'
        WHEN p.amount_ngn < o.total_ngn THEN 'underpayment'
        ELSE 'no_payment'
    END AS reconciliation_status,
    (p.amount_ngn - o.total_ngn) AS amount_difference_ngn
FROM core.orders o
LEFT JOIN core.payments p ON o.order_id = p.order_id
ORDER BY o.order_date, o.order_id;

-- =============================================================================
-- Delivery Performance
-- =============================================================================
CREATE OR REPLACE VIEW analytics.delivery_performance AS
SELECT
    d.rider_id,
    r.vehicle_type,
    DATE_TRUNC('month', d.delivered_at)::DATE AS month_start,
    COUNT(d.delivery_id) AS delivery_count,
    COUNT(CASE WHEN d.outcome = 'completed' THEN 1 END) AS completed_deliveries,
    AVG(d.distance_km) AS avg_distance_km,
    AVG(d.actual_min) AS avg_actual_min,
    AVG(d.estimated_min) AS avg_estimated_min,
    AVG(d.actual_min - d.estimated_min) AS avg_delay_min,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY d.actual_min) AS median_actual_min,
    COUNT(CASE WHEN d.outcome != 'completed' THEN 1 END) AS failed_deliveries
FROM core.deliveries d
LEFT JOIN core.riders r ON d.rider_id = r.rider_id
WHERE d.delivered_at IS NOT NULL
GROUP BY d.rider_id, r.vehicle_type, DATE_TRUNC('month', d.delivered_at)
ORDER BY d.rider_id, month_start;

-- =============================================================================
-- Refund Analysis
-- =============================================================================
CREATE OR REPLACE VIEW analytics.refund_analysis AS
SELECT
    DATE_TRUNC('month', r.requested_at)::DATE AS month_start,
    r.reason,
    r.status,
    COUNT(r.refund_id) AS refund_count,
    SUM(r.amount_ngn) AS total_refund_ngn,
    AVG(r.amount_ngn) AS avg_refund_ngn,
    COUNT(DISTINCT r.customer_id) AS unique_customers_refunded,
    COUNT(DISTINCT r.order_id) AS orders_with_refunds
FROM core.refunds r
GROUP BY DATE_TRUNC('month', r.requested_at), r.reason, r.status
ORDER BY month_start, refund_count DESC;

-- =============================================================================
-- Promo Effectiveness
-- =============================================================================
CREATE OR REPLACE VIEW analytics.promo_effectiveness AS
SELECT
    pr.promo_code,
    c.campaign_name,
    c.channel AS campaign_channel,
    DATE_TRUNC('month', pr.redeemed_at::TIMESTAMP)::DATE AS month_start,
    COUNT(pr.promo_code) AS redemptions,
    SUM(pr.discount_value::NUMERIC) AS total_discount_ngn,
    AVG(pr.discount_value::NUMERIC) AS avg_discount_ngn,
    COUNT(DISTINCT pr.customer_id) AS unique_customers
FROM staging.promo_redemptions pr
LEFT JOIN core.campaigns c ON pr.campaign_id = c.campaign_id
WHERE pr.redeemed_at IS NOT NULL
GROUP BY pr.promo_code, c.campaign_name, c.channel, DATE_TRUNC('month', pr.redeemed_at::TIMESTAMP)
ORDER BY pr.promo_code, month_start;

-- =============================================================================
-- Weekly Sales (for salary date analysis)
-- =============================================================================
CREATE OR REPLACE VIEW analytics.weekly_sales AS
SELECT
    DATE_TRUNC('week', o.order_date)::DATE AS week_start,
    EXTRACT(DOW FROM o.order_date)::INTEGER AS day_of_week,  -- 0=Sun, 6=Sat
    COUNT(DISTINCT o.order_id) AS order_count,
    SUM(o.total_ngn) AS revenue_ngn,
    AVG(o.total_ngn) AS avg_order_value_ngn
FROM core.orders o
GROUP BY DATE_TRUNC('week', o.order_date), EXTRACT(DOW FROM o.order_date)
ORDER BY week_start, day_of_week;

-- =============================================================================
-- Migration Impact View
-- =============================================================================
CREATE OR REPLACE VIEW analytics.migration_impact AS
SELECT
    'pre_migration' AS period,
    COUNT(DISTINCT order_id) AS order_count,
    SUM(total_ngn) AS revenue_ngn,
    AVG(total_ngn) AS avg_order_value_ngn,
    COUNT(DISTINCT customer_id) AS unique_customers,
    COUNT(DISTINCT delivery_area_norm) AS zones
FROM core.orders
WHERE is_post_migration = false
UNION ALL
SELECT
    'post_migration' AS period,
    COUNT(DISTINCT order_id) AS order_count,
    SUM(total_ngn) AS revenue_ngn,
    AVG(total_ngn) AS avg_order_value_ngn,
    COUNT(DISTINCT customer_id) AS unique_customers,
    COUNT(DISTINCT delivery_area_norm) AS zones
FROM core.orders
WHERE is_post_migration = true;

-- =============================================================================
-- Service Fee Impact
-- =============================================================================
CREATE OR REPLACE VIEW analytics.service_fee_impact AS
SELECT
    DATE_TRUNC('month', order_date)::DATE AS month_start,
    SUM(CASE WHEN is_post_migration THEN service_fee_ngn ELSE 0 END) AS service_fees_ngn,
    SUM(CASE WHEN is_post_migration THEN total_ngn ELSE 0 END) AS post_migration_revenue_ngn,
    SUM(CASE WHEN is_post_migration THEN subtotal_ngn ELSE 0 END) AS post_migration_subtotal_ngn,
    CASE 
        WHEN SUM(CASE WHEN is_post_migration THEN total_ngn ELSE 0 END) > 0
        THEN SUM(CASE WHEN is_post_migration THEN service_fee_ngn ELSE 0 END) / SUM(CASE WHEN is_post_migration THEN total_ngn ELSE 0 END) * 100
        ELSE 0
    END AS service_fee_pct_of_revenue
FROM core.orders
WHERE is_post_migration = true
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month_start;

-- =============================================================================
-- Verify views created
-- =============================================================================
SELECT table_schema, table_name 
FROM information_schema.views 
WHERE table_schema = 'analytics'
ORDER BY table_name;