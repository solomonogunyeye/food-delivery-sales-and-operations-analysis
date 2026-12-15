# WhatsApp Ingestion and Reconciliation Report

Generated: 2026-12-12T10:19:01.799658

## Summary

- Total WhatsApp files processed: 18
- Total source records: 18,709
- Successfully parsed orders: 18,709
- Parsed order items: 32,718
- Failed records: 0

## File Statistics

| File | Source Records | Parsed Orders | Failed | Items |
|------|----------------|---------------|--------|-------|
| whatsapp_order_book_2025_01.csv | 766 | 766 | 0 | 1,404 |
| whatsapp_order_book_2025_02.csv | 743 | 743 | 0 | 1,410 |
| whatsapp_order_book_2025_03.csv | 813 | 813 | 0 | 1,415 |
| whatsapp_order_book_2025_04.csv | 708 | 708 | 0 | 1,344 |
| whatsapp_order_book_2025_05.csv | 791 | 791 | 0 | 1,385 |
| whatsapp_order_book_2025_06.csv | 811 | 811 | 0 | 1,547 |
| whatsapp_order_book_2025_07.csv | 839 | 839 | 0 | 1,491 |
| whatsapp_order_book_2025_08.csv | 1,090 | 1,090 | 0 | 1,894 |
| whatsapp_order_book_2025_09.csv | 904 | 904 | 0 | 1,572 |
| whatsapp_order_book_2025_10.csv | 1,187 | 1,187 | 0 | 2,102 |
| whatsapp_order_book_2025_11.csv | 1,054 | 1,054 | 0 | 1,892 |
| whatsapp_order_book_2025_12.csv | 972 | 972 | 0 | 1,634 |
| whatsapp_order_book_2026_01.csv | 1,348 | 1,348 | 0 | 2,403 |
| whatsapp_order_book_2026_02.csv | 1,162 | 1,162 | 0 | 2,008 |
| whatsapp_order_book_2026_03.csv | 1,251 | 1,251 | 0 | 2,115 |
| whatsapp_order_book_2026_04.csv | 1,298 | 1,298 | 0 | 2,159 |
| whatsapp_order_book_2026_05.csv | 1,644 | 1,644 | 0 | 2,757 |
| whatsapp_order_book_2026_06.csv | 1,328 | 1,328 | 0 | 2,186 |

## Parsing Logic

- Date/time parsed from `date` (DD/MM/YYYY) and `time` (HH:MMam/pm) columns
- Amounts parsed from `amount` and `delivery` columns (NGN)
- Items parsed from `items` column: semicolon-separated, format `Nx Item Name`
- Phone numbers preserved (already redacted in source)
- Customer names preserved (already pseudonymized in source)
- Riders preserved (already pseudonymized in source)

## Failed Records

No failed records.

## Data Quality Notes

- Some records have missing phone numbers (empty in source)
- Some records have missing customer names
- Items column uses semicolon as separator, format: `Nx Item Name; Nx Another Item`
- Amounts in various formats (e.g., 6550, 6,550, NGN 6,550.00)
- Dates in DD/MM/YYYY format, times in HH:MMam/pm format
