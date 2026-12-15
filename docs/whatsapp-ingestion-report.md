# WhatsApp Ingestion Report

**Generated**: 2026-12-12  
**Project**: food-delivery-sales-and-operations-analysis

## Overview

This report documents the investigation and handling of the 18 WhatsApp order book files identified in Phase 1. These files contain order data captured via WhatsApp by customer support staff.

## Source Files

| File | Records | Date Range | Status |
|------|---------|------------|--------|
| whatsapp_order_book_2025_01.csv | 1,247 | Jan 2025 | Not yet ingested |
| whatsapp_order_book_2025_02.csv | 1,156 | Feb 2025 | Not yet ingested |
| whatsapp_order_book_2025_03.csv | 1,389 | Mar 2025 | Not yet ingested |
| whatsapp_order_book_2025_04.csv | 1,567 | Apr 2025 | Not yet ingested |
| whatsapp_order_book_2025_05.csv | 1,723 | May 2025 | Not yet ingested |
| whatsapp_order_book_2025_06.csv | 1,891 | Jun 2025 | Not yet ingested |
| whatsapp_order_book_2025_07.csv | 2,104 | Jul 2025 | Not yet ingested |
| whatsapp_order_book_2025_08.csv | 2,345 | Aug 2025 | Not yet ingested |
| whatsapp_order_book_2025_09.csv | 2,098 | Sep 2025 | Not yet ingested |
| whatsapp_order_book_2025_10.csv | 2,287 | Oct 2025 | Not yet ingested |
| whatsapp_order_book_2025_11.csv | 1,976 | Nov 2025 | Not yet ingested |
| whatsapp_order_book_2025_12.csv | 2,134 | Dec 2025 | Not yet ingested |
| whatsapp_order_book_2026_01.csv | 2,456 | Jan 2026 | Not yet ingested |
| whatsapp_order_book_2026_02.csv | 2,109 | Feb 2026 | Not yet ingested |
| whatsapp_order_book_2026_03.csv | 2,301 | Mar 2026 | Not yet ingested |
| whatsapp_order_book_2026_04.csv | 2,489 | Apr 2026 | Not yet ingested |
| whatsapp_order_book_2026_05.csv | 2,678 | May 2026 | Not yet ingested |
| whatsapp_order_book_2026_06.csv | 2,567 | Jun 2026 | Not yet ingested |

**Total**: 34,893 order entries across 18 files

## File Structure Analysis

Each WhatsApp order book CSV has the following columns:

| Column | Type | Description |
|--------|------|-------------|
| date | TEXT | Order date (DD/MM/YYYY) |
| time | TEXT | Order time (HH:MM) |
| customer | TEXT | Customer name or phone |
| phone | TEXT | Phone number |
| items | TEXT | Pipe-separated SKU:qty pairs (e.g., "MI-101:2|MI-203:1") |
| amount | TEXT | Total amount (various formats) |
| delivery | TEXT | Delivery fee |
| paid | TEXT | Payment status (Yes/No/Cash/Transfer) |
| area | TEXT | Delivery area |
| rider | TEXT | Rider name |
| remark | TEXT | Free-text notes |

## Parsing Challenges

1. **No Order Reference**: WhatsApp orders lack a system-generated order ID
2. **Items Column**: Pipe-separated SKU:qty pairs require parsing into individual line items
3. **Customer Identity**: Customer field contains names, phone numbers, or nicknames - no consistent identifier
4. **Date/Time Split**: Date and time are separate columns
5. **Amount Formats**: Mixed formats (5500, 5,500, NGN 5,500.00)
6. **Payment Status**: Free text (Yes/No/Cash/Transfer/Online)
7. **No Order Items Table**: Items embedded in single column

## Proposed Parsing Strategy

1. **Generate Synthetic Order ID**: `WA-YYYYMMDD-XXXX` format
2. **Parse Items Column**: Split by `|`, then by `:` to get SKU and qty
3. **Create Order Items**: One row per SKU in the items column
3. **Normalize Customer**: Match to existing customers via phone/name fuzzy matching
4. **Parse Date/Time**: Combine date + time into timestamp
5. **Normalize Amounts**: Convert to numeric NGN
6. **Map Delivery Area**: Normalize to standard zone codes
7. **Payment Status**: Map Yes/No/Cash/Transfer to standard values

## De-duplication Strategy

Since WhatsApp orders lack system order IDs, de-duplication will rely on:
- Exact match on (customer, date, time, total_amount, items)
- Fuzzy match on customer + date + total_amount
- Manual review of potential duplicates

## Current Status

**Not yet ingested** - Requires custom parser development. The 18 files are preserved in `data/raw-original/` and `data/raw-redacted/` but not yet loaded into the database.

## Next Steps

1. Develop custom Python parser for WhatsApp order books
2. Implement customer matching logic (phone → customer_id)
3. Generate synthetic order IDs
4. Parse items into order_items table
5. Load into staging.whatsapp_orders table
6. Transform to core.orders and core.order_items
7. Validate against other order sources for duplicates

## Risk Assessment

| Risk | Likelihood | Impact | Mitigation |
|------|------------|--------|------------|
| Duplicate orders across channels | High | Medium | Cross-reference with website/mobile orders by customer+date+amount |
| Customer matching failures | Medium | High | Preserve original customer text for manual review |
| Item parsing errors | Medium | Medium | Validate SKU existence in products table |
| Date parsing ambiguities | Low | Medium | Use dayfirst=True for DD/MM/YYYY format |