-- =============================================================================
-- Populate Remaining Tables - Final Fixed
-- =============================================================================

SET search_path = core, staging, public;

-- =============================================================================
-- Fix check constraint for refunds to allow negative amounts
-- =============================================================================
ALTER TABLE core.refunds DROP CONSTRAINT IF EXISTS chk_refunds_amount_positive;
ALTER TABLE core.refunds ADD CONSTRAINT chk_refunds_amount_positive CHECK (amount_ngn > -1000000);

-- =============================================================================
-- 1. Payments - Paystack (only for existing orders)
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
AND order_ref IN (SELECT order_id FROM core.orders)
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 2. Payments - Flutterwave (only for existing orders)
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
AND tx_ref IN (SELECT order_id FROM core.orders)
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 3. Payments - POS (no order_id FK)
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
-- 3. Payments - Bank Transfers (only for existing orders)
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
AND order_ref IN (SELECT order_id FROM core.orders)
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 3. Refunds (only for existing orders AND existing customers)
-- =============================================================================
INSERT INTO core.refunds (order_id, customer_id, amount_ngn, reason, status, requested_at, processed_at, 
    method, approved_by, source_file, ingestion_batch_id)
SELECT 
    order_ref AS order_id, customer_id, amount::NUMERIC(12,2) AS amount_ngn, reason, status,
    CASE WHEN requested_on = '' THEN NULL ELSE requested_on::TIMESTAMPTZ END AS requested_at,
    CASE WHEN processed_on = '' THEN NULL ELSE processed_on::TIMESTAMPTZ END AS processed_at,
    method, approved_by, source_file, ingestion_batch_id
FROM staging.refunds WHERE order_ref IS NOT NULL
AND order_ref IN (SELECT order_id FROM core.orders)
AND customer_id IN (SELECT customer_id FROM core.customers)
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 4. Deliveries (only for existing orders)
-- =============================================================================
INSERT INTO core.deliveries (order_id, rider_id, kitchen_id, dispatch_assigned_at, picked_at, delivered_at,
    distance_km, estimated_min, actual_min, traffic_level, outcome, failure_reason, source_file, ingestion_batch_id)
SELECT order_id, rider_id, 'KIT-001', NULL::TIMESTAMPTZ, NULL::TIMESTAMPTZ, NULL::TIMESTAMPTZ,
    dist_km::NUMERIC(6,2), est_min::INTEGER, actual_min::INTEGER,
    traffic, outcome, failure_reason, source_file, ingestion_batch_id
FROM staging.delivery_records WHERE order_id IS NOT NULL
AND order_id IN (SELECT order_id FROM core.orders)
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 4. Riders
-- =============================================================================
INSERT INTO core.riders (rider_id, source_rider_id, vehicle_type, shift_type, joined_date, left_date, status, base_kitchen)
SELECT rider_id, rider_id, vehicle, shift, date_joined::DATE, date_left::DATE, status, base_kitchen
FROM staging.rider_profiles WHERE rider_id IS NOT NULL
ON CONFLICT (rider_id) DO UPDATE SET
    vehicle_type = EXCLUDED.vehicle_type, shift_type = EXCLUDED.shift_type,
    joined_date = EXCLUDED.joined_date, left_date = EXCLUDED.left_date,
    status = EXCLUDED.status, base_kitchen = EXCLUDED.base_kitchen;

-- =============================================================================
-- 3. Staff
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
-- 4. Inventory Movements
-- =============================================================================
INSERT INTO core.inventory_movements (kitchen_id, ingredient_id, ingredient_name, movement_type, qty, unit, unit_cost_ngn, total_cost_ngn, movement_date, reference, source_file, ingestion_batch_id)
SELECT kitchen, ingredient_id, ingredient, movement_type, qty::NUMERIC(10,3), unit,
    NULL, NULL, date::DATE, ref, source_file, ingestion_batch_id
FROM staging.inventory_movements WHERE kitchen IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 4. Procurement - handle empty strings
-- =============================================================================
INSERT INTO core.procurement (po_no, po_date, supplier_id, ingredient_id, ingredient_name, qty_ordered, unit, unit_price_ngn, total_ngn, expected_date, received_date, qty_received, status, source_file, ingestion_batch_id)
SELECT po_no, 
    CASE WHEN po_date = '' THEN NULL ELSE po_date::DATE END,
    supplier_id, ingredient_id, ingredient_id,
    CASE WHEN qty_ordered = '' THEN NULL ELSE qty_ordered::NUMERIC(10,3) END,
    unit,
    CASE WHEN unit_price = '' THEN NULL ELSE unit_price::NUMERIC(10,2) END,
    CASE WHEN total = '' THEN NULL ELSE total::NUMERIC(12,2) END,
    CASE WHEN expected_date = '' THEN NULL ELSE expected_date::DATE END,
    CASE WHEN received_date = '' THEN NULL ELSE received_date::DATE END,
    CASE WHEN qty_received = '' THEN NULL ELSE qty_received::NUMERIC(10,3) END,
    status, source_file, ingestion_batch_id
FROM staging.procurement WHERE po_no IS NOT NULL
ON CONFLICT DO NOTHING;

-- =============================================================================
-- 4. Campaigns - handle empty strings and deduplicate
-- =============================================================================
WITH campaigns_dedup AS (
    SELECT DISTINCT ON (campaign_id) campaign_id, campaign_name, channel, 
        CASE WHEN start_date = '' THEN NULL ELSE start_date::DATE END AS start_date,
        CASE WHEN end_date = '' THEN NULL ELSE end_date::DATE END AS end_date,
        CASE WHEN budget_ngn = '' THEN NULL ELSE budget_ngn::NUMERIC(12,2) END AS budget_ngn,
        CASE WHEN spend_ngn = '' THEN NULL ELSE spend_ngn::NUMERIC(12,2) END AS spend_ngn,
        promo_code,
        CASE WHEN discount_pct = '' THEN NULL ELSE discount_pct::NUMERIC(5,2) END AS discount_pct,
        CASE WHEN free_delivery = '' THEN NULL ELSE free_delivery::BOOLEAN END AS free_delivery
    FROM staging.campaigns WHERE campaign_id IS NOT NULL AND campaign_id != ''
    ORDER BY campaign_id, source_file
)
INSERT INTO core.campaigns (campaign_id, campaign_name, channel, start_date, end_date, budget_ngn, spend_ngn, promo_code, discount_pct, free_delivery)
SELECT campaign_id, campaign_name, channel, start_date, end_date, budget_ngn, spend_ngn, promo_code, discount_pct, free_delivery
FROM campaigns_dedup
ON CONFLICT (campaign_id) DO UPDATE SET
    campaign_name = EXCLUDED.campaign_name, channel = EXCLUDED.channel,
    start_date = EXCLUDED.start_date, end_date = EXCLUDED.end_date,
    budget_ngn = EXCLUDED.budget_ngn, spend_ngn = EXCLUDED.spend_ngn,
    promo_code = EXCLUDED.promo_code, discount_pct = EXCLUDED.discount_pct,
    free_delivery = EXCLUDED.free_delivery;

-- =============================================================================
-- Verify counts
-- =============================================================================
SELECT 'payments' AS table_name, COUNT(*) FROM core.payments
UNION ALL SELECT 'refunds', COUNT(*) FROM core.refunds
UNION ALL SELECT 'deliveries', COUNT(*) FROM core.deliveries
UNION ALL SELECT 'riders', COUNT(*) FROM core.riders
UNION ALL SELECT 'staff', COUNT(*) FROM core.staff
UNION ALL SELECT 'inventory_movements', COUNT(*) FROM core.inventory_movements
UNION ALL SELECT 'procurement', COUNT(*) FROM core.procurement
UNION ALL SELECT 'campaigns', COUNT(*) FROM core.campaigns
ORDER BY table_name;