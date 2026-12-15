-- Q046: Service Fee Impact Analysis (Oct 2025) - Fixed
-- Purpose: Assess service fee revenue impact
-- Metric: Service fee revenue, share of revenue
-- Tables: core.orders
-- Business Question: How did performance change around the service fee introduction (Oct 2025)?

-- Service fee revenue by month
SELECT 
    DATE_TRUNC('month', order_date)::DATE as month_start,
    SUM(service_fee_ngn) as service_fees_ngn,
    SUM(total_ngn) as gross_revenue_ngn,
    SUM(subtotal_ngn) as subtotal_ngn,
    SUM(service_fee_ngn)::numeric / NULLIF(SUM(total_ngn), 0) * 100 as service_fee_pct_of_revenue,
    SUM(service_fee_ngn)::numeric / NULLIF(SUM(subtotal_ngn), 0) * 100 as service_fee_pct_of_subtotal,
    AVG(service_fee_ngn) FILTER (WHERE service_fee_ngn > 0) as avg_service_fee_ngn,
    COUNT(*) FILTER (WHERE service_fee_ngn > 0) as orders_with_service_fee
FROM core.orders
WHERE order_date BETWEEN '2025-09-01' AND '2026-06-30'
  AND is_post_migration = true
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month_start;

-- Service fee by channel
SELECT 
    DATE_TRUNC('month', order_date)::DATE as month_start,
    channel,
    SUM(service_fee_ngn) as service_fees_ngn,
    COUNT(*) as orders,
    AVG(service_fee_ngn) as avg_service_fee
FROM core.orders
WHERE order_date BETWEEN '2025-10-01' AND '2026-06-30'
  AND is_post_migration = true
GROUP BY DATE_TRUNC('month', order_date), channel
ORDER BY month_start, channel;

-- Service fee amount distribution
WITH fee_dist AS (
    SELECT 
        CASE 
            WHEN service_fee_ngn = 0 THEN '0'
            WHEN service_fee_ngn <= 100 THEN '1-100'
            WHEN service_fee_ngn <= 200 THEN '101-200'
            WHEN service_fee_ngn <= 500 THEN '201-500'
            WHEN service_fee_ngn <= 1000 THEN '501-1000'
            ELSE '1000+'
        END as fee_bucket,
        service_fee_ngn
    FROM core.orders
    WHERE is_post_migration = true
)
SELECT 
    fee_bucket,
    COUNT(*) as order_count,
    AVG(service_fee_ngn) as avg_fee
FROM fee_dist
GROUP BY fee_bucket
ORDER BY 
    CASE fee_bucket 
        WHEN '0' THEN 1 WHEN '1-100' THEN 2 WHEN '101-200' THEN 3 
        WHEN '201-500' THEN 4 WHEN '501-1000' THEN 5 ELSE 6 END;