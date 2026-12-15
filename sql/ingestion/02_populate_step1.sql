-- =============================================================================
-- Populate Core Tables - Step by Step
-- =============================================================================

SET search_path = core, staging, public;

-- =============================================================================
-- 1. Kitchens (independent)
-- =============================================================================
INSERT INTO core.kitchens (kitchen_id, location, opened_date, closed_date, is_active, latitude, longitude)
VALUES 
    ('KIT-001', 'Bodija', '2024-09-15', NULL, true, 7.43, 3.91),
    ('KIT-002', 'Ring Road', '2025-09-15', NULL, true, 7.38, 3.89)
ON CONFLICT (kitchen_id) DO NOTHING;

-- =============================================================================
-- 2. Delivery Zones (independent)
-- =============================================================================
INSERT INTO core.delivery_zones (zone_code, zone_name, kitchen_id, base_fee_ngn, per_km_fee_ngn, effective_from, effective_to)
VALUES 
    ('bodija', 'Bodija', 'KIT-001', 500, 100, '2024-09-15', NULL),
    ('ring_road', 'Ring Road', 'KIT-002', 500, 100, '2025-09-15', NULL),
    ('iwo_road', 'Iwo Road', 'KIT-001', 600, 120, '2024-09-15', NULL),
    ('bashorun', 'Bashorun', 'KIT-001', 600, 120, '2024-09-15', NULL),
    ('agbowo', 'Agbowo', 'KIT-001', 550, 110, '2024-09-15', NULL),
    ('akobo', 'Akobo', 'KIT-001', 600, 120, '2024-09-15', NULL),
    ('oluyole', 'Oluyole', 'KIT-001', 700, 140, '2024-09-15', NULL),
    ('apata', 'Apata', 'KIT-001', 700, 140, '2024-09-15', NULL),
    ('sango', 'Sango', 'KIT-001', 750, 150, '2024-09-15', NULL),
    ('mokola', 'Mokola', 'KIT-001', 600, 120, '2024-09-15', NULL),
    ('dugbe', 'Dugbe', 'KIT-001', 650, 130, '2024-09-15', NULL),
    ('ologuneru', 'Ologuneru', 'KIT-001', 800, 160, '2024-09-15', NULL),
    ('challenge', 'Challenge', 'KIT-001', 600, 120, '2024-09-15', NULL),
    ('jericho', 'Jericho', 'KIT-001', 650, 130, '2024-09-15', NULL),
    ('eleyele', 'Eleyele', 'KIT-001', 650, 130, '2024-09-15', NULL),
    ('ui', 'UI', 'KIT-001', 500, 100, '2024-09-15', NULL),
    ('samonda', 'Samonda', 'KIT-001', 600, 120, '2024-09-15', NULL)
ON CONFLICT (zone_code) DO NOTHING;

-- =============================================================================
-- 3. Products (from menu price history - latest price per item)
-- =============================================================================
INSERT INTO core.products (menu_id, item_name, category, current_price_ngn, is_active, created_at)
SELECT DISTINCT ON (menu_id)
    menu_id, item_name, category, price_ngn::NUMERIC(10,2), true, NOW()
FROM staging.menu_prices WHERE menu_id IS NOT NULL
ORDER BY menu_id, effective_from::DATE DESC
ON CONFLICT (menu_id) DO UPDATE SET
    item_name = EXCLUDED.item_name, category = EXCLUDED.category,
    current_price_ngn = EXCLUDED.current_price_ngn, is_active = EXCLUDED.is_active;

-- =============================================================================
-- 4. Product Price History
-- =============================================================================
INSERT INTO core.product_price_history (menu_id, effective_from, price_ngn, source_file)
SELECT menu_id, effective_from::DATE, price_ngn::NUMERIC(10,2), source_file
FROM staging.menu_prices WHERE menu_id IS NOT NULL AND effective_from IS NOT NULL
ON CONFLICT (menu_id, effective_from) DO UPDATE SET price_ngn = EXCLUDED.price_ngn;

-- =============================================================================
-- 5. Orders from website_orders
-- =============================================================================
INSERT INTO core.orders (
    order_id, order_id_norm, source_order_id, customer_id, channel, order_created_at, order_date,
    kitchen_id, delivery_area_raw, delivery_area_norm, subtotal_ngn, discount_ngn, delivery_fee_ngn,
    service_fee_ngn, total_ngn, payment_method, payment_status, fulfillment_status,
    is_post_migration, source_file, ingestion_batch_id
)
SELECT 
    order_id, order_id, order_id, customer_id, channel,
    CASE WHEN created_at = '' THEN NULL ELSE created_at::TIMESTAMPTZ END,
    CASE WHEN order_date = '' THEN NULL ELSE order_date::DATE END,
    COALESCE(NULLIF(kitchen_id, ''), 'KIT-001'),
    delivery_area, delivery_area_normalized,
    CASE WHEN subtotal = '' THEN 0 ELSE subtotal::NUMERIC(12,2) END,
    CASE WHEN discount = '' THEN 0 ELSE discount::NUMERIC(12,2) END,
    CASE WHEN delivery_fee = '' THEN 0 ELSE delivery_fee::NUMERIC(12,2) END,
    CASE WHEN service_fee = '' THEN 0 ELSE service_fee::NUMERIC(12,2) END,
    CASE WHEN total = '' THEN 0 ELSE total::NUMERIC(12,2) END,
    payment_method,
    CASE WHEN payment_status = 'paid' THEN 'completed' ELSE payment_status END,
    CASE 
        WHEN delivery_status = 'delivered' THEN 'completed'
        WHEN delivery_status IN ('cancelled_customer', 'cancelled_item_unavailable', 'cancelled_platform') THEN 'cancelled'
        WHEN delivery_status IN ('delivery_failed', 'payment_failed') THEN 'failed'
        ELSE delivery_status
    END,
    is_post_migration::BOOLEAN, source_file, ingestion_batch_id
FROM staging.website_orders WHERE order_id IS NOT NULL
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
-- 6. Orders from mobile_orders
-- =============================================================================
INSERT INTO core.orders (
    order_id, order_id_norm, source_order_id, customer_id, channel, order_created_at, order_date,
    kitchen_id, delivery_area_raw, delivery_area_norm, subtotal_ngn, discount_ngn, delivery_fee_ngn,
    service_fee_ngn, total_ngn, payment_method, payment_status, fulfillment_status,
    is_post_migration, source_file, ingestion_batch_id
)
SELECT 
    id, id, id, customer, 'app',
    CASE WHEN created = '' THEN NULL ELSE created::TIMESTAMPTZ END,
    CASE WHEN created = '' THEN NULL ELSE created::DATE END,
    'KIT-001', area, area, 0, 0, 0, 0,
    CASE WHEN total = '' THEN 0 ELSE total::NUMERIC(12,2) END,
    (payment->>'method'),
    CASE WHEN status = 'paid' THEN 'completed' WHEN status = 'failed' THEN 'failed' WHEN status = 'cancelled' THEN 'cancelled' ELSE 'pending' END,
    CASE 
        WHEN status = 'delivered' THEN 'completed'
        WHEN status IN ('cancelled_customer', 'cancelled_item_unavailable', 'cancelled_platform') THEN 'cancelled'
        WHEN status IN ('delivery_failed', 'payment_failed', 'failed') THEN 'failed'
        ELSE 'pending'
    END,
    true, source_file, ingestion_batch_id
FROM staging.mobile_orders WHERE id IS NOT NULL
ON CONFLICT (order_id) DO NOTHING;

-- =============================================================================
-- 7. Customers
-- =============================================================================
WITH customer_sources AS (
    SELECT customer_id, customer_id AS source_customer_id, order_date::TIMESTAMPTZ AS registration_date,
        channel AS source_channel, delivery_area_normalized AS primary_area, order_created_at AS first_seen
    FROM staging.website_orders WHERE customer_id IS NOT NULL
    UNION
    SELECT customer, customer, created::TIMESTAMPTZ, 'app', area, created::TIMESTAMPTZ
    FROM staging.mobile_orders WHERE customer IS NOT NULL
    UNION
    SELECT (customer->>'email'), (customer->>'email'), paid_at::TIMESTAMPTZ, 'paystack', NULL, paid_at::TIMESTAMPTZ
    FROM staging.paystack_payments WHERE customer IS NOT NULL AND (customer->>'email') IS NOT NULL
    UNION
    SELECT (customer->>'email'), (customer->>'email'), created_at::TIMESTAMPTZ, 'flutterwave', NULL, created_at::TIMESTAMPTZ
    FROM staging.flutterwave_payments WHERE customer IS NOT NULL AND (customer->>'email') IS NOT NULL
),
deduped_customers AS (
    SELECT DISTINCT ON (customer_id) customer_id, source_customer_id, registration_date::DATE,
        source_channel, primary_area, first_seen::TIMESTAMPTZ
    FROM customer_sources WHERE customer_id IS NOT NULL ORDER BY customer_id, first_seen
)
INSERT INTO core.customers (customer_id, source_customer_id, registration_date, source_channel, primary_area, first_seen, created_at, updated_at)
SELECT customer_id, source_customer_id, registration_date, source_channel, primary_area, first_seen, NOW(), NOW()
FROM deduped_customers
ON CONFLICT (customer_id) DO UPDATE SET
    source_customer_id = COALESCE(EXCLUDED.source_customer_id, core.customers.source_customer_id),
    registration_date = LEAST(core.customers.registration_date, EXCLUDED.registration_date),
    source_channel = COALESCE(EXCLUDED.source_channel, core.customers.source_channel),
    primary_area = COALESCE(EXCLUDED.primary_area, core.customers.primary_area),
    first_seen = LEAST(core.customers.first_seen, EXCLUDED.first_seen), updated_at = NOW();

-- =============================================================================
-- 8. Products
-- =============================================================================
INSERT INTO core.products (menu_id, item_name, category, current_price_ngn, is_active, created_at)
SELECT DISTINCT ON (menu_id) menu_id, item_name, category, price_ngn::NUMERIC(10,2), true, NOW()
FROM staging.menu_prices WHERE menu_id IS NOT NULL ORDER BY menu_id, effective_from::DATE DESC
ON CONFLICT (menu_id) DO UPDATE SET
    item_name = EXCLUDED.item_name, category = EXCLUDED.category,
    current_price_ngn = EXCLUDED.current_price_ngn, is_active = EXCLUDED.is_active;

-- =============================================================================
-- 9. Product Price History
-- =============================================================================
INSERT INTO core.product_price_history (menu_id, effective_from, price_ngn, source_file)
SELECT menu_id, effective_from::DATE, price_ngn::NUMERIC(10,2), source_file
FROM staging.menu_prices WHERE menu_id IS NOT NULL AND effective_from IS NOT NULL
ON CONFLICT (menu_id, effective_from) DO UPDATE SET price_ngn = EXCLUDED.price_ngn;

-- =============================================================================
-- 10. Order Items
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