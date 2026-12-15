# Flutterwave Payment Reconciliation Report

Generated: 2026-12-12T10:21:03.130269

## Summary

- Total Flutterwave files processed: 18
- Total Flutterwave transactions: 6,448
- Successfully matched to core orders: 2,458 (38.1%)
- Unmatched transactions: 3,990 (61.9%)

## File Statistics

| File | Records |
|------|---------|
| flw_transactions_2025_01.json | 164 |
| flw_transactions_2025_02.json | 173 |
| flw_transactions_2025_03.json | 175 |
| flw_transactions_2025_04.json | 234 |
| flw_transactions_2025_05.json | 278 |
| flw_transactions_2025_06.json | 283 |
| flw_transactions_2025_07.json | 318 |
| flw_transactions_2025_08.json | 406 |
| flw_transactions_2025_09.json | 358 |
| flw_transactions_2025_10.json | 417 |
| flw_transactions_2025_11.json | 381 |
| flw_transactions_2025_12.json | 357 |
| flw_transactions_2026_01.json | 439 |
| flw_transactions_2026_02.json | 415 |
| flw_transactions_2026_03.json | 464 |
| flw_transactions_2026_04.json | 462 |
| flw_transactions_2026_05.json | 592 |
| flw_transactions_2026_06.json | 532 |

## Matching Methods

1. **Direct tx_ref match**: tx_ref exactly matches core.orders.order_id
2. **Normalized tx_ref match**: FLW-XXXX format converted to ORD-XXXXXX format
   - Example: FLW-1006 -> ORD-001006

## Match Results by Status

| Status | Total | Matched | Match Rate |
|--------|-------|---------|------------|
| successful | 5,885 | 2,226 | 37.8% |
| failed | 563 | 232 | 41.2% |

## Unmatched Analysis

Total unmatched: 3,990

### Unmatched by Status

- successful: 3,659
- failed: 331

### Sample Unmatched tx_refs

- FLW-1044
- FLW-1225
- FLW-1314
- FLW-1336
- FLW-1354
- FLW-1419
- FLW-1424
- FLW-1431
- FLW-1449
- FLW-1469
- FLW-1548
- FLW-1627
- FLW-1744
- FLW-1746
- FLW-1775
- FLW-1795
- FLW-1848
- FLW-1923
- FLW-1987
- FLW-2028

## Recommendations

1. Investigate unmatched successful transactions - may represent orders not in core
2. Check if tx_ref format variations exist beyond FLW-XXXX pattern
3. Consider matching via customer email/phone for unmatched transactions
4. Verify if unmatched transactions represent refunds, reversals, or test transactions
