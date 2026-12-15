-- =============================================================================
-- Populate Order Items - Only for Existing Orders
-- =============================================================================

SET search_path = core, staging, public;

-- =============================================================================
-- Order Items - deduplicate with DISTINCT ON, only for existing orders
-- =============================================================================
WITH order_items_dedup AS (
    SELECT DISTINCT ON (oi.order_id, oi.line_no)
        oi.order_id, oi.line_no::INTEGER, oi.menu_id, oi.item_name, p.category,
        oi.qty::INTEGER, oi.unit_price::NUMERIC(10,2), oi.line_discount::NUMERIC(10,2),
        oi.line_total::NUMERIC(12,2), oi.source_file, oi.ingestion_batch_id
    FROM staging.order_items oi 
    LEFT JOIN core.products p ON oi.menu_id = p.menu_id
    WHERE oi.order_id IS NOT NULL AND oi.menu_id IS NOT NULL
    AND oi.order_id IN (SELECT order_id FROM core.orders)
    ORDER BY oi.order_id, oi.line_no, oi.row_number
)
INSERT INTO core.order_items (
    order_id, line_no, menu_id, item_name, category, qty, unit_price_ngn, 
    line_discount_ngn, line_total_ngn, source_file, ingestion_batch_id
)
SELECT * FROM order_items_dedup
ON CONFLICT (order_id, line_no) DO UPDATE SET
    menu_id = EXCLUDED.menu_id, item_name = EXCLUDED.item_name, category = EXCLUDED.category,
    qty = EXCLUDED.qty, unit_price_ngn = EXCLUDED.unit_price_ngn,
    line_discount_ngn = EXCLUDED.line_discount_ngn, line_total_ngn = EXCLUDED.line_total_ngn;