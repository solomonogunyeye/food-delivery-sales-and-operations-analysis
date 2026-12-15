-- =============================================================================
-- Staging Tables Creation
-- =============================================================================
-- These tables mirror the source CSV/JSON structure with minimal transformation.
-- All tables include source lineage columns.
-- =============================================================================

SET search_path = staging, public;

-- =============================================================================
-- Website Orders (Pre and Post Migration)
-- =============================================================================
CREATE TABLE IF NOT EXISTS staging.website_orders (
    -- Source lineage
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    -- Original columns (pre-migration)
    order_id              TEXT,
    created_at            TEXT,
    customer_id           TEXT,
    customer_name         TEXT,
    delivery_area         TEXT,
    subtotal              TEXT,
    discount              TEXT,
    delivery_fee          TEXT,
    total                 TEXT,
    payment_method        TEXT,
    payment_status        TEXT,
    delivery_status       TEXT,
    channel               TEXT,
    
    -- Post-migration additional columns
    customer_ref          TEXT,
    service_fee           TEXT,
    order_total           TEXT,
    fulfillment_status    TEXT,
    kitchen_id            TEXT
);

CREATE INDEX idx_stg_web_orders_batch ON staging.website_orders (ingestion_batch_id);
CREATE INDEX idx_stg_web_orders_order_id ON staging.website_orders (order_id);

-- =============================================================================
-- Mobile Orders (JSONL)
-- =============================================================================
CREATE TABLE IF NOT EXISTS staging.mobile_orders (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    id                    TEXT,
    created               TEXT,
    customer              JSONB,
    total                 TEXT,
    status                TEXT,
    channel               TEXT,
    area                  TEXT,
    payment               JSONB,
    items                 JSONB,
    discount              TEXT
);

CREATE INDEX idx_stg_mobile_orders_batch ON staging.mobile_orders (ingestion_batch_id);
CREATE INDEX idx_stg_mobile_orders_id ON staging.mobile_orders (id);

-- =============================================================================
-- WhatsApp Orders (will be parsed separately)
-- =============================================================================
CREATE TABLE IF NOT EXISTS staging.whatsapp_orders_raw (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    date                  TEXT,
    time                  TEXT,
    customer              TEXT,
    phone                 TEXT,
    items                 TEXT,          -- Pipe-separated SKU:qty
    amount                TEXT,
    delivery              TEXT,
    paid                  TEXT,
    area                  TEXT,
    rider                 TEXT,
    remark                TEXT
);

CREATE INDEX idx_stg_whatsapp_raw_batch ON staging.whatsapp_orders_raw (ingestion_batch_id);

-- =============================================================================
-- Order Items
-- =============================================================================
CREATE TABLE IF NOT EXISTS staging.order_items (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    order_id              TEXT,
    line_no               TEXT,
    menu_id               TEXT,
    item_name             TEXT,
    qty                   TEXT,
    unit_price            TEXT,
    line_discount         TEXT,
    line_total            TEXT
);

CREATE INDEX idx_stg_order_items_batch ON staging.order_items (ingestion_batch_id);
CREATE INDEX idx_stg_order_items_order_id ON staging.order_items (order_id);

-- =============================================================================
-- Payment Sources
-- =============================================================================

-- Paystack
CREATE TABLE IF NOT EXISTS staging.paystack_payments (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    reference             TEXT,
    paid_at               TEXT,
    channel               TEXT,
    amount                TEXT,
    currency              TEXT,
    status                TEXT,
    customer_email        TEXT,
    fees                  TEXT,
    order_ref             TEXT,
    gateway_response      TEXT
);

CREATE INDEX idx_stg_paystack_batch ON staging.paystack_payments (ingestion_batch_id);
CREATE INDEX idx_stg_paystack_order_ref ON staging.paystack_payments (order_ref);

-- Flutterwave
CREATE TABLE IF NOT EXISTS staging.flutterwave_payments (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    id                    TEXT,
    tx_ref                TEXT,
    flw_ref               TEXT,
    amount                TEXT,
    currency              TEXT,
    status                TEXT,
    created_at            TEXT,
    app_fee               TEXT,
    customer              JSONB,
    processor_response    TEXT
);

CREATE INDEX idx_stg_flutterwave_batch ON staging.flutterwave_payments (ingestion_batch_id);
CREATE INDEX idx_stg_flutterwave_tx_ref ON staging.flutterwave_payments (tx_ref);

-- POS (Moniepoint)
CREATE TABLE IF NOT EXISTS staging.pos_payments (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    transaction_date      TEXT,
    terminal_id           TEXT,
    rrn                   TEXT,
    amount                TEXT,
    status                TEXT,
    remarks               TEXT
);

CREATE INDEX idx_stg_pos_batch ON staging.pos_payments (ingestion_batch_id);

-- Bank Transfers / Cash Collections
CREATE TABLE IF NOT EXISTS staging.bank_transfers (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    date                  TEXT,
    rider                 TEXT,
    order_ref             TEXT,
    amount_collected      TEXT,
    amount_expected       TEXT,
    remitted_on           TEXT,
    note                  TEXT
);

CREATE INDEX idx_stg_bank_batch ON staging.bank_transfers (ingestion_batch_id);
CREATE INDEX idx_stg_bank_order_ref ON staging.bank_transfers (order_ref);

-- =============================================================================
-- Refunds
-- =============================================================================
CREATE TABLE IF NOT EXISTS staging.refunds (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    refund_id             TEXT,
    order_ref             TEXT,
    customer_id           TEXT,
    amount                TEXT,
    reason                TEXT,
    requested_on          TEXT,
    processed_on          TEXT,
    method                TEXT,
    status                TEXT,
    approved_by           TEXT
);

CREATE INDEX idx_stg_refunds_batch ON staging.refunds (ingestion_batch_id);
CREATE INDEX idx_stg_refunds_order_ref ON staging.refunds (order_ref);

CREATE TABLE IF NOT EXISTS staging.refund_requests (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    refund_id             TEXT,
    order_ref             TEXT,
    customer_id           TEXT,
    amount                TEXT,
    reason                TEXT,
    requested_on          TEXT,
    status                TEXT
);

CREATE INDEX idx_stg_refund_req_batch ON staging.refund_requests (ingestion_batch_id);

-- =============================================================================
-- Deliveries
-- =============================================================================
CREATE TABLE IF NOT EXISTS staging.dispatch_logs (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    dispatch_id           TEXT,
    order_no              TEXT,
    rider_id              TEXT,
    kitchen               TEXT,
    assigned_at           TEXT,
    picked_at             TEXT,
    delivered_at          TEXT,
    distance_km           TEXT,
    status                TEXT
);

CREATE INDEX idx_stg_dispatch_batch ON staging.dispatch_logs (ingestion_batch_id);
CREATE INDEX idx_stg_dispatch_order ON staging.dispatch_logs (order_no);

CREATE TABLE IF NOT EXISTS staging.delivery_records (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    delivery_id           TEXT,
    order_id              TEXT,
    rider_id              TEXT,
    origin                TEXT,
    destination           TEXT,
    dist_km               TEXT,
    est_min               TEXT,
    actual_min            TEXT,
    traffic               TEXT,
    outcome               TEXT,
    failure_reason        TEXT
);

CREATE INDEX idx_stg_delivery_batch ON staging.delivery_records (ingestion_batch_id);
CREATE INDEX idx_stg_delivery_order ON staging.delivery_records (order_id);

-- =============================================================================
-- Riders
-- =============================================================================
CREATE TABLE IF NOT EXISTS staging.rider_profiles (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    rider_id              TEXT,
    rider_name            TEXT,
    phone                 TEXT,
    vehicle               TEXT,
    shift                 TEXT,
    date_joined           TEXT,
    date_left             TEXT,
    status                TEXT,
    base_kitchen          TEXT
);

CREATE INDEX idx_stg_rider_prof_batch ON staging.rider_profiles (ingestion_batch_id);

CREATE TABLE IF NOT EXISTS staging.rider_payments (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    rider_id              TEXT,
    week_ending           TEXT,
    deliveries            TEXT,
    base_pay              TEXT,
    per_delivery          TEXT,
    distance_bonus        TEXT,
    peak_bonus            TEXT,
    fuel_allowance        TEXT,
    deductions            TEXT,
    net_payout            TEXT
);

CREATE INDEX idx_stg_rider_pay_batch ON staging.rider_payments (ingestion_batch_id);

CREATE TABLE IF NOT EXISTS staging.rider_attendance (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    date                  TEXT,
    rider_id              TEXT,
    status                TEXT,
    shift                 TEXT,
    note                  TEXT
);

CREATE INDEX idx_stg_rider_att_batch ON staging.rider_attendance (ingestion_batch_id);

-- =============================================================================
-- Staff
-- =============================================================================
CREATE TABLE IF NOT EXISTS staging.staff_records (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    emp_id                TEXT,
    full_name             TEXT,
    role                  TEXT,
    department            TEXT,
    monthly_salary_ngn    TEXT,
    date_hired            TEXT,
    date_exited           TEXT,
    shift                 TEXT,
    location              TEXT,
    phone                 TEXT
);

CREATE INDEX idx_stg_staff_batch ON staging.staff_records (ingestion_batch_id);

CREATE TABLE IF NOT EXISTS staging.staff_attendance (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    date                  TEXT,
    emp_id                TEXT,
    status                TEXT,
    clock_in              TEXT,
    clock_out             TEXT,
    note                  TEXT
);

CREATE INDEX idx_stg_staff_att_batch ON staging.staff_attendance (ingestion_batch_id);

CREATE TABLE IF NOT EXISTS staging.staff_payroll (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    pay_period            TEXT,
    emp_id                TEXT,
    name                  TEXT,
    role                  TEXT,
    gross                 TEXT,
    overtime              TEXT,
    deductions            TEXT,
    net                   TEXT,
    paid_on               TEXT
);

CREATE INDEX idx_stg_payroll_batch ON staging.staff_payroll (ingestion_batch_id);

-- =============================================================================
-- Menu and Recipes
-- =============================================================================
CREATE TABLE IF NOT EXISTS staging.menu_prices (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    menu_id               TEXT,
    item_name             TEXT,
    category              TEXT,
    effective_from        TEXT,
    price_ngn             TEXT
);

CREATE INDEX idx_stg_menu_prices_batch ON staging.menu_prices (ingestion_batch_id);
CREATE INDEX idx_stg_menu_prices_menu_id ON staging.menu_prices (menu_id);

CREATE TABLE IF NOT EXISTS staging.recipes (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    menu_id               TEXT,
    item_name             TEXT,
    ingredient_id         TEXT,
    ingredient            TEXT,
    qty_per_portion       TEXT,
    unit                  TEXT
);

CREATE INDEX idx_stg_recipes_batch ON staging.recipes (ingestion_batch_id);
CREATE INDEX idx_stg_recipes_menu_id ON staging.recipes (menu_id);

-- =============================================================================
-- Inventory
-- =============================================================================
CREATE TABLE IF NOT EXISTS staging.inventory_movements (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    date                  TEXT,
    kitchen               TEXT,
    ingredient_id         TEXT,
    ingredient            TEXT,
    movement_type         TEXT,
    qty                   TEXT,
    unit                  TEXT,
    ref                   TEXT
);

CREATE INDEX idx_stg_inv_mov_batch ON staging.inventory_movements (ingestion_batch_id);

CREATE TABLE IF NOT EXISTS staging.waste_records (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    date                  TEXT,
    kitchen               TEXT,
    ingredient_id         TEXT,
    qty                   TEXT,
    unit                  TEXT,
    reason                TEXT,
    recorded_by           TEXT
);

CREATE INDEX idx_stg_waste_batch ON staging.waste_records (ingestion_batch_id);

CREATE TABLE IF NOT EXISTS staging.stock_counts (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    count_date            TEXT,
    kitchen               TEXT,
    ingredient_id         TEXT,
    system_qty            TEXT,
    counted_qty           TEXT,
    unit                  TEXT,
    counted_by            TEXT
);

CREATE INDEX idx_stg_stock_ct_batch ON staging.stock_counts (ingestion_batch_id);

-- =============================================================================
-- Procurement
-- =============================================================================
CREATE TABLE IF NOT EXISTS staging.procurement (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    po_no                 TEXT,
    po_date               TEXT,
    supplier_id           TEXT,
    ingredient_id         TEXT,
    qty_ordered           TEXT,
    unit                  TEXT,
    unit_price            TEXT,
    total                 TEXT,
    expected_date         TEXT,
    received_date         TEXT,
    qty_received          TEXT,
    status                TEXT
);

CREATE INDEX idx_stg_proc_batch ON staging.procurement (ingestion_batch_id);

CREATE TABLE IF NOT EXISTS staging.suppliers (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    supplier_id           TEXT,
    supplier_name         TEXT,
    categories            TEXT,
    lead_time_days        TEXT,
    payment_terms         TEXT
);

CREATE INDEX idx_stg_suppliers_batch ON staging.suppliers (ingestion_batch_id);

-- =============================================================================
-- Marketing
-- =============================================================================
CREATE TABLE IF NOT EXISTS staging.campaigns (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    campaign_id           TEXT,
    campaign_name         TEXT,
    channel               TEXT,
    start_date            TEXT,
    end_date              TEXT,
    budget_ngn            TEXT,
    spend_ngn             TEXT,
    promo_code            TEXT,
    discount_pct          TEXT,
    free_delivery         TEXT
);

CREATE INDEX idx_stg_campaigns_batch ON staging.campaigns (ingestion_batch_id);

CREATE TABLE IF NOT EXISTS staging.promo_redemptions (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    redeemed_at           TEXT,
    promo_code            TEXT,
    campaign_id           TEXT,
    customer_id           TEXT,
    order_ref             TEXT,
    discount_value        TEXT
);

CREATE INDEX idx_stg_promo_batch ON staging.promo_redemptions (ingestion_batch_id);

-- =============================================================================
-- External Contextual Data
-- =============================================================================
CREATE TABLE IF NOT EXISTS staging.weather (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    date                  TEXT,
    rain_flag             TEXT,
    rain_intensity        TEXT,
    temp_max_c            TEXT,
    source                TEXT
);

CREATE INDEX idx_stg_weather_batch ON staging.weather (ingestion_batch_id);
CREATE UNIQUE INDEX idx_stg_weather_date ON staging.weather (date);

CREATE TABLE IF NOT EXISTS staging.holidays (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    date                  TEXT,
    holiday_name          TEXT
);

CREATE INDEX idx_stg_holidays_batch ON staging.holidays (ingestion_batch_id);
CREATE UNIQUE INDEX idx_stg_holidays_date ON staging.holidays (date);

CREATE TABLE IF NOT EXISTS staging.fuel_prices (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    month                 TEXT,
    price_per_litre       TEXT
);

CREATE INDEX idx_stg_fuel_batch ON staging.fuel_prices (ingestion_batch_id);

-- =============================================================================
-- Audit Tables (in audit schema)
-- =============================================================================
SET search_path = audit, public;

CREATE TABLE IF NOT EXISTS audit.ingestion_log (
    ingestion_batch_id    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    started_at            TIMESTAMPTZ NOT NULL DEFAULT now(),
    completed_at          TIMESTAMPTZ,
    source_schema         TEXT,
    source_table          TEXT,
    source_file_pattern   TEXT,
    records_read          BIGINT DEFAULT 0,
    records_loaded        BIGINT DEFAULT 0,
    records_rejected      BIGINT DEFAULT 0,
    records_duplicates    BIGINT DEFAULT 0,
    status                TEXT NOT NULL DEFAULT 'running',
    error_message         TEXT
);

CREATE TABLE IF NOT EXISTS audit.table_row_counts (
    check_id              BIGSERIAL PRIMARY KEY,
    checked_at            TIMESTAMPTZ NOT NULL DEFAULT now(),
    schema_name           TEXT NOT NULL,
    table_name            TEXT NOT NULL,
    staging_count         BIGINT,
    core_count            BIGINT,
    difference            BIGINT,
    notes                 TEXT
);

CREATE TABLE IF NOT EXISTS audit.validation_results (
    validation_id         BIGSERIAL PRIMARY KEY,
    checked_at            TIMESTAMPTZ NOT NULL DEFAULT now(),
    validation_type       TEXT NOT NULL,
    table_name            TEXT NOT NULL,
    check_description     TEXT,
    expected_count        BIGINT,
    actual_count          BIGINT,
    passed                BOOLEAN,
    details               JSONB
);

-- =============================================================================
-- Verify all tables created
-- =============================================================================
SET search_path = staging, core, analytics, audit, public;

SELECT table_schema, table_name 
FROM information_schema.tables 
WHERE table_schema IN ('staging', 'core', 'analytics', 'audit')
ORDER BY table_schema, table_name;