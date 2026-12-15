-- =============================================================================
-- Constraints and Indexes
-- =============================================================================
-- Additional constraints, foreign keys, and indexes for data integrity
-- and query performance.
-- =============================================================================

SET search_path = core, public;

-- =============================================================================
-- Foreign Key Constraints
-- =============================================================================

-- Order Items -> Orders
ALTER TABLE core.order_items
    ADD CONSTRAINT fk_order_items_order
    FOREIGN KEY (order_id) REFERENCES core.orders(order_id)
    ON DELETE CASCADE;

-- Order Items -> Products
ALTER TABLE core.order_items
    ADD CONSTRAINT fk_order_items_product
    FOREIGN KEY (menu_id) REFERENCES core.products(menu_id)
    ON DELETE SET NULL;

-- Orders -> Customers
ALTER TABLE core.orders
    ADD CONSTRAINT fk_orders_customer
    FOREIGN KEY (customer_id) REFERENCES core.customers(customer_id)
    ON DELETE SET NULL;

-- Orders -> Kitchens
ALTER TABLE core.orders
    ADD CONSTRAINT fk_orders_kitchen
    FOREIGN KEY (kitchen_id) REFERENCES core.kitchens(kitchen_id)
    ON DELETE SET NULL;

-- Orders -> Delivery Zones
ALTER TABLE core.orders
    ADD CONSTRAINT fk_orders_zone
    FOREIGN KEY (delivery_area_norm) REFERENCES core.delivery_zones(zone_code)
    ON DELETE SET NULL;

-- Payments -> Orders
ALTER TABLE core.payments
    ADD CONSTRAINT fk_payments_order
    FOREIGN KEY (order_id) REFERENCES core.orders(order_id)
    ON DELETE CASCADE;

-- Refunds -> Orders
ALTER TABLE core.refunds
    ADD CONSTRAINT fk_refunds_order
    FOREIGN KEY (order_id) REFERENCES core.orders(order_id)
    ON DELETE CASCADE;

-- Refunds -> Payments
ALTER TABLE core.refunds
    ADD CONSTRAINT fk_refunds_payment
    FOREIGN KEY (payment_id) REFERENCES core.payments(payment_id)
    ON DELETE SET NULL;

-- Refunds -> Customers
ALTER TABLE core.refunds
    ADD CONSTRAINT fk_refunds_customer
    FOREIGN KEY (customer_id) REFERENCES core.customers(customer_id)
    ON DELETE SET NULL;

-- Deliveries -> Orders
ALTER TABLE core.deliveries
    ADD CONSTRAINT fk_deliveries_order
    FOREIGN KEY (order_id) REFERENCES core.orders(order_id)
    ON DELETE CASCADE;

-- Deliveries -> Kitchens
ALTER TABLE core.deliveries
    ADD CONSTRAINT fk_deliveries_kitchen
    FOREIGN KEY (kitchen_id) REFERENCES core.kitchens(kitchen_id)
    ON DELETE SET NULL;

-- Inventory Movements -> Kitchens
ALTER TABLE core.inventory_movements
    ADD CONSTRAINT fk_inv_mov_kitchen
    FOREIGN KEY (kitchen_id) REFERENCES core.kitchens(kitchen_id)
    ON DELETE SET NULL;

-- Procurement -> Suppliers (soft FK - supplier_id is pseudonymised)
-- Not enforced as hard constraint due to pseudonymisation mapping

-- =============================================================================
-- Check Constraints
-- =============================================================================

-- Orders: Positive amounts
ALTER TABLE core.orders
    ADD CONSTRAINT chk_orders_subtotal_positive
    CHECK (subtotal_ngn >= 0);

ALTER TABLE core.orders
    ADD CONSTRAINT chk_orders_discount_positive
    CHECK (discount_ngn >= 0);

ALTER TABLE core.orders
    ADD CONSTRAINT chk_orders_delivery_fee_positive
    CHECK (delivery_fee_ngn >= 0);

ALTER TABLE core.orders
    ADD CONSTRAINT chk_orders_service_fee_positive
    CHECK (service_fee_ngn >= 0);

ALTER TABLE core.orders
    ADD CONSTRAINT chk_orders_total_positive
    CHECK (total_ngn >= 0);

-- Order Items: Positive quantities and prices
ALTER TABLE core.order_items
    ADD CONSTRAINT chk_order_items_qty_positive
    CHECK (qty > 0);

ALTER TABLE core.order_items
    ADD CONSTRAINT chk_order_items_unit_price_positive
    CHECK (unit_price_ngn >= 0);

ALTER TABLE core.order_items
    ADD CONSTRAINT chk_order_items_line_total_positive
    CHECK (line_total_ngn >= 0);

-- Payments: Positive amounts
ALTER TABLE core.payments
    ADD CONSTRAINT chk_payments_amount_positive
    CHECK (amount_ngn > 0);

ALTER TABLE core.payments
    ADD CONSTRAINT chk_payments_fee_positive
    CHECK (fee_ngn >= 0);

-- Refunds: Positive amounts
ALTER TABLE core.refunds
    ADD CONSTRAINT chk_refunds_amount_positive
    CHECK (amount_ngn > 0);

-- Deliveries: Positive distance
ALTER TABLE core.deliveries
    ADD CONSTRAINT chk_deliveries_distance_positive
    CHECK (distance_km >= 0);

-- Inventory: Positive quantities
ALTER TABLE core.inventory_movements
    ADD CONSTRAINT chk_inv_mov_qty_not_zero
    CHECK (qty != 0);

-- =============================================================================
-- Status Value Constraints (using CHECK with allowed values)
-- =============================================================================

-- Orders: Fulfillment status
ALTER TABLE core.orders
    ADD CONSTRAINT chk_orders_fulfillment_status
    CHECK (fulfillment_status IN ('completed', 'cancelled', 'pending', 'processing', 'returned'));

-- Orders: Payment status
ALTER TABLE core.orders
    ADD CONSTRAINT chk_orders_payment_status
    CHECK (payment_status IN ('completed', 'pending', 'failed', 'refunded', 'partial'));

-- Orders: Channel
ALTER TABLE core.orders
    ADD CONSTRAINT chk_orders_channel
    CHECK (channel IN ('website', 'app', 'whatsapp', 'instagram', 'facebook', 'unknown'));

-- Payments: Status
ALTER TABLE core.payments
    ADD CONSTRAINT chk_payments_status
    CHECK (status IN ('completed', 'failed', 'pending', 'refunded', 'partial', 'reversed'));

-- Payments: Provider
ALTER TABLE core.payments
    ADD CONSTRAINT chk_payments_provider
    CHECK (provider IN ('paystack', 'flutterwave', 'pos', 'bank', 'cash', 'unknown'));

-- Refunds: Status
ALTER TABLE core.refunds
    ADD CONSTRAINT chk_refunds_status
    CHECK (status IN ('processed', 'pending', 'failed', 'duplicate'));

-- Deliveries: Outcome
ALTER TABLE core.deliveries
    ADD CONSTRAINT chk_deliveries_outcome
    CHECK (outcome IN ('completed', 'failed', 'returned', 'cancelled'));

-- Inventory: Movement type
ALTER TABLE core.inventory_movements
    ADD CONSTRAINT chk_inv_mov_type
    CHECK (movement_type IN ('receipt', 'consumption', 'adjustment', 'waste', 'transfer', 'return'));

-- =============================================================================
-- Additional Indexes for Analytical Queries
-- =============================================================================

-- Orders: Composite indexes for common query patterns
CREATE INDEX IF NOT EXISTS idx_orders_cust_mig_date ON core.orders (customer_id, is_post_migration, order_date);
CREATE INDEX IF NOT EXISTS idx_orders_date_channel_status ON core.orders (order_date, channel, fulfillment_status);
CREATE INDEX IF NOT EXISTS idx_orders_kitchen_status_date ON core.orders (kitchen_id, fulfillment_status, order_date);

-- Order Items: For product analysis
CREATE INDEX IF NOT EXISTS idx_order_items_order_menu ON core.order_items (order_id, menu_id);

-- Payments: For reconciliation
CREATE INDEX IF NOT EXISTS idx_payments_order_status ON core.payments (order_id, status);
CREATE INDEX IF NOT EXISTS idx_payments_provider_date ON core.payments (provider, payment_completed_at);

-- Deliveries: For rider performance
CREATE INDEX IF NOT EXISTS idx_deliveries_rider_outcome_date ON core.deliveries (rider_id, outcome, delivered_at);

-- Inventory: For stock analysis
CREATE INDEX IF NOT EXISTS idx_inv_mov_kitchen_ing_date ON core.inventory_movements (kitchen_id, ingredient_id, movement_date);

-- =============================================================================
-- Partial Indexes (PostgreSQL 18+)
-- =============================================================================

-- Only index completed orders for revenue queries
CREATE INDEX IF NOT EXISTS idx_orders_completed_date ON core.orders (order_date) 
WHERE fulfillment_status = 'completed';

-- Only index successful payments
CREATE INDEX IF NOT EXISTS idx_payments_completed_date ON core.payments (payment_completed_at) 
WHERE status = 'completed';

-- Only index active products
CREATE INDEX IF NOT EXISTS idx_products_active ON core.products (menu_id) 
WHERE is_active = true;

-- Only index active customers
CREATE INDEX IF NOT EXISTS idx_customers_active ON core.customers (customer_id) 
WHERE is_active = true;

-- =============================================================================
-- Verify constraints and indexes
-- =============================================================================

-- List all constraints
SELECT 
    tc.table_schema,
    tc.table_name,
    tc.constraint_name,
    tc.constraint_type,
    cc.check_clause
FROM information_schema.table_constraints tc
LEFT JOIN information_schema.check_constraints cc ON tc.constraint_name = cc.constraint_name
WHERE tc.table_schema = 'core'
ORDER BY tc.table_name, tc.constraint_type, tc.constraint_name;

-- List all indexes
SELECT 
    schemaname,
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'core'
ORDER BY tablename, indexname;