-- Q048: Delivery Fee Revision Impact (Apr 2026)
-- Purpose: Assess delivery fee revision impact
-- Metric: Delivery fee changes, revenue impact
-- Tables: core.orders, core.delivery_zones
-- Business Question: How did performance change around the delivery fee revision (Apr 2026)?

-- Delivery fee by month
SELECT 
    DATE_TRUNC('month', order_date)::DATE as month_start,
    SUM(delivery_fee_ngn) as delivery_fees_ngn,
    SUM(total_ngn) as gross_revenue_ngn,
    SUM(delivery_fee_ngn)::numeric / NULLIF(SUM(total_ngn), 0) * 100 as delivery_fee_pct_of_revenue,
    AVG(delivery_fee_ngn) FILTER (WHERE delivery_fee_ngn > 0) as avg_delivery_fee_ngn
FROM core.orders
WHERE order_date BETWEEN '2026-01-01' AND '2026-06-30'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month_start;

-- Delivery fee by zone (pre/post Apr 2026)
SELECT 
    DATE_TRUNC('month', order_date)::DATE as month_start,
    delivery_area_norm,
    AVG(delivery_fee_ngn) FILTER (WHERE delivery_fee_ngn > 0) as avg_delivery_fee_ngn,
    COUNT(*) as orders
FROM core.orders
WHERE order_date BETWEEN '2026-02-01' AND '2026-06-30'
  AND delivery_fee_ngn > 0
GROUP BY DATE_TRUNC('month', order_date), delivery_area_norm
ORDER BY month_start, delivery_area_norm;

-- Zone-level delivery fee changes (Mar vs May 2026)
WITH mar_fees AS (
    SELECT delivery_area_norm, AVG(delivery_fee_ngn) as avg_fee
    FROM core.orders
    WHERE order_date BETWEEN '2026-03-01' AND '2026-03-31'
      AND delivery_fee_ngn > 0
    GROUP BY delivery_area_norm
),
may_fees AS (
    SELECT delivery_area_norm, AVG(delivery_fee_ngn) as avg_fee
    FROM core.orders
    WHERE order_date BETWEEN '2026-05-01' AND '2026-05-31'
      AND delivery_fee_ngn > 0
    GROUP BY delivery_area_norm
)
SELECT 
    COALESCE(m.delivery_area_norm, y.delivery_area_norm) as zone,
    m.avg_fee as mar_avg_fee,
    y.avg_fee as may_avg_fee,
    y.avg_fee - m.avg_fee as fee_change,
    CASE WHEN m.avg_fee > 0 THEN (y.avg_fee - m.avg_fee) / m.avg_fee * 100 END as pct_change
FROM mar_fees m
FULL JOIN may_fees y ON m.delivery_area_norm = y.delivery_area_norm
ORDER BY pct_change DESC NULLS LAST;