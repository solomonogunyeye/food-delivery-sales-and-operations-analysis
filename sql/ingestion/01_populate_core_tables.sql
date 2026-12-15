-- =============================================================================
-- Core Table Population from Staging (Final Corrected Version)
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
    menu_id,
    item_name,
    category,
    price_ngn::NUMERIC(10,2) AS current_price_ngn,
    true,
    NOW()
FROM staging.menu_prices
WHERE menu_id IS NOT NULL
ORDER BY menu_id, effective_from::DATE DESC
ON CONFLICT (menu_id) DO UPDATE SET
    item_name = EXCLUDED.item_name,
    category = EXCLUDED.category,
    current_price_ngn = EXCLUDED.current_price_ngn,
    is_active = EXCLUDED.is_active;

-- =============================================================================
-- 4. Product Price History
-- =============================================================================
INSERT INTO core.product_price_history (menu_id, effective_from, price_ngn, source_file)
SELECT 
    menu_id,
    effective_from::DATE,
    price_ngn::NUMERIC(10,2),
    source_file
FROM staging.menu_prices
WHERE menu_id IS NOT NULL AND effective_from IS NOT NULL
ON CONFLICT (menu_id, effective_from) DO UPDATE SET
    price_ngn = EXCLUDED.price_ngn,
    source_file = EXCLUDED.source_file;

-- =============================================================================
-- 5. Orders (from website_orders staging) - FIRST PASS
-- =============================================================================
INSERT INTO core.orders (
    order_id, order_id_norm, source_order_id, customer_id, channel, order_created_at, order_date,
    kitchen_id, delivery_area_raw, delivery_area_norm, subtotal_ngn, discount_ngn, delivery_fee_ngn,
    service_fee_ngn, total_ngn, payment_method, payment_status, fulfillment_status,
    is_post_migration, source_file, ingestion_batch_id
)
SELECT 
    order_id,
    order_id AS order_id_norm,
    order_id AS source_order_id,
    customer_id,
    channel,
    CASE WHEN created_at = '' THEN NULL ELSE created_at::TIMESTAMPTZ END AS order_created_at,
    CASE WHEN order_date = '' THEN NULL ELSE order_date::DATE END AS order_date,
    COALESCE(NULLIF(kitchen_id, ''), 'KIT-001') AS kitchen_id,
    delivery_area AS delivery_area_raw,
    delivery_area_normalized AS delivery_area_norm,
    CASE WHEN subtotal = '' THEN 0 ELSE subtotal::NUMERIC(12,2) END AS subtotal_ngn,
    CASE WHEN discount = '' THEN 0 ELSE discount::NUMERIC(12,2) END AS discount_ngn,
    CASE WHEN delivery_fee = '' THEN 0 ELSE delivery_fee::NUMERIC(12,2) END AS delivery_fee_ngn,
    CASE WHEN service_fee = '' THEN 0 ELSE service_fee::NUMERIC(12,2) END AS service_fee_ngn,
    CASE WHEN total = '' THEN 0 ELSE total::NUMERIC(12,2) END AS total_ngn,
    payment_method,
    CASE 
        WHEN payment_status = 'paid' THEN 'completed'
        ELSE payment_status
    END AS payment_status,
    CASE 
        WHEN delivery_status = 'delivered' THEN 'completed'
        WHEN delivery_status IN ('cancelled_customer', 'cancelled_item_unavailable', 'cancelled_platform') THEN 'cancelled'
        WHEN delivery_status = 'delivery_failed' THEN 'failed'
        WHEN delivery_status = 'payment_failed' THEN 'failed'
        ELSE delivery_status
    END AS fulfillment_status,
    is_post_migration::BOOLEAN,
    source_file,
    ingestion_batch_id
FROM staging.website_orders
WHERE order_id IS NOT NULL
ON CONFLICT (order_id) DO UPDATE SET
    customer_id = EXCLUDED.customer_id,
    channel = EXCLUDED.channel,
    order_created_at = EXCLUDED.order_created_at,
    order_date = EXCLUDED.order_date,
    kitchen_id = EXCLUDED.kitchen_id,
    delivery_area_raw = EXCLUDED.delivery_area_raw,
    delivery_area_norm = EXCLUDED.delivery_area_norm,
    subtotal_ngn = EXCLUDED.subtotal_ngn,
    discount_ngn = EXCLUDED.discount_ngn,
    delivery_fee_ngn = EXCLUDED.delivery_fee_ngn,
    service_fee_ngn = EXCLUDED.service_fee_ngn,
    total_ngn = EXCLUDED.total_ngn,
    payment_method = EXCLUDED.payment_method,
    payment_status = EXCLUDED.payment_status,
    fulfillment_status = EXCLUDED.fulfillment_status,
    is_post_migration = EXCLUDED.is_post_migration,
    source_file = EXCLUDED.source_file,
    ingestion_batch_id = EXCLUDED.ingestion_batch_id;

-- =============================================================================
-- 6. Orders (from mobile_orders staging)
-- =============================================================================
INSERT INTO core.orders (
    order_id, order_id_norm, source_order_id, customer_id, channel, order_created_at, order_date,
    kitchen_id, delivery_area_raw, delivery_area_norm, subtotal_ngn, discount_ngn, delivery_fee_ngn,
    service_fee_ngn, total_ngn, payment_method, payment_status, fulfillment_status,
    is_post_migration, source_file, ingestion_batch_id
)
SELECT 
    id AS order_id,
    id AS order_id_norm,
    id AS source_order_id,
    customer AS customer_id,
    'app' AS channel,
    CASE WHEN created = '' THEN NULL ELSE created::TIMESTAMPTZ END AS order_created_at,
    CASE WHEN created = '' THEN NULL ELSE created::DATE END AS order_date,
    'KIT-001' AS kitchen_id,
    area AS delivery_area_raw,
    area AS delivery_area_norm,
    0 AS subtotal_ngn,
    0 AS discount_ngn,
    0 AS delivery_fee_ngn,
    0 AS service_fee_ngn,
    CASE WHEN total = '' THEN 0 ELSE total::NUMERIC(12,2) END AS total_ngn,
    (payment->>'method') AS payment_method,
    CASE 
        WHEN status = 'paid' THEN 'completed'
        WHEN status = 'failed' THEN 'failed'
        WHEN status = 'cancelled' THEN 'cancelled'
        ELSE 'pending'
    END AS payment_status,
    CASE 
        WHEN status = 'delivered' THEN 'completed'
        WHEN status IN ('cancelled_customer', 'cancelled_item_unavailable', 'cancelled_platform') THEN 'cancelled'
        WHEN status IN ('delivery_failed', 'payment_failed', 'failed') THEN 'failed'
        ELSE 'pending'
    END AS fulfillment_status,
    true AS is_post_migration,
    source_file,
    ingestion_batch_id
FROM staging.mobile_orders
WHERE id IS NOT NULL
ON CONFLICT (order_id) DO NOTHING;

-- =============================================================================
-- 7. Customers (build from all sources)
-- =============================================================================
WITH customer_sources AS (
    -- From website orders
    SELECT 
        customer_id AS customer_id,
        customer_id AS source_customer_id,
        order_date::TIMESTAMPTZ AS registration_date,
        channel AS source_channel,
        delivery_area_normalized AS primary_area,
        order_created_at AS first_seen
    FROM staging.website_orders
    WHERE customer_id IS NOT NULL
    
    UNION
    
    -- From mobile orders
    SELECT 
        customer AS customer_id,
        customer AS source_customer_id,
        created::TIMESTAMPTZ AS registration_date,
        'app' AS source_channel,
        area AS primary_area,
        created::TIMESTAMPTZ AS first_seen
    FROM staging.mobile_orders
    WHERE customer IS NOT NULL
    
    UNION
    
    -- From Paystack payments
    SELECT 
        (customer->>'email') AS customer_id,
        (customer->>'email') AS source_customer_id,
        paid_at::TIMESTAMPTZ AS registration_date,
        'paystack' AS source_channel,
        NULL AS primary_area,
        paid_at::TIMESTAMPTZ AS first_seen
    FROM staging.paystack_payments
    WHERE customer IS NOT NULL AND (customer->>'email') IS NOT NULL
    
    UNION
    
    -- From Flutterwave payments
    SELECT 
        (customer->>'email') AS customer_id,
        (customer->>'email') AS source_customer_id,
        created_at::TIMESTAMPTZ AS registration_date,
        'flutterwave' AS source_channel,
        NULL AS primary_area,
        created_at::TIMESTAMPTZ AS first_seen
    FROM staging.flutterwave_payments
    WHERE customer IS NOT NULL AND (customer->>'email') IS NOT NULL
),
deduped_customers AS (
    SELECT DISTINCT ON (customer_id)
        customer_id,
        source_customer_id,
        registration_date::DATE,
        source_channel,
        primary_area,
        first_seen::TIMESTAMPTZ
    FROM customer_sources
    WHERE customer_id IS NOT NULL
    ORDER BY customer_id, first_seen
)
INSERT INTO core.customers (customer_id, source_customer_id, registration_date, source_channel, primary_area, first_seen, created_at, updated_at)
SELECT 
    customer_id,
    source_customer_id,
    registration_date,
    source_channel,
    primary_area,
    first_seen,
    NOW(),
    NOW()
FROM deduped_customers
ON CONFLICT (customer_id) DO UPDATE SET
    source_customer_id = COALESCE(EXCLUDED.source_customer_id, core.customers.source_customer_id),
    registration_date = LEAST(core.customers.registration_date, EXCLUDED.registration_date),
    source_channel = COALESCE(EXCLUDED.source_channel, core.customers.source_channel),
    primary_area = COALESCE(EXCLUDED.primary_area, core.customers.primary_area),
    first_seen = LEAST(core.customers.first_seen, EXCLUDED.first_seen),
    updated_at = NOW();

-- =============================================================================
-- 8. Products (from menu price history - latest price per item)
-- =============================================================================
INSERT INTO core.products (menu_id, item_name, category, current_price_ngn, is_active, created_at)
SELECT DISTINCT ON (menu_id)
    menu_id,
    item_name,
    category,
    price_ngn::NUMERIC(10,2) AS current_price_ngn,
    true,
    NOW()
FROM staging.menu_prices
WHERE menu_id IS NOT NULL
ORDER BY menu_id, effective_from::DATE DESC
ON CONFLICT (menu_id) DO UPDATE SET
    item_name = EXCLUDED.item_name,
    category = EXCLUDED.category,
    current_price_ngn = EXCLUDED.current_price_ngn,
    is_active = EXCLUDED.is_active;

-- =============================================================================
-- 9. Product Price History
-- =============================================================================
INSERT INTO core.product_price_history (menu_id, effective_from, price_ngn, source_file)
SELECT 
    menu_id,
    effective_from::DATE,
    price_ngn::NUMERIC(10,2),
    source_file
FROM staging.menu_prices
WHERE menu_id IS NOT NULL AND effective_from IS NOT NULL
ON CONFLICT (menu_id, effective_from) DO UPDATE SET
    price_ngn = EXCLUDED.price_ngn,
    source_file = EXCLUDED.source_file;

-- =============================================================================
-- 10. Order Items (from order_items staging)
-- =============================================================================
INSERT INTO core.order_items (
    order_id, line_no, menu_id, item_name, category, qty, unit_price_ngn, 
    line_discount_ngn, line_total_ngn, source_file, ingestion_batch_id
)
SELECT 
    oi.order_id,
    oi.line_no::INTEGER,
    oi.menu_id,
    oi.item_name,
    p.category,
    oi.qty::INTEGER,
    oi.unit_price::NUMERIC(10,2),
    oi.line_discount::NUMERIC(10,2),
    oi.line_total::NUMERIC(12,2),
    oi.source_file,
    oi.ingestion_batch_id
FROM staging.order_items oi
LEFT JOIN core.products p ON oi.menu_id = p.menu_id
WHERE oi.order_id IS NOT NULL AND oi.menu_id IS NOT NULL
ON CONFLICT (order_id, line_no) DO UPDATE SET
    menu_id = EXCLUDED.menu_id,
    item_name = EXCLUDED.item_name,
    category = EXCLUDED.category,
    qty = EXCLUDED.qty,
    unit_price_ngn = EXCLUDED.unit_price_ngn,
    line_discount_ngn = EXCLUDED.line_discount_ngn,
    line_total_ngn = EXCLUDED.line_total_ngn;

-- =============================================================================
-- 11. Payments - Paystack
-- =============================================================================
INSERT INTO core.payments (order_id, payment_ref, provider, channel, amount_ngn, fee_ngn, status, 
    payment_initiated_at, payment_completed_at, currency, source_file, ingestion_batch_id)
SELECT 
    order_ref AS order_id,
    reference AS payment_ref,
    'paystack' AS provider,
    channel,
    amount::NUMERIC(12,2) AS amount_ngn,
    fees::NUMERIC(10,2) AS fee_ngn,
    CASE 
        WHEN status = 'paid' THEN 'completed'
        ELSE status
    END AS status,
    CASE WHEN paid_at = '' THEN NULL ELSE paid_at::TIMESTAMPTZ END AS payment_initiated_at,
    CASE WHEN paid_at = '' THEN NULL ELSE paid_at::TIMESTAMPTZ END AS payment_completed_at,
    'NGN' AS currency,
    source_file,
    ingestion_batch_id
FROM staging.paystack_payments
WHERE order_ref IS NOT NULL AND reference IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 12. Payments - Flutterwave
-- =============================================================================
INSERT INTO core.payments (order_id, payment_ref, provider, channel, amount_ngn, fee_ngn, status,
    payment_initiated_at, payment_completed_at, currency, source_file, ingestion_batch_id)
SELECT 
    tx_ref AS order_id,
    flw_ref AS payment_ref,
    'flutterwave' AS provider,
    (customer->>'channel') AS channel,
    amount::NUMERIC(12,2) AS amount_ngn,
    app_fee::NUMERIC(10,2) AS fee_ngn,
    CASE 
        WHEN status = 'paid' THEN 'completed'
        ELSE status
    END AS status,
    CASE WHEN created_at = '' THEN NULL ELSE created_at::TIMESTAMPTZ END AS payment_initiated_at,
    CASE WHEN created_at = '' THEN NULL ELSE created_at::TIMESTAMPTZ END AS payment_completed_at,
    'NGN' AS currency,
    source_file,
    ingestion_batch_id
FROM staging.flutterwave_payments
WHERE tx_ref IS NOT NULL AND flw_ref IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 13. Payments - POS
-- =============================================================================
INSERT INTO core.payments (order_id, payment_ref, provider, channel, amount_ngn, fee_ngn, status,
    payment_initiated_at, payment_completed_at, currency, source_file, ingestion_batch_id)
SELECT 
    NULL AS order_id,
    rrn AS payment_ref,
    'pos' AS provider,
    'pos' AS channel,
    amount::NUMERIC(12,2) AS amount_ngn,
    0 AS fee_ngn,
    status,
    CASE WHEN transactiondate = '' THEN NULL ELSE transactiondate::TIMESTAMPTZ END AS payment_initiated_at,
    CASE WHEN transactiondate = '' THEN NULL ELSE transactiondate::TIMESTAMPTZ END AS payment_completed_at,
    'NGN' AS currency,
    source_file,
    ingestion_batch_id
FROM staging.pos_payments
WHERE rrn IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 14. Payments - Bank Transfers
-- =============================================================================
INSERT INTO core.payments (order_id, payment_ref, provider, channel, amount_ngn, fee_ngn, status,
    payment_initiated_at, payment_completed_at, currency, source_file, ingestion_batch_id)
SELECT 
    order_ref AS order_id,
    NULL AS payment_ref,
    'bank' AS provider,
    'transfer' AS channel,
    amount_collected::NUMERIC(12,2) AS amount_ngn,
    0 AS fee_ngn,
    'completed' AS status,
    CASE WHEN date = '' THEN NULL ELSE date::TIMESTAMPTZ END AS payment_initiated_at,
    CASE WHEN remitted_on = '' THEN NULL ELSE remitted_on::TIMESTAMPTZ END AS payment_completed_at,
    'NGN' AS currency,
    source_file,
    ingestion_batch_id
FROM staging.bank_transfers
WHERE order_ref IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 15. Refunds
-- =============================================================================
INSERT INTO core.refunds (order_id, customer_id, amount_ngn, reason, status, requested_at, processed_at, 
    method, approved_by, source_file, ingestion_batch_id)
SELECT 
    order_ref AS order_id,
    customer_id,
    amount::NUMERIC(12,2) AS amount_ngn,
    reason,
    status,
    CASE WHEN requested_on = '' THEN NULL ELSE requested_on::TIMESTAMPTZ END AS requested_at,
    CASE WHEN processed_on = '' THEN NULL ELSE processed_on::TIMESTAMPTZ END AS processed_at,
    method,
    approved_by,
    source_file,
    ingestion_batch_id
FROM staging.refunds
WHERE order_ref IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 16. Customers (build from all sources) - AFTER orders exist for FK
-- =============================================================================
WITH customer_sources AS (
    SELECT customer_id AS customer_id, customer_id AS source_customer_id,
        order_date::TIMESTAMPTZ AS registration_date, channel AS source_channel,
        delivery_area_normalized AS primary_area, order_created_at AS first_seen
    FROM staging.website_orders WHERE customer_id IS NOT NULL
    UNION
    SELECT customer AS customer_id, customer AS source_customer_id,
        created::TIMESTAMPTZ AS registration_date, 'app' AS source_channel,
        area AS primary_area, created::TIMESTAMPTZ AS first_seen
    FROM staging.mobile_orders WHERE customer IS NOT NULL
    UNION
    SELECT (customer->>'email') AS customer_id, (customer->>'email') AS source_customer_id,
        paid_at::TIMESTAMPTZ AS registration_date, 'paystack' AS source_channel,
        NULL AS primary_area, paid_at::TIMESTAMPTZ AS first_seen
    FROM staging.paystack_payments WHERE customer IS NOT NULL AND (customer->>'email') IS NOT NULL
    UNION
    SELECT (customer->>'email') AS customer_id, (customer->>'email') AS source_customer_id,
        created_at::TIMESTAMPTZ AS registration_date, 'flutterwave' AS source_channel,
        NULL AS primary_area, created_at::TIMESTAMPTZ AS first_seen
    FROM staging.flutterwave_payments WHERE customer IS NOT NULL AND (customer->>'email') IS NOT NULL
),
deduped_customers AS (
    SELECT DISTINCT ON (customer_id)
        customer_id, source_customer_id, registration_date::DATE, source_channel,
        primary_area, first_seen::TIMESTAMPTZ
    FROM customer_sources WHERE customer_id IS NOT NULL
    ORDER BY customer_id, first_seen
)
INSERT INTO core.customers (customer_id, source_customer_id, registration_date, source_channel, primary_area, first_seen, created_at, updated_at)
SELECT customer_id, source_customer_id, registration_date, source_channel, primary_area, first_seen, NOW(), NOW()
FROM deduped_customers
ON CONFLICT (customer_id) DO UPDATE SET
    source_customer_id = COALESCE(EXCLUDED.source_customer_id, core.customers.source_customer_id),
    registration_date = LEAST(core.customers.registration_date, EXCLUDED.registration_date),
    source_channel = COALESCE(EXCLUDED.source_channel, core.customers.source_channel),
    primary_area = COALESCE(EXCLUDED.primary_area, core.customers.primary_area),
    first_seen = LEAST(core.customers.first_seen, EXCLUDED.first_seen),
    updated_at = NOW();

-- =============================================================================
-- 17. Products (from menu price history)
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
-- 18. Product Price History
-- =============================================================================
INSERT INTO core.product_price_history (menu_id, effective_from, price_ngn, source_file)
SELECT menu_id, effective_from::DATE, price_ngn::NUMERIC(10,2), source_file
FROM staging.menu_prices WHERE menu_id IS NOT NULL AND effective_from IS NOT NULL
ON CONFLICT (menu_id, effective_from) DO UPDATE SET
    price_ngn = EXCLUDED.price_ngn, source_file = EXCLUDED.source_file;

-- =============================================================================
-- 19. Order Items
-- =============================================================================
INSERT INTO core.order_items (
    order_id, line_no, menu_id, item_name, category, qty, unit_price_ngn, 
    line_discount_ngn, line_total_ngn, source_file, ingestion_batch_id
)
SELECT 
    oi.order_id, oi.line_no::INTEGER, oi.menu_id, oi.item_name,
    p.category, oi.qty::INTEGER, oi.unit_price::NUMERIC(10,2),
    oi.line_discount::NUMERIC(10,2), oi.line_total::NUMERIC(12,2),
    oi.source_file, oi.ingestion_batch_id
FROM staging.order_items oi
LEFT JOIN core.products p ON oi.menu_id = p.menu_id
WHERE oi.order_id IS NOT NULL AND oi.menu_id IS NOT NULL
ON CONFLICT (order_id, line_no) DO UPDATE SET
    menu_id = EXCLUDED.menu_id, item_name = EXCLUDED.item_name,
    category = EXCLUDED.category, qty = EXCLUDED.qty,
    unit_price_ngn = EXCLUDED.unit_price_ngn, line_discount_ngn = EXCLUDED.line_discount_ngn,
    line_total_ngn = EXCLUDED.line_total_ngn;

-- =============================================================================
-- 14. Payments - Paystack
-- =============================================================================
INSERT INTO core.payments (order_id, payment_ref, provider, channel, amount_ngn, fee_ngn, status, 
    payment_initiated_at, payment_completed_at, currency, source_file, ingestion_batch_id)
SELECT 
    order_ref AS order_id, reference AS payment_ref, 'paystack' AS provider, channel,
    amount::NUMERIC(12,2) AS amount_ngn, fees::NUMERIC(10,2) AS fee_ngn,
    CASE WHEN status = 'paid' THEN 'completed' ELSE status END AS status,
    CASE WHEN paid_at = '' THEN NULL ELSE paid_at::TIMESTAMPTZ END AS payment_initiated_at,
    CASE WHEN paid_at = '' THEN NULL ELSE paid_at::TIMESTAMPTZ END AS payment_completed_at,
    'NGN' AS currency, source_file, ingestion_batch_id
FROM staging.paystack_payments WHERE order_ref IS NOT NULL AND reference IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 15. Payments - Flutterwave
-- =============================================================================
INSERT INTO core.payments (order_id, payment_ref, provider, channel, amount_ngn, fee_ngn, status,
    payment_initiated_at, payment_completed_at, currency, source_file, ingestion_batch_id)
SELECT 
    tx_ref AS order_id, flw_ref AS payment_ref, 'flutterwave' AS provider,
    (customer->>'channel') AS channel, amount::NUMERIC(12,2) AS amount_ngn,
    app_fee::NUMERIC(10,2) AS fee_ngn,
    CASE WHEN status = 'paid' THEN 'completed' ELSE status END AS status,
    CASE WHEN created_at = '' THEN NULL ELSE created_at::TIMESTAMPTZ END AS payment_initiated_at,
    CASE WHEN created_at = '' THEN NULL ELSE created_at::TIMESTAMPTZ END AS payment_completed_at,
    'NGN' AS currency, source_file, ingestion_batch_id
FROM staging.flutterwave_payments WHERE tx_ref IS NOT NULL AND flw_ref IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 16. Payments - POS
-- =============================================================================
INSERT INTO core.payments (order_id, payment_ref, provider, channel, amount_ngn, fee_ngn, status,
    payment_initiated_at, payment_completed_at, currency, source_file, ingestion_batch_id)
SELECT 
    NULL AS order_id, rrn AS payment_ref, 'pos' AS provider, 'pos' AS channel,
    amount::NUMERIC(12,2) AS amount_ngn, 0 AS fee_ngn, status,
    CASE WHEN transactiondate = '' THEN NULL ELSE transactiondate::TIMESTAMPTZ END AS payment_initiated_at,
    CASE WHEN transactiondate = '' THEN NULL ELSE transactiondate::TIMESTAMPTZ END AS payment_completed_at,
    'NGN' AS currency, source_file, ingestion_batch_id
FROM staging.pos_payments WHERE rrn IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 17. Payments - Bank Transfers
-- =============================================================================
INSERT INTO core.payments (order_id, payment_ref, provider, channel, amount_ngn, fee_ngn, status,
    payment_initiated_at, payment_completed_at, currency, source_file, ingestion_batch_id)
SELECT 
    order_ref AS order_id, NULL AS payment_ref, 'bank' AS provider, 'transfer' AS channel,
    amount_collected::NUMERIC(12,2) AS amount_ngn, 0 AS fee_ngn, 'completed' AS status,
    CASE WHEN date = '' THEN NULL ELSE date::TIMESTAMPTZ END AS payment_initiated_at,
    CASE WHEN remitted_on = '' THEN NULL ELSE remitted_on::TIMESTAMPTZ END AS payment_completed_at,
    'NGN' AS currency, source_file, ingestion_batch_id
FROM staging.bank_transfers WHERE order_ref IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 18. Refunds
-- =============================================================================
INSERT INTO core.refunds (order_id, customer_id, amount_ngn, reason, status, requested_at, processed_at, 
    method, approved_by, source_file, ingestion_batch_id)
SELECT 
    order_ref AS order_id, customer_id, amount::NUMERIC(12,2) AS amount_ngn, reason, status,
    CASE WHEN requested_on = '' THEN NULL ELSE requested_on::TIMESTAMPTZ END AS requested_at,
    CASE WHEN processed_on = '' THEN NULL ELSE processed_on::TIMESTAMPTZ END AS processed_at,
    method, approved_by, source_file, ingestion_batch_id
FROM staging.refunds WHERE order_ref IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 19. Customers (after orders for potential FK)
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
-- 20. Products
-- =============================================================================
INSERT INTO core.products (menu_id, item_name, category, current_price_ngn, is_active, created_at)
SELECT DISTINCT ON (menu_id) menu_id, item_name, category, price_ngn::NUMERIC(10,2), true, NOW()
FROM staging.menu_prices WHERE menu_id IS NOT NULL ORDER BY menu_id, effective_from::DATE DESC
ON CONFLICT (menu_id) DO UPDATE SET item_name = EXCLUDED.item_name, category = EXCLUDED.category,
    current_price_ngn = EXCLUDED.current_price_ngn, is_active = EXCLUDED.is_active;

-- =============================================================================
-- 21. Product Price History
-- =============================================================================
INSERT INTO core.product_price_history (menu_id, effective_from, price_ngn, source_file)
SELECT menu_id, effective_from::DATE, price_ngn::NUMERIC(10,2), source_file
FROM staging.menu_prices WHERE menu_id IS NOT NULL AND effective_from IS NOT NULL
ON CONFLICT (menu_id, effective_from) DO UPDATE SET price_ngn = EXCLUDED.price_ngn, source_file = EXCLUDED.source_file;

-- =============================================================================
-- 22. Order Items
-- =============================================================================
INSERT INTO core.order_items (order_id, line_no, menu_id, item_name, category, qty, unit_price_ngn, line_discount_ngn, line_total_ngn, source_file, ingestion_batch_id)
SELECT oi.order_id, oi.line_no::INTEGER, oi.menu_id, oi.item_name, p.category,
    oi.qty::INTEGER, oi.unit_price::NUMERIC(10,2), oi.line_discount::NUMERIC(10,2),
    oi.line_total::NUMERIC(12,2), oi.source_file, oi.ingestion_batch_id
FROM staging.order_items oi LEFT JOIN core.products p ON oi.menu_id = p.menu_id
WHERE oi.order_id IS NOT NULL AND oi.menu_id IS NOT NULL
ON CONFLICT (order_id, line_no) DO UPDATE SET
    menu_id = EXCLUDED.menu_id, item_name = EXCLUDED.item_name, category = EXCLUDED.category,
    qty = EXCLUDED.qty, unit_price_ngn = EXCLUDED.unit_price_ngn,
    line_discount_ngn = EXCLUDED.line_discount_ngn, line_total_ngn = EXCLUDED.line_total_ngn;

-- =============================================================================
-- 23. Kitchens
-- =============================================================================
INSERT INTO core.kitchens (kitchen_id, location, opened_date, closed_date, is_active, latitude, longitude)
VALUES ('KIT-001', 'Bodija', '2024-09-15', NULL, true, 7.43, 3.91),
       ('KIT-002', 'Ring Road', '2025-09-15', NULL, true, 7.38, 3.89)
ON CONFLICT (kitchen_id) DO NOTHING;

-- =============================================================================
-- 24. Delivery Zones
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
-- 25. Riders
-- =============================================================================
INSERT INTO core.riders (rider_id, source_rider_id, vehicle_type, shift_type, joined_date, left_date, status, base_kitchen)
SELECT rider_id, rider_id, vehicle, shift, date_joined::DATE, date_left::DATE, status, base_kitchen
FROM staging.rider_profiles WHERE rider_id IS NOT NULL
ON CONFLICT (rider_id) DO UPDATE SET
    vehicle_type = EXCLUDED.vehicle_type, shift_type = EXCLUDED.shift_type,
    joined_date = EXCLUDED.joined_date, left_date = EXCLUDED.left_date,
    status = EXCLUDED.status, base_kitchen = EXCLUDED.base_kitchen;

-- =============================================================================
-- 26. Staff
-- =============================================================================
INSERT INTO core.staff (staff_id, source_staff_id, role, department, monthly_salary_ngn, hired_date, exited_date, shift_type, location)
SELECT emp_id, emp_id, role, department, monthly_salary_ngn::NUMERIC(12,2),
    date_hired::DATE, date_exited::DATE, shift, location
FROM staging.staff_records WHERE emp_id IS NOT NULL
ON CONFLICT (staff_id) DO UPDATE SET
    role = EXCLUDED.role, department = EXCLUDED.department,
    monthly_salary_ngn = EXCLUDED.monthly_salary_ngn, hired_date = EXCLUDED.hired_date,
    exited_date = EXCLUDED.exited_date, shift_type = EXCLUDED.shift_type, location = EXCLUDED.location;

-- =============================================================================
-- 27. Inventory Movements
-- =============================================================================
INSERT INTO core.inventory_movements (kitchen_id, ingredient_id, ingredient_name, movement_type, qty, unit, unit_cost_ngn, total_cost_ngn, movement_date, reference, source_file, ingestion_batch_id)
SELECT kitchen, ingredient_id, ingredient, movement_type, qty::NUMERIC(10,3), unit,
    NULL, NULL, date::DATE, ref, source_file, ingestion_batch_id
FROM staging.inventory_movements WHERE kitchen IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 28. Procurement
-- =============================================================================
INSERT INTO core.procurement (po_no, po_date, supplier_id, ingredient_id, ingredient_name, qty_ordered, unit, unit_price_ngn, total_ngn, expected_date, received_date, qty_received, status, source_file, ingestion_batch_id)
SELECT po_no, po_date::DATE, supplier_id, ingredient_id, ingredient_id,
    qty_ordered::NUMERIC(10,3), unit, unit_price::NUMERIC(10,2), total::NUMERIC(12,2),
    expected_date::DATE, received_date::DATE, qty_received::NUMERIC(10,3), status, source_file, ingestion_batch_id
FROM staging.procurement WHERE po_no IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 29. Campaigns
-- =============================================================================
INSERT INTO core.campaigns (campaign_id, campaign_name, channel, start_date, end_date, budget_ngn, spend_ngn, promo_code, discount_pct, free_delivery)
SELECT campaign_id, campaign_name, channel, start_date::DATE, end_date::DATE,
    budget_ngn::NUMERIC(12,2), spend_ngn::NUMERIC(12,2), promo_code,
    discount_pct::NUMERIC(5,2), free_delivery::BOOLEAN
FROM staging.campaigns WHERE campaign_id IS NOT NULL
ON CONFLICT (campaign_id) DO UPDATE SET
    campaign_name = EXCLUDED.campaign_name, channel = EXCLUDED.channel,
    start_date = EXCLUDED.start_date, end_date = EXCLUDED.end_date,
    budget_ngn = EXCLUDED.budget_ngn, spend_ngn = EXCLUDED.spend_ngn,
    promo_code = EXCLUDED.promo_code, discount_pct = EXCLUDED.discount_pct,
    free_delivery = EXCLUDED.free_delivery;

-- =============================================================================
-- 30. Deliveries
-- =============================================================================
INSERT INTO core.deliveries (order_id, rider_id, kitchen_id, dispatch_assigned_at, picked_at, delivered_at,
    distance_km, estimated_min, actual_min, traffic_level, outcome, failure_reason, source_file, ingestion_batch_id)
SELECT order_id, rider_id, 'KIT-001', NULL::TIMESTAMPTZ, NULL::TIMESTAMPTZ, NULL::TIMESTAMPTZ,
    dist_km::NUMERIC(6,2), est_min::INTEGER, actual_min::INTEGER,
    traffic, outcome, failure_reason, source_file, ingestion_batch_id
FROM staging.delivery_records WHERE order_id IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 31. Inventory Movements
-- =============================================================================
INSERT INTO core.inventory_movements (kitchen_id, ingredient_id, ingredient_name, movement_type, qty, unit, unit_cost_ngn, total_cost_ngn, movement_date, reference, source_file, ingestion_batch_id)
SELECT kitchen, ingredient_id, ingredient, movement_type, qty::NUMERIC(10,3), unit,
    NULL, NULL, date::DATE, ref, source_file, ingestion_batch_id
FROM staging.inventory_movements WHERE kitchen IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 32. Procurement
-- =============================================================================
INSERT INTO core.procurement (po_no, po_date, supplier_id, ingredient_id, ingredient_name, qty_ordered, unit, unit_price_ngn, total_ngn, expected_date, received_date, qty_received, status, source_file, ingestion_batch_id)
SELECT po_no, po_date::DATE, supplier_id, ingredient_id, ingredient_id,
    qty_ordered::NUMERIC(10,3), unit, unit_price::NUMERIC(10,2), total::NUMERIC(12,2),
    expected_date::DATE, received_date::DATE, qty_received::NUMERIC(10,3), status, source_file, ingestion_batch_id
FROM staging.procurement WHERE po_no IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 33. Campaigns
-- =============================================================================
INSERT INTO core.campaigns (campaign_id, campaign_name, channel, start_date, end_date, budget_ngn, spend_ngn, promo_code, discount_pct, free_delivery)
SELECT campaign_id, campaign_name, channel, start_date::DATE, end_date::DATE,
    budget_ngn::NUMERIC(12,2), spend_ngn::NUMERIC(12,2), promo_code,
    discount_pct::NUMERIC(5,2), free_delivery::BOOLEAN
FROM staging.campaigns WHERE campaign_id IS NOT NULL
ON CONFLICT (campaign_id) DO UPDATE SET
    campaign_name = EXCLUDED.campaign_name, channel = EXCLUDED.channel,
    start_date = EXCLUDED.start_date, end_date = EXCLUDED.end_date,
    budget_ngn = EXCLUDED.budget_ngn, spend_ngn = EXCLUDED.spend_ngn,
    promo_code = EXCLUDED.promo_code, discount_pct = EXCLUDED.discount_pct,
    free_delivery = EXCLUDED.free_delivery;

-- =============================================================================
-- 34. Deliveries
-- =============================================================================
INSERT INTO core.deliveries (order_id, rider_id, kitchen_id, dispatch_assigned_at, picked_at, delivered_at,
    distance_km, estimated_min, actual_min, traffic_level, outcome, failure_reason, source_file, ingestion_batch_id)
SELECT order_id, rider_id, 'KIT-001', NULL::TIMESTAMPTZ, NULL::TIMESTAMPTZ, NULL::TIMESTAMPTZ,
    dist_km::NUMERIC(6,2), est_min::INTEGER, actual_min::INTEGER,
    traffic, outcome, failure_reason, source_file, ingestion_batch_id
FROM staging.delivery_records WHERE order_id IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 35. Riders
-- =============================================================================
INSERT INTO core.riders (rider_id, source_rider_id, vehicle_type, shift_type, joined_date, left_date, status, base_kitchen)
SELECT rider_id, rider_id, vehicle, shift, date_joined::DATE, date_left::DATE, status, base_kitchen
FROM staging.rider_profiles WHERE rider_id IS NOT NULL
ON CONFLICT (rider_id) DO UPDATE SET
    vehicle_type = EXCLUDED.vehicle_type, shift_type = EXCLUDED.shift_type,
    joined_date = EXCLUDED.joined_date, left_date = EXCLUDED.left_date,
    status = EXCLUDED.status, base_kitchen = EXCLUDED.base_kitchen;

-- =============================================================================
-- 36. Staff
-- =============================================================================
INSERT INTO core.staff (staff_id, source_staff_id, role, department, monthly_salary_ngn, hired_date, exited_date, shift_type, location)
SELECT emp_id, emp_id, role, department, monthly_salary_ngn::NUMERIC(12,2),
    date_hired::DATE, date_exited::DATE, shift, location
FROM staging.staff_records WHERE emp_id IS NOT NULL
ON CONFLICT (staff_id) DO UPDATE SET
    role = EXCLUDED.role, department = EXCLUDED.department,
    monthly_salary_ngn = EXCLUDED.monthly_salary_ngn, hired_date = EXCLUDED.hired_date,
    exited_date = EXCLUDED.exited_date, shift_type = EXCLUDED.shift_type, location = EXCLUDED.location;

-- =============================================================================
-- 37. Inventory Movements (again for any missed)
-- =============================================================================
INSERT INTO core.inventory_movements (kitchen_id, ingredient_id, ingredient_name, movement_type, qty, unit, unit_cost_ngn, total_cost_ngn, movement_date, reference, source_file, ingestion_batch_id)
SELECT kitchen, ingredient_id, ingredient, movement_type, qty::NUMERIC(10,3), unit,
    NULL, NULL, date::DATE, ref, source_file, ingestion_batch_id
FROM staging.inventory_movements WHERE kitchen IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 38. Procurement
-- =============================================================================
INSERT INTO core.procurement (po_no, po_date, supplier_id, ingredient_id, ingredient_name, qty_ordered, unit, unit_price_ngn, total_ngn, expected_date, received_date, qty_received, status, source_file, ingestion_batch_id)
SELECT po_no, po_date::DATE, supplier_id, ingredient_id, ingredient_id,
    qty_ordered::NUMERIC(10,3), unit, unit_price::NUMERIC(10,2), total::NUMERIC(12,2),
    expected_date::DATE, received_date::DATE, qty_received::NUMERIC(10,3), status, source_file, ingestion_batch_id
FROM staging.procurement WHERE po_no IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 39. Campaigns
-- =============================================================================
INSERT INTO core.campaigns (campaign_id, campaign_name, channel, start_date, end_date, budget_ngn, spend_ngn, promo_code, discount_pct, free_delivery)
SELECT campaign_id, campaign_name, channel, start_date::DATE, end_date::DATE,
    budget_ngn::NUMERIC(12,2), spend_ngn::NUMERIC(12,2), promo_code,
    discount_pct::NUMERIC(5,2), free_delivery::BOOLEAN
FROM staging.campaigns WHERE campaign_id IS NOT NULL
ON CONFLICT (campaign_id) DO UPDATE SET
    campaign_name = EXCLUDED.campaign_name, channel = EXCLUDED.channel,
    start_date = EXCLUDED.start_date, end_date = EXCLUDED.end_date,
    budget_ngn = EXCLUDED.budget_ngn, spend_ngn = EXCLUDED.spend_ngn,
    promo_code = EXCLUDED.promo_code, discount_pct = EXCLUDED.discount_pct,
    free_delivery = EXCLUDED.free_delivery;

-- =============================================================================
-- 40. Verify counts
-- =============================================================================
SELECT 'customers' AS table_name, COUNT(*) FROM core.customers
UNION ALL SELECT 'orders', COUNT(*) FROM core.orders
UNION ALL SELECT 'order_items', COUNT(*) FROM core.order_items
UNION ALL SELECT 'products', COUNT(*) FROM core.products
UNION ALL SELECT 'payments', COUNT(*) FROM core.payments
UNION ALL SELECT 'refunds', COUNT(*) FROM core.refunds
UNION ALL SELECT 'deliveries', COUNT(*) FROM core.deliveries
UNION ALL SELECT 'riders', COUNT(*) FROM core.riders
UNION ALL SELECT 'staff', COUNT(*) FROM core.staff
UNION ALL SELECT 'inventory_movements', COUNT(*) FROM core.inventory_movements
UNION ALL SELECT 'procurement', COUNT(*) FROM core.procurement
UNION ALL SELECT 'campaigns', COUNT(*) FROM core.campaigns
ORDER BY table_name;