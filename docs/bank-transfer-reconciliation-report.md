# Bank Transfer Reconciliation Report

Generated: 2026-12-12T10:24:00.950912

## Summary

- Total bank transfer files processed: 18
- Total bank transfer records: 4,896
- Successfully matched to core orders: 1,772 (36.2%)
- Unmatched transactions: 3,124 (63.8%)

## File Statistics

| File | Records |
|------|---------|
| cash_collection_2025_01.csv | 120 |
| cash_collection_2025_02.csv | 121 |
| cash_collection_2025_03.csv | 120 |
| cash_collection_2025_04.csv | 159 |
| cash_collection_2025_05.csv | 225 |
| cash_collection_2025_06.csv | 231 |
| cash_collection_2025_07.csv | 232 |
| cash_collection_2025_08.csv | 278 |
| cash_collection_2025_09.csv | 222 |
| cash_collection_2025_10.csv | 329 |
| cash_collection_2025_11.csv | 293 |
| cash_collection_2025_12.csv | 290 |
| cash_collection_2026_01.csv | 379 |
| cash_collection_2026_02.csv | 339 |
| cash_collection_2026_03.csv | 363 |
| cash_collection_2026_04.csv | 369 |
| cash_collection_2026_05.csv | 445 |
| cash_collection_2026_06.csv | 381 |

## Matching Methods

1. **Normalized order_ref match**: Numeric order_ref (e.g., 1004) converted to ORD-XXXXXX format (ORD-001004)
2. **Direct order_ref match**: order_ref already in ORD-XXXXXX format

## Transaction Classification

| Type | Total | Matched | Match Rate |
|------|-------|---------|------------|
| customer_payment_full | 4,727 | 1,713 | 36.2% |
| customer_payment_partial | 169 | 59 | 34.9% |

## Unmatched Analysis

Total unmatched: 3,124

### Unmatched by Type

- customer_payment_full: 3,014
- customer_payment_partial: 110

### Sample Unmatched Order References

- 1148
- 1168
- 1212
- 1239
- 1295
- 1382
- 1443
- 1486
- 1541
- 1593
- 1604
- 1650
- 1810
- 1905
- 2011
- 2035
- 2036
- 2374
- 2438
- 2459

## Recommendations

1. Investigate unmatched customer payments - may represent orders not in core
2. Rider settlements are expected to be unmatched (no order reference)
3. Check if order reference format variations exist
4. Verify if unmatched transactions represent test transfers or adjustments
