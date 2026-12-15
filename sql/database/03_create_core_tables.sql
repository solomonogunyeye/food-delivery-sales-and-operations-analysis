-- =============================================================================
-- Core Tables Creation
-- =============================================================================
-- Standardised, cleaned, and linked operational entities.
-- All tables include proper constraints, indexes, and data quality flags.
-- =============================================================================

SET search_path = core, public;

-- =============================================================================
-- Customers
-- =============================================================================
CREATE TABLE IF NOT EXISTS core.customers (
    customer_id           TEXT PRIMARY KEY,              -- Pseudonymised: CUSTOMER_XXXXX
    source_customer_id    TEXT,                          -- Original: CUS-XXXXXX
    registration_date     DATE,
    source_channel        TEXT,                          -- website, whatsapp, instagram, app, crm
    primary_area          TEXT,                          -- Normalised delivery zone
    first_seen            TIMESTAMPTZ,
    orders_to_date        INTEGER DEFAULT 0,
    notes                 TEXT,
    is_active             BOOLEAN DEFAULT true,
    created_at            TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at            TIMESTAMPTZ NOT NULL DEFAULT now(),
    data_quality_flags    JSONB DEFAULT '{}'::jsonb
);

CREATE INDEX idx_core_customers_reg_date ON core.customers (registration_date);
CREATE INDEX idx_core_customers_area ON core.customers (primary_area);
CREATE INDEX idx_core_customers_channel ON core.customers (source_channel);

-- =============================================================================
-- Kitchens
-- =============================================================================
CREATE TABLE IF NOT EXISTS core.kitchens (
    kitchen_id    TEXT PRIMARY KEY,          -- KIT-001, KIT-002
    location      TEXT NOT NULL,
    opened_date   DATE,
    closed_date   DATE,
    is_active     BOOLEAN DEFAULT true,
    latitude      NUMERIC(10,6),             -- Generalised (~1km)
    longitude     NUMERIC(10,6),
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- =============================================================================
-- Delivery Zones
-- =============================================================================
CREATE TABLE IF NOT EXISTS core.delivery_zones (
    zone_code        TEXT PRIMARY KEY,       -- Normalised: bodija, ring_road, etc.
    zone_name        TEXT NOT NULL,          -- Display: Bodija, Ring Road
    kitchen_id       TEXT REFERENCES core.kitchens(kitchen_id),
    base_fee_ngn     NUMERIC(8,2),
    per_km_fee_ngn   NUMERIC(8,2),
    effective_from   DATE NOT NULL,
    effective_to     DATE,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- =============================================================================
-- Products (Menu)
-- =============================================================================
CREATE TABLE IF NOT EXISTS core.products (
    menu_id            TEXT PRIMARY KEY,     -- MI-XXX
    item_name          TEXT NOT NULL,
    category           TEXT,
    current_price_ngn  NUMERIC(10,2),
    is_active          BOOLEAN DEFAULT true,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    discontinued_at    TIMESTAMPTZ,
    data_quality_flags JSONB DEFAULT '{}'::jsonb
);

CREATE INDEX idx_core_products_category ON core.products (category);
CREATE INDEX idx_core_products_active ON core.products (is_active);

-- =============================================================================
-- Product Price History
-- =============================================================================
CREATE TABLE IF NOT EXISTS core.product_price_history (
    price_id        BIGSERIAL PRIMARY KEY,
    menu_id         TEXT NOT NULL REFERENCES core.products(menu_id),
    effective_from  DATE NOT NULL,
    price_ngn       NUMERIC(10,2) NOT NULL,
    source_file     TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (menu_id, effective_from)
);

CREATE INDEX idx_core_price_hist_menu ON core.product_price_history (menu_id);
CREATE INDEX idx_core_price_hist_date ON core.product_price_history (effective_from);

-- =============================================================================
-- Orders
-- =============================================================================
CREATE TABLE IF NOT EXISTS core.orders (
    order_id              TEXT PRIMARY KEY,           -- Original: ORD-XXXXXX or ORD-YYYY-XXXXXX
    order_id_norm         TEXT,                       -- Normalised for comparison
    source_order_id       TEXT,                       -- Original source reference
    customer_id           TEXT REFERENCES core.customers(customer_id),
    channel               TEXT NOT NULL,              -- website, app, whatsapp, instagram, facebook
    order_created_at      TIMESTAMPTZ,
    order_date            DATE,
    kitchen_id            TEXT REFERENCES core.kitchens(kitchen_id),
    delivery_area_raw     TEXT,
    delivery_area_norm    TEXT REFERENCES core.delivery_zones(zone_code),
    subtotal_ngn          NUMERIC(12,2) DEFAULT 0,
    discount_ngn          NUMERIC(12,2) DEFAULT 0,
    delivery_fee_ngn      NUMERIC(12,2) DEFAULT 0,
    service_fee_ngn       NUMERIC(12,2) DEFAULT 0,
    total_ngn             NUMERIC(12,2) DEFAULT 0,
    payment_method        TEXT,
    payment_status        TEXT,                       -- completed, pending, failed, refunded
    fulfillment_status    TEXT,                       -- completed, cancelled, pending
    is_post_migration     BOOLEAN DEFAULT false,
    source_file           TEXT,
    ingestion_batch_id    UUID,
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    data_quality_flags    JSONB DEFAULT '{}'::jsonb
);

CREATE INDEX idx_core_orders_customer_date ON core.orders (customer_id, order_date);
CREATE INDEX idx_core_orders_date_status ON core.orders (order_date, fulfillment_status);
CREATE INDEX idx_core_orders_channel_date ON core.orders (channel, order_date);
CREATE INDEX idx_core_orders_kitchen_date ON core.orders (kitchen_id, order_date);
CREATE INDEX idx_core_orders_area_date ON core.orders (delivery_area_norm, order_date);
CREATE INDEX idx_core_orders_migration ON core.orders (is_post_migration, order_date);
CREATE INDEX idx_core_orders_payment_status ON core.orders (payment_status);
CREATE INDEX idx_core_orders_fulfillment_status ON core.orders (fulfillment_status);
CREATE INDEX idx_core_orders_source_file ON core.orders (source_file);

-- =============================================================================
-- Order Items
-- =============================================================================
CREATE TABLE IF NOT EXISTS core.order_items (
    order_item_id       BIGSERIAL PRIMARY KEY,
    order_id            TEXT NOT NULL REFERENCES core.orders(order_id),
    line_no             INTEGER NOT NULL,
    menu_id             TEXT REFERENCES core.products(menu_id),
    item_name           TEXT,
    category            TEXT,
    qty                 INTEGER NOT NULL DEFAULT 1,
    unit_price_ngn      NUMERIC(10,2) NOT NULL,
    line_discount_ngn   NUMERIC(10,2) DEFAULT 0,
    line_total_ngn      NUMERIC(12,2) NOT NULL,
    source_file         TEXT,
    ingestion_batch_id  UUID,
    ingested_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    data_quality_flags  JSONB DEFAULT '{}'::jsonb,
    UNIQUE (order_id, line_no)
);

CREATE INDEX idx_core_order_items_order ON core.order_items (order_id);
CREATE INDEX idx_core_order_items_menu ON core.order_items (menu_id);
CREATE INDEX idx_core_order_items_category ON core.order_items (category);

-- =============================================================================
-- Payments
-- =============================================================================
CREATE TABLE IF NOT EXISTS core.payments (
    payment_id              BIGSERIAL PRIMARY KEY,
    order_id                TEXT REFERENCES core.orders(order_id),
    payment_ref             TEXT,                           -- Provider reference
    provider                TEXT NOT NULL,                  -- paystack, flutterwave, pos, bank, cash
    channel                 TEXT,                           -- card, transfer, ussd, pos, cash
    amount_ngn              NUMERIC(12,2) NOT NULL,
    fee_ngn                 NUMERIC(10,2) DEFAULT 0,
    status                  TEXT NOT NULL,                  -- completed, failed, pending, refunded
    payment_initiated_at    TIMESTAMPTZ,
    payment_completed_at    TIMESTAMPTZ,
    currency                TEXT DEFAULT 'NGN',
    source_file             TEXT,
    ingestion_batch_id      UUID,
    ingested_at             TIMESTAMPTZ NOT NULL DEFAULT now(),
    data_quality_flags      JSONB DEFAULT '{}'::jsonb
);

CREATE INDEX idx_core_payments_order ON core.payments (order_id);
CREATE INDEX idx_core_payments_provider ON core.payments (provider);
CREATE INDEX idx_core_payments_status ON core.payments (status);
CREATE INDEX idx_core_payments_completed ON core.payments (payment_completed_at);
CREATE INDEX idx_core_payments_ref ON core.payments (payment_ref);

-- =============================================================================
-- Refunds
-- =============================================================================
CREATE TABLE IF NOT EXISTS core.refunds (
    refund_id           BIGSERIAL PRIMARY KEY,
    order_id            TEXT REFERENCES core.orders(order_id),
    payment_id          BIGINT REFERENCES core.payments(payment_id),
    customer_id         TEXT REFERENCES core.customers(customer_id),
    amount_ngn          NUMERIC(12,2) NOT NULL,
    reason              TEXT,
    status              TEXT NOT NULL,                      -- processed, pending, failed, duplicate
    requested_at        TIMESTAMPTZ,
    processed_at        TIMESTAMPTZ,
    method              TEXT,
    approved_by         TEXT,
    source_file         TEXT,
    ingestion_batch_id  UUID,
    ingested_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    data_quality_flags  JSONB DEFAULT '{}'::jsonb
);

CREATE INDEX idx_core_refunds_order ON core.refunds (order_id);
CREATE INDEX idx_core_refunds_customer ON core.refunds (customer_id);
CREATE INDEX idx_core_refunds_status ON core.refunds (status);
CREATE INDEX idx_core_refunds_requested ON core.refunds (requested_at);

-- =============================================================================
-- Deliveries
-- =============================================================================
CREATE TABLE IF NOT EXISTS core.deliveries (
    delivery_id             BIGSERIAL PRIMARY KEY,
    order_id                TEXT REFERENCES core.orders(order_id),
    rider_id                TEXT,                           -- Pseudonymised: RIDER_XXXXX
    kitchen_id              TEXT REFERENCES core.kitchens(kitchen_id),
    dispatch_assigned_at    TIMESTAMPTZ,
    picked_at               TIMESTAMPTZ,
    delivered_at            TIMESTAMPTZ,
    distance_km             NUMERIC(6,2),
    estimated_min           INTEGER,
    actual_min              INTEGER,
    traffic_level           TEXT,
    outcome                 TEXT,                           -- completed, failed, returned
    failure_reason          TEXT,
    source_file             TEXT,
    ingestion_batch_id      UUID,
    ingested_at             TIMESTAMPTZ NOT NULL DEFAULT now(),
    data_quality_flags      JSONB DEFAULT '{}'::jsonb
);

CREATE INDEX idx_core_deliveries_order ON core.deliveries (order_id);
CREATE INDEX idx_core_deliveries_rider ON core.deliveries (rider_id);
CREATE INDEX idx_core_deliveries_delivered ON core.deliveries (delivered_at);
CREATE INDEX idx_core_deliveries_outcome ON core.deliveries (outcome);

-- =============================================================================
-- Riders
-- =============================================================================
CREATE TABLE IF NOT EXISTS core.riders (
    rider_id          TEXT PRIMARY KEY,         -- Pseudonymised: RIDER_XXXXX
    source_rider_id   TEXT,                     -- Original: RDR-XXX
    vehicle_type      TEXT,
    shift_type        TEXT,
    joined_date       DATE,
    left_date         DATE,
    status            TEXT,
    base_kitchen      TEXT REFERENCES core.kitchens(kitchen_id),
    created_at        TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_core_riders_status ON core.riders (status);
CREATE INDEX idx_core_riders_kitchen ON core.riders (base_kitchen);

-- =============================================================================
-- Staff
-- =============================================================================
CREATE TABLE IF NOT EXISTS core.staff (
    staff_id            TEXT PRIMARY KEY,         -- Pseudonymised: EMPLOYEE_XXXXX
    source_staff_id     TEXT,                     -- Original: EMP-XXX
    role                TEXT,
    department          TEXT,
    monthly_salary_ngn  NUMERIC(12,2),
    hired_date          DATE,
    exited_date         DATE,
    shift_type          TEXT,
    location            TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_core_staff_dept ON core.staff (department);
CREATE INDEX idx_core_staff_role ON core.staff (role);

-- =============================================================================
-- Inventory Movements
-- =============================================================================
CREATE TABLE IF NOT EXISTS core.inventory_movements (
    movement_id         BIGSERIAL PRIMARY KEY,
    kitchen_id          TEXT REFERENCES core.kitchens(kitchen_id),
    ingredient_id       TEXT,
    ingredient_name     TEXT,
    movement_type       TEXT,                     -- receipt, consumption, adjustment, waste
    qty                 NUMERIC(10,3) NOT NULL,
    unit                TEXT,
    unit_cost_ngn       NUMERIC(10,2),
    total_cost_ngn      NUMERIC(12,2),
    movement_date       DATE NOT NULL,
    reference           TEXT,
    source_file         TEXT,
    ingestion_batch_id  UUID,
    ingested_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    data_quality_flags  JSONB DEFAULT '{}'::jsonb
);

CREATE INDEX idx_core_inv_mov_kitchen_date ON core.inventory_movements (kitchen_id, movement_date);
CREATE INDEX idx_core_inv_mov_ingredient ON core.inventory_movements (ingredient_id);
CREATE INDEX idx_core_inv_mov_type ON core.inventory_movements (movement_type);

-- =============================================================================
-- Procurement
-- =============================================================================
CREATE TABLE IF NOT EXISTS core.procurement (
    po_id               BIGSERIAL PRIMARY KEY,
    po_no               TEXT,
    po_date             DATE,
    supplier_id         TEXT,                     -- Pseudonymised: SUPPLIER_XXXXX
    ingredient_id       TEXT,
    ingredient_name     TEXT,
    qty_ordered         NUMERIC(10,3),
    unit                TEXT,
    unit_price_ngn      NUMERIC(10,2),
    total_ngn           NUMERIC(12,2),
    expected_date       DATE,
    received_date       DATE,
    qty_received        NUMERIC(10,3),
    status              TEXT,
    source_file         TEXT,
    ingestion_batch_id  UUID,
    ingested_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    data_quality_flags  JSONB DEFAULT '{}'::jsonb
);

CREATE INDEX idx_core_proc_supplier ON core.procurement (supplier_id);
CREATE INDEX idx_core_proc_date ON core.procurement (po_date);
CREATE INDEX idx_core_proc_ingredient ON core.procurement (ingredient_id);

-- =============================================================================
-- Campaigns
-- =============================================================================
CREATE TABLE IF NOT EXISTS core.campaigns (
    campaign_id     TEXT PRIMARY KEY,
    campaign_name   TEXT,
    channel         TEXT,
    start_date      DATE,
    end_date        DATE,
    budget_ngn      NUMERIC(12,2),
    spend_ngn       NUMERIC(12,2),
    promo_code      TEXT,
    discount_pct    NUMERIC(5,2),
    free_delivery   BOOLEAN DEFAULT false,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_core_campaigns_date ON core.campaigns (start_date, end_date);
CREATE INDEX idx_core_campaigns_promo ON core.campaigns (promo_code);

-- =============================================================================
-- Verify tables created
-- =============================================================================
SELECT table_schema, table_name 
FROM information_schema.tables 
WHERE table_schema = 'core'
ORDER BY table_name;