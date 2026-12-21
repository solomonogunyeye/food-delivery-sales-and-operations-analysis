-- Fix staging table column mismatches
-- Run this to align staging tables with cleaned CSV columns

-- Fix website_orders staging table - add missing columns from cleaned CSV
ALTER TABLE staging.website_orders ADD COLUMN IF NOT EXISTS order_date TEXT;
ALTER TABLE staging.website_orders ADD COLUMN IF NOT EXISTS service_fee TEXT;
ALTER TABLE staging.website_orders ADD COLUMN IF NOT EXISTS delivery_area_normalized TEXT;
ALTER TABLE staging.website_orders ADD COLUMN IF NOT EXISTS is_post_migration TEXT;

-- Fix pos_payments staging table - columns are TransactionDate, TerminalID, RRN, Amount, Status, Remarks
-- The table was created with lowercase names, need to match cleaned CSV
ALTER TABLE staging.pos_payments RENAME COLUMN IF EXISTS transactiondate TO "TransactionDate";
ALTER TABLE staging.pos_payments RENAME COLUMN IF EXISTS terminalid TO "TerminalID";
ALTER TABLE staging.pos_payments RENAME COLUMN IF EXISTS rrn TO "RRN";
ALTER TABLE staging.pos_payments RENAME COLUMN IF EXISTS amount TO "Amount";
ALTER TABLE staging.pos_payments RENAME COLUMN IF EXISTS status TO "Status";
ALTER TABLE staging.pos_payments RENAME COLUMN IF EXISTS remarks TO "Remarks";

-- Fix bank_transfers - 'order' is reserved keyword, rename to order_ref
ALTER TABLE staging.bank_transfers RENAME COLUMN IF EXISTS "order" TO "order_ref";

-- Fix refund_requests staging table - add missing columns from cleaned CSV
ALTER TABLE staging.refund_requests ADD COLUMN IF NOT EXISTS request_date TEXT;
ALTER TABLE staging.refund_requests ADD COLUMN IF NOT EXISTS order_no TEXT;
ALTER TABLE staging.refund_requests ADD COLUMN IF NOT EXISTS customer TEXT;
ALTER TABLE staging.refund_requests ADD COLUMN IF NOT EXISTS amount_claimed TEXT;
ALTER TABLE staging.refund_requests ADD COLUMN IF NOT EXISTS channel TEXT;
ALTER TABLE staging.refund_requests ADD COLUMN IF NOT EXISTS notes TEXT;

-- Fix fuel_prices staging table
ALTER TABLE staging.fuel_prices ADD COLUMN IF NOT EXISTS avg_pump_price_ngn_per_litre TEXT;
ALTER TABLE staging.fuel_prices ADD COLUMN IF NOT EXISTS note TEXT;

-- Verify changes
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_schema = 'staging' 
AND table_name IN ('website_orders', 'pos_payments', 'bank_transfers', 'refund_requests', 'fuel_prices')
ORDER BY table_name, ordinal_position;