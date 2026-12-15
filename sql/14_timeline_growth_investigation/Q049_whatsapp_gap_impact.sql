-- Q049: WhatsApp Gap Impact Analysis
-- Purpose: Quantify the impact of missing WhatsApp orders on growth conclusions
-- Metric: WhatsApp order volume, revenue, channel share
-- Tables: staging.whatsapp_orders_raw
-- Business Question: What is the impact of missing WhatsApp orders on growth conclusions?

-- WhatsApp order volume by month (from raw data)
SELECT 
    DATE_TRUNC('month', (date || ' ' || time)::TIMESTAMP)::DATE as month_start,
    COUNT(*) as whatsapp_orders,
    SUM(amount::numeric) as whatsapp_revenue_ngn,
    AVG(amount::numeric) as avg_order_value_ngn
FROM staging.whatsapp_orders_raw
WHERE (date || ' ' || time)::TIMESTAMP BETWEEN '2025-01-01' AND '2026-06-30'
GROUP BY DATE_TRUNC('month', (date || ' ' || time)::TIMESTAMP)
ORDER BY month_start;

-- Compare WhatsApp vs core orders channel share
SELECT 
    DATE_TRUNC('month', order_date)::DATE as month_start,
    COUNT(*) FILTER (WHERE channel = 'whatsapp') as core_whatsapp_orders,
    SUM(total_ngn) FILTER (WHERE channel = 'whatsapp') as core_whatsapp_revenue
FROM core.orders
WHERE order_date BETWEEN '2025-01-01' AND '2026-06-30'
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month_start;

-- Combined channel view (if WhatsApp raw data parsed)
-- Note: This requires parsing the items column which contains pipe-separated SKU:qty
-- For now, show the raw record count
SELECT 
    DATE_TRUNC('month', (date || ' ' || time)::TIMESTAMP)::DATE as month_start,
    COUNT(*) as raw_records
FROM staging.whatsapp_orders_raw
WHERE (date || ' ' || time)::TIMESTAMP BETWEEN '2025-01-01' AND '2026-06-30'
GROUP BY DATE_TRUNC('month', (date || ' ' || time)::TIMESTAMP)
ORDER BY month_start;