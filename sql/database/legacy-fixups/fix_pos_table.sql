-- Fix pos_payments table - recreate with proper column names
DROP TABLE IF EXISTS staging.pos_payments;

CREATE TABLE IF NOT EXISTS staging.pos_payments (
    source_file           TEXT NOT NULL,
    ingestion_batch_id    UUID NOT NULL DEFAULT gen_random_uuid(),
    ingested_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    row_number            INTEGER NOT NULL,
    
    "TransactionDate"     TEXT,
    "TerminalID"          TEXT,
    "RRN"                 TEXT,
    "Amount"              TEXT,
    "Status"              TEXT,
    "Remarks"             TEXT
);

CREATE INDEX idx_stg_pos_batch ON staging.pos_payments (ingestion_batch_id);

-- Fix supplier_directory insertion - it should go to suppliers table, not procurement
-- The procurement ingestion is trying to insert supplier_directory.csv into procurement table
-- Need to ensure the ingestion script handles this correctly