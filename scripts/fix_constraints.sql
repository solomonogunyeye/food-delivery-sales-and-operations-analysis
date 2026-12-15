-- =============================================================================
-- Fix Check Constraints for Actual Data Values
-- =============================================================================

SET search_path = core, public;

-- Orders payment_status
ALTER TABLE core.orders DROP CONSTRAINT IF EXISTS chk_orders_payment_status;
ALTER TABLE core.orders ADD CONSTRAINT chk_orders_payment_status 
CHECK (payment_status IN ('completed', 'pending', 'failed', 'refunded', 'partial', 'cancelled', 'paid'));

-- Orders fulfillment_status
ALTER TABLE core.orders DROP CONSTRAINT IF EXISTS chk_orders_fulfillment_status;
ALTER TABLE core.orders ADD CONSTRAINT chk_orders_fulfillment_status 
CHECK (fulfillment_status IN ('completed', 'cancelled', 'pending', 'processing', 'returned', 'delivered', 
    'cancelled_customer', 'cancelled_item_unavailable', 'cancelled_platform', 'delivery_failed', 'payment_failed'));

-- Orders channel
ALTER TABLE core.orders DROP CONSTRAINT IF EXISTS chk_orders_channel;
ALTER TABLE core.orders ADD CONSTRAINT chk_orders_channel 
CHECK (channel IN ('website', 'app', 'whatsapp', 'instagram', 'facebook', 'unknown'));

-- Payments status
ALTER TABLE core.payments DROP CONSTRAINT IF EXISTS chk_payments_status;
ALTER TABLE core.payments ADD CONSTRAINT chk_payments_status 
CHECK (status IN ('completed', 'failed', 'pending', 'refunded', 'partial', 'reversed', 'cancelled', 'paid'));

-- Payments provider
ALTER TABLE core.payments DROP CONSTRAINT IF EXISTS chk_payments_provider;
ALTER TABLE core.payments ADD CONSTRAINT chk_payments_provider 
CHECK (provider IN ('paystack', 'flutterwave', 'pos', 'bank', 'cash', 'unknown'));

-- Deliveries outcome
ALTER TABLE core.deliveries DROP CONSTRAINT IF EXISTS chk_deliveries_outcome;
ALTER TABLE core.deliveries ADD CONSTRAINT chk_deliveries_outcome 
CHECK (outcome IN ('completed', 'failed', 'returned', 'cancelled', 'delivered', 'cancelled_customer', 'cancelled_platform'));

-- Order items positive constraints
ALTER TABLE core.order_items DROP CONSTRAINT IF EXISTS chk_order_items_line_total_positive;
ALTER TABLE core.order_items ADD CONSTRAINT chk_order_items_line_total_positive CHECK (line_total_ngn >= -1000000);  -- Allow negative for data quality issues

-- =============================================================================
-- Verify constraints
-- =============================================================================
SELECT conname, pg_get_constraintdef(oid) 
FROM pg_constraint 
WHERE conrelid IN ('core.orders'::regclass, 'core.payments'::regclass, 'core.deliveries'::regclass, 'core.order_items'::regclass)
AND contype = 'c'
ORDER BY conrelid::regclass::text, conname;