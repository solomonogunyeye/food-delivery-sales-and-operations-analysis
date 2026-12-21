-- Fix remaining staging table issues

-- Fix pos_payments - rename columns to match cleaned CSV (TransactionDate, TerminalID, RRN, Amount, Status, Remarks)
-- First check if old columns exist, then rename
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'staging' AND table_name = 'pos_payments' AND column_name = 'transaction_date') THEN
        ALTER TABLE staging.pos_payments RENAME COLUMN transaction_date TO "TransactionDate";
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'staging' AND table_name = 'pos_payments' AND column_name = 'terminal_id') THEN
        ALTER TABLE staging.pos_payments RENAME COLUMN terminal_id TO "TerminalID";
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'staging' AND table_name = 'pos_payments' AND column_name = 'rrn') THEN
        -- rrn might already be correct case
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'staging' AND table_name = 'pos_payments' AND column_name = 'amount') THEN
        ALTER TABLE staging.pos_payments RENAME COLUMN amount TO "Amount";
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'staging' AND table_name = 'pos_payments' AND column_name = 'status') THEN
        ALTER TABLE staging.pos_payments RENAME COLUMN status TO "Status";
    END IF;
    IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'staging' AND table_name = 'pos_payments' AND column_name = 'remarks') THEN
        ALTER TABLE staging.pos_payments RENAME COLUMN remarks TO "Remarks";
    END IF;
END $$;

-- Fix bank_transfers - check if 'order' column exists (might be 'order_ref' already)
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'staging' AND table_name = 'bank_transfers' AND column_name = 'order') THEN
        ALTER TABLE staging.bank_transfers RENAME COLUMN "order" TO "order_ref";
    END IF;
END $$;