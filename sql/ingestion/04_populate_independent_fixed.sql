-- =============================================================================
-- Populate Independent Core Tables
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
-- Use DISTINCT ON in source to avoid ON CONFLICT duplicate issues
-- =============================================================================
WITH latest_prices AS (
    SELECT DISTINCT ON (menu_id) menu_id, item_name, category, price_ngn::NUMERIC(10,2) AS current_price_ngn
    FROM staging.menu_prices WHERE menu_id IS NOT NULL
    ORDER BY menu_id, effective_from::DATE DESC
)
INSERT INTO core.products (menu_id, item_name, category, current_price_ngn, is_active, created_at)
SELECT menu_id, item_name, category, current_price_ngn, true, NOW()
FROM latest_prices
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
-- 5. Customers (build from all sources) - BEFORE orders for FK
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
-- 6. Products (from menu price history) - using CTE to avoid ON CONFLICT duplicates
-- =============================================================================
WITH latest_prices AS (
    SELECT DISTINCT ON (menu_id) menu_id, item_name, category, price_ngn::NUMERIC(10,2) AS current_price_ngn
    FROM staging.menu_prices WHERE menu_id IS NOT NULL
    ORDER BY menu_id, effective_from::DATE DESC
)
INSERT INTO core.products (menu_id, item_name, category, current_price_ngn, is_active, created_at)
SELECT menu_id, item_name, category, current_price_ngn, true, NOW()
FROM latest_prices
ON CONFLICT (menu_id) DO UPDATE SET
    item_name = EXCLUDED.item_name, category = EXCLUDED.category,
    current_price_ngn = EXCLUDED.current_price_ngn, is_active = EXCLUDED.is_active;

-- =============================================================================
-- 7. Product Price History
-- =============================================================================
INSERT INTO core.product_price_history (menu_id, effective_from, price_ngn, source_file)
SELECT menu_id, effective_from::DATE, price_ngn::NUMERIC(10,2), source_file
FROM staging.menu_prices WHERE menu_id IS NOT NULL AND effective_from IS NOT NULL
ON CONFLICT (menu_id, effective_from) DO UPDATE SET price_ngn = EXCLUDED.price_ngn;

-- =============================================================================
-- 7. Kitchens (independent)
-- =============================================================================
INSERT INTO core.kitchens (kitchen_id, location, opened_date, closed_date, is_active, latitude, longitude)
VALUES 
    ('KIT-001', 'Bodija', '2024-09-15', NULL, true, 7.43, 3.91),
    ('KIT-002', 'Ring Road', '2025-09-15', NULL, true, 7.38, 3.89)
ON CONFLICT (kitchen_id) DO NOTHING;

-- =============================================================================
-- 8. Delivery Zones (independent)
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