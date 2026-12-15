-- =============================================================================
-- Populate Orders and Order Items
-- =============================================================================

SET search_path = core, staging, public;

-- =============================================================================
-- 1. Orders from website_orders - deduplicate with DISTINCT ON
-- Normalize delivery_area_norm to lowercase for FK
-- =============================================================================
WITH web_orders_dedup AS (
    SELECT DISTINCT ON (order_id) 
        order_id, order_id, order_id, customer_id, channel,
        CASE WHEN created_at = '' THEN NULL ELSE created_at::TIMESTAMPTZ END AS order_created_at,
        CASE WHEN order_date = '' THEN NULL ELSE order_date::DATE END AS order_date,
        COALESCE(NULLIF(kitchen_id, ''), 'KIT-001') AS kitchen_id,
        delivery_area AS delivery_area_raw,
        LOWER(delivery_area_normalized) AS delivery_area_norm,
        CASE WHEN subtotal = '' THEN 0 ELSE subtotal::NUMERIC(12,2) END AS subtotal_ngn,
        CASE WHEN discount = '' THEN 0 ELSE discount::NUMERIC(12,2) END AS discount_ngn,
        CASE WHEN delivery_fee = '' THEN 0 ELSE delivery_fee::NUMERIC(12,2) END AS delivery_fee_ngn,
        CASE WHEN service_fee = '' THEN 0 ELSE service_fee::NUMERIC(12,2) END AS service_fee_ngn,
        CASE WHEN total = '' THEN 0 ELSE total::NUMERIC(12,2) END AS total_ngn,
        payment_method,
        CASE WHEN payment_status = 'paid' THEN 'completed' ELSE payment_status END AS payment_status,
        CASE 
            WHEN delivery_status = 'delivered' THEN 'completed'
            WHEN delivery_status IN ('cancelled_customer', 'cancelled_item_unavailable', 'cancelled_platform') THEN 'cancelled'
            WHEN delivery_status IN ('delivery_failed', 'payment_failed') THEN 'failed'
            ELSE delivery_status
        END AS fulfillment_status,
        is_post_migration::BOOLEAN, source_file, ingestion_batch_id
    FROM staging.website_orders WHERE order_id IS NOT NULL
    ORDER BY order_id, row_number
)
INSERT INTO core.orders (
    order_id, order_id_norm, source_order_id, customer_id, channel, order_created_at, order_date,
    kitchen_id, delivery_area_raw, delivery_area_norm, subtotal_ngn, discount_ngn, delivery_fee_ngn,
    service_fee_ngn, total_ngn, payment_method, payment_status, fulfillment_status,
    is_post_migration, source_file, ingestion_batch_id
)
SELECT * FROM web_orders_dedup
ON CONFLICT (order_id) DO UPDATE SET
    customer_id = EXCLUDED.customer_id, channel = EXCLUDED.channel,
    order_created_at = EXCLUDED.order_created_at, order_date = EXCLUDED.order_date,
    kitchen_id = EXCLUDED.kitchen_id, delivery_area_raw = EXCLUDED.delivery_area_raw,
    delivery_area_norm = EXCLUDED.delivery_area_norm, subtotal_ngn = EXCLUDED.subtotal_ngn,
    discount_ngn = EXCLUDED.discount_ngn, delivery_fee_ngn = EXCLUDED.delivery_fee_ngn,
    service_fee_ngn = EXCLUDED.service_fee_ngn, total_ngn = EXCLUDED.total_ngn,
    payment_method = EXCLUDED.payment_method, payment_status = EXCLUDED.payment_status,
    fulfillment_status = EXCLUDED.fulfillment_status, is_post_migration = EXCLUDED.is_post_migration,
    source_file = EXCLUDED.source_file, ingestion_batch_id = EXCLUDED.ingestion_batch_id;

-- =============================================================================
-- 2. Orders from mobile_orders - deduplicate
-- =============================================================================
WITH mobile_orders_dedup AS (
    SELECT DISTINCT ON (id)
        id, id, id, customer, 'app',
        CASE WHEN created = '' THEN NULL ELSE created::TIMESTAMPTZ END AS order_created_at,
        CASE WHEN created = '' THEN NULL ELSE created::DATE END AS order_date,
        'KIT-001', area, LOWER(area), 0, 0, 0, 0,
        CASE WHEN total = '' THEN 0 ELSE total::NUMERIC(12,2) END AS total_ngn,
        (payment->>'method') AS payment_method,
        CASE WHEN status = 'paid' THEN 'completed' WHEN status = 'failed' THEN 'failed' WHEN status = 'cancelled' THEN 'cancelled' ELSE 'pending' END AS payment_status,
        CASE 
            WHEN status = 'delivered' THEN 'completed'
            WHEN status IN ('cancelled_customer', 'cancelled_item_unavailable', 'cancelled_platform') THEN 'cancelled'
            WHEN status IN ('delivery_failed', 'payment_failed', 'failed') THEN 'failed'
            ELSE 'pending'
        END AS fulfillment_status,
        true AS is_post_migration, source_file, ingestion_batch_id
    FROM staging.mobile_orders WHERE id IS NOT NULL
    ORDER BY id, row_number
)
INSERT INTO core.orders (
    order_id, order_id_norm, source_order_id, customer_id, channel, order_created_at, order_date,
    kitchen_id, delivery_area_raw, delivery_area_norm, subtotal_ngn, discount_ngn, delivery_fee_ngn,
    service_fee_ngn, total_ngn, payment_method, payment_status, fulfillment_status,
    is_post_migration, source_file, ingestion_batch_id
)
SELECT * FROM mobile_orders_dedup
ON CONFLICT (order_id) DO NOTHING;

-- =============================================================================
-- 3. Order Items
-- =============================================================================
INSERT INTO core.order_items (
    order_id, line_no, menu_id, item_name, category, qty, unit_price_ngn, 
    line_discount_ngn, line_total_ngn, source_file, ingestion_batch_id
)
SELECT oi.order_id, oi.line_no::INTEGER, oi.menu_id, oi.item_name, p.category,
    oi.qty::INTEGER, oi.unit_price::NUMERIC(10,2), oi.line_discount::NUMERIC(10,2),
    oi.line_total::NUMERIC(12,2), oi.source_file, oi.ingestion_batch_id
FROM staging.order_items oi LEFT JOIN core.products p ON oi.menu_id = p.menu_id
WHERE oi.order_id IS NOT NULL AND oi.menu_id IS NOT NULL
ON CONFLICT (order_id, line_no) DO UPDATE SET
    menu_id = EXCLUDED.menu_id, item_name = EXCLUDED.item_name, category = EXCLUDED.category,
    qty = EXCLUDED.qty, unit_price_ngn = EXCLUDED.unit_price_ngn,
    line_discount_ngn = EXCLUDED.line_discount_ngn, line_total_ngn = EXCLUDED.line_total_ngn;