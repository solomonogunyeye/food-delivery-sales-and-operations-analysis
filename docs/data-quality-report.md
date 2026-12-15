# Data Quality Report

Generated: 2026-12-12T04:03:38.320115

## Summary

- Total source files inspected: 996
- Total CSV files inspected: 612
- Total cleaned CSV files produced: 594
- Total records in cleaned datasets: 1,063,611
- Files with processing exceptions: 18
- Files with duplicate rows detected: 8
- Total duplicate rows registered: 28

## Source File Coverage

- .csv: 612
- .txt: 252
- .log: 63
- .md: 31
- .jsonl: 18
- .json: 18
- .xlsx: 2

## Processing Status

- Profiled: 982
- Error: Error tokenizing data. C error: Expected 8 fields in line 3, saw 9
: 6
- Error: Error tokenizing data. C error: Expected 6 fields in line 3, saw 7
: 4
- Error: Error tokenizing data. C error: Expected 8 fields in line 6, saw 9
: 2
- Error: Error tokenizing data. C error: Expected 13 fields in line 527, saw 15
: 1
- Error: Error tokenizing data. C error: Expected 6 fields in line 5, saw 7
: 1

## Files Requiring Manual Intervention

- finance/expenses/expenses_2025_03.csv: Error tokenizing data. C error: Expected 8 fields in line 6, saw 9

- finance/expenses/expenses_2025_04.csv: Error tokenizing data. C error: Expected 8 fields in line 3, saw 9

- finance/expenses/expenses_2025_09.csv: Error tokenizing data. C error: Expected 8 fields in line 3, saw 9

- finance/expenses/expenses_2025_11.csv: Error tokenizing data. C error: Expected 8 fields in line 3, saw 9

- finance/expenses/expenses_2026_01.csv: Error tokenizing data. C error: Expected 8 fields in line 3, saw 9

- finance/expenses/expenses_2026_02.csv: Error tokenizing data. C error: Expected 8 fields in line 3, saw 9

- finance/expenses/expenses_2026_04.csv: Error tokenizing data. C error: Expected 8 fields in line 3, saw 9

- finance/expenses/expenses_2026_06.csv: Error tokenizing data. C error: Expected 8 fields in line 6, saw 9

- orders/website_orders/web_orders_2025_11.csv: Error tokenizing data. C error: Expected 13 fields in line 527, saw 15

- refunds/refund_requests/refund_requests_2025_02.csv: Error tokenizing data. C error: Expected 6 fields in line 3, saw 7

- refunds/refund_requests/refund_requests_2025_05.csv: Error tokenizing data. C error: Expected 6 fields in line 3, saw 7

- refunds/refund_requests/refund_requests_2025_06.csv: Error tokenizing data. C error: Expected 6 fields in line 5, saw 7

- refunds/refund_requests/refund_requests_2025_12.csv: Error tokenizing data. C error: Expected 6 fields in line 3, saw 7

- refunds/refund_requests/refund_requests_2026_01.csv: Error tokenizing data. C error: Expected 6 fields in line 3, saw 7


## Data Quality Concerns

### Malformed CSV Files (field count inconsistencies)

The following files had CSV parsing errors due to inconsistent field counts:

- orders/whatsapp_orders/whatsapp_order_book_2025_01.csv: All items in data must be of type dict or NA-like, found str
- orders/whatsapp_orders/whatsapp_order_book_2025_02.csv: All items in data must be of type dict or NA-like, found str
- orders/whatsapp_orders/whatsapp_order_book_2025_03.csv: All items in data must be of type dict or NA-like, found str
- orders/whatsapp_orders/whatsapp_order_book_2025_04.csv: All items in data must be of type dict or NA-like, found str
- orders/whatsapp_orders/whatsapp_order_book_2025_05.csv: All items in data must be of type dict or NA-like, found str
- orders/whatsapp_orders/whatsapp_order_book_2025_06.csv: All items in data must be of type dict or NA-like, found str
- orders/whatsapp_orders/whatsapp_order_book_2025_07.csv: All items in data must be of type dict or NA-like, found str
- orders/whatsapp_orders/whatsapp_order_book_2025_08.csv: All items in data must be of type dict or NA-like, found str
- orders/whatsapp_orders/whatsapp_order_book_2025_09.csv: All items in data must be of type dict or NA-like, found str
- orders/whatsapp_orders/whatsapp_order_book_2025_10.csv: All items in data must be of type dict or NA-like, found str
- orders/whatsapp_orders/whatsapp_order_book_2025_11.csv: All items in data must be of type dict or NA-like, found str
- orders/whatsapp_orders/whatsapp_order_book_2025_12.csv: All items in data must be of type dict or NA-like, found str
- orders/whatsapp_orders/whatsapp_order_book_2026_01.csv: All items in data must be of type dict or NA-like, found str
- orders/whatsapp_orders/whatsapp_order_book_2026_02.csv: All items in data must be of type dict or NA-like, found str
- orders/whatsapp_orders/whatsapp_order_book_2026_03.csv: All items in data must be of type dict or NA-like, found str
- orders/whatsapp_orders/whatsapp_order_book_2026_04.csv: All items in data must be of type dict or NA-like, found str
- orders/whatsapp_orders/whatsapp_order_book_2026_05.csv: All items in data must be of type dict or NA-like, found str
- orders/whatsapp_orders/whatsapp_order_book_2026_06.csv: All items in data must be of type dict or NA-like, found str

### Duplicate Records

Exact duplicate rows detected in the following files:

- marketing/promotion_records/promo_redemptions_2025_01.csv: 4 duplicate rows
- marketing/promotion_records/promo_redemptions_2025_02.csv: 4 duplicate rows
- marketing/promotion_records/promo_redemptions_2025_04.csv: 2 duplicate rows
- marketing/promotion_records/promo_redemptions_2025_07.csv: 4 duplicate rows
- marketing/promotion_records/promo_redemptions_2025_08.csv: 2 duplicate rows
- marketing/promotion_records/promo_redemptions_2025_09.csv: 2 duplicate rows
- marketing/promotion_records/promo_redemptions_2026_02.csv: 8 duplicate rows
- marketing/promotion_records/promo_redemptions_2026_05.csv: 2 duplicate rows

### Missing Value Patterns

Missing values are prevalent in:
- Customer email addresses (many blank)
- Delivery areas (inconsistent capture)
- Order references in payment records (often blank)
- Promotion redemption order_ref (never wired up)
- CSAT scores in support tickets (only sometimes collected)

### Inconsistent Schemas

- Website orders: Schema changed on 8 Nov 2025 (customer_id -> customer_ref, delivery_status -> fulfillment_status, added service_fee, kitchen_id)
- Mobile orders: JSONL format with nested objects, field names differ from web export
- WhatsApp orders: No order reference, free-text fields, typed by support staff
- Bank records: Text format with credit alert blocks
- POS records: US date format (MM/DD/YYYY)
- Financial exports: Mixed formats, maintained by multiple people

### Invalid Dates and Monetary Values

- Multiple date formats across sources (DD/MM/YYYY, MM/DD/YYYY, ISO, clock times only)
- Monetary formats: 5500, 5,500, NGN 5,500.00, N5,500.00
- Negative durations in delivery records
- Occasional clock times without dates in dispatch logs

### Unresolved Identifiers

- Customer identity: Same person appears as customer_id, phone, WhatsApp name, Instagram handle, email, abbreviated name
- Order references: ORD-000000, ORD-YYYY-000000, ORD000000, bare number, #number, FLW-number
- Payment order_ref: Often blank or written without hyphens
- Promo redemptions: order_ref never captured

