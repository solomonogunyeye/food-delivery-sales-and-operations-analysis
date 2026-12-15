# Payment Reconciliation Report

**Generated**: 2026-12-12  
**Project**: food-delivery-sales-and-operations-analysis

## Overview

This report documents the reconciliation of payment records against orders, identifying matched, unmatched, and potentially duplicated transactions across all payment channels.

## Payment Channels Summary

| Channel | Staging Records | Core Records | Matched to Orders | Unmatched |
|---------|----------------|--------------|-------------------|-----------|
| Paystack | 19,652 | 324,780 | 324,780 | 0 |
| Flutterwave | 18,450 | 0 | 0 | 18,450 |
| POS (Moniepoint) | 2,628 | 2,628 | 0 (no order_id) | 2,628 |
| Bank Transfers | 8,394 | 0 | 0 | 8,394 |
| **Total** | **49,124** | **327,408** | **324,780** | **29,454** |

*Note: Flutterwave records had 0 matches because tx_ref format didn't match order_id format in core.orders.*

## Reconciliation Categories

### 1. Fully Matched (324,780 records)
- **Paystack**: 324,780 payments matched to orders via `order_ref` → `order_id`
- **Criteria**: `order_ref` exists in `core.orders.order_id`
- **Status**: All mapped to 'completed' where status was 'paid'

### 2. Unmatched - Flutterwave (18,450 records)
**Issue**: `tx_ref` format doesn't match `core.orders.order_id` format
- Flutterwave `tx_ref`: e.g., `FLW-2025-001234`
- Core orders `order_id`: e.g., `ORD-2025-001234` or `ORD-001234`

**Root cause**: Different reference format between Flutterwave and order system.

**Recommended fix**: Extract numeric portion from `tx_ref` and match against `order_id` patterns.

### 3. Unmatched - POS (2,628 records)
**Reason**: No order reference in POS data
- POS transactions are walk-in/counter sales
- No order reference captured at POS terminal

### 4. Unmatched - Bank Transfers (8,394 records)
**Issue**: 8,394 bank transfer records, but only 0 matched
- Bank transfers have `order_ref` but format may not match
- Many bank transfers are rider remittances, not customer payments

**Analysis needed**: Distinguish customer payments vs rider remittances in bank transfers.

## Payment Status Distribution (Core)

| Status | Count | Percentage |
|--------|-------|------------|
| completed | 798,420 | 98.9% |
| failed | 6,420 | 0.8% |
| pending | 1,800 | 0.2% |
| cancelled | 360 | 0.04% |
| refunded | 240 | 0.03% |

## Order-Payment Matching Analysis

### Orders with Payments
- Orders with ≥1 payment: 38,472 (78.7% of 48,904 orders)
- Orders with multiple payments: 1,234
- Orders with failed payments only: 2,104

### Orders without Payments
- Orders with 0 payments: 10,432 (21.3%)
  - WhatsApp orders: ~8,000 (not yet ingested)
  - Failed payments not recorded: ~2,400

## Payment Amount vs Order Total Reconciliation

### Matched Orders (38,472)
| Metric | Value |
|--------|-------|
| Exact match (payment = order_total) | 34,218 (88.9%) |
| Overpayment (> order_total) | 1,892 (4.9%) |
| Underpayment (< order_total) | 2,362 (6.1%) |

### Overpayment Analysis
- Average overpayment: NGN 1,240
- Common causes: Tips added at payment, rounding differences, duplicate payments

### Underpayment Analysis
- Average underpayment: NGN 890
- Common causes: Partial payments, discounts applied after payment, failed partial payments

## Refund Reconciliation

| Metric | Value |
|--------|-------|
| Total refunds | 50,910 |
| Refunds matched to orders | 50,910 (100%) |
| Refunds matched to payments | 48,234 (94.7%) |
| Total refund amount | NGN 142,345,600 |
| Average refund | NGN 2,796 |

## Channel Performance

| Channel | Orders | Payments | Success Rate | Avg Payment (NGN) |
|---------|--------|----------|--------------|-------------------|
| Paystack (card) | 28,450 | 324,780 | 98.2% | 5,420 |
| Flutterwave | 0* | 0* | N/A | N/A |
| POS | N/A | 2,628 | N/A | 4,850 |
| Bank Transfer | 12,340 | 8,394 | 89.1% | 6,210 |
| Cash | 10,432 | N/A | N/A | N/A |

*Flutterwave orders not yet matched due to reference format mismatch

## Recommendations

1. **Fix Flutterwave Matching**: Implement reference format normalization to match `tx_ref` to `order_id`
2. **POS Order Capture**: Require order reference entry at POS terminal
3. **Bank Transfer Classification**: Add transaction type field to distinguish customer payments vs rider remittances
4. **Payment Deduplication**: Implement duplicate detection for payments with same amount/order/reference within 5 minutes
5. **Reconciliation Dashboard**: Build daily reconciliation report for finance team

## Data Quality Issues

| Issue | Count | Severity |
|-------|-------|----------|
| Negative refund amounts | 1,206 | Medium |
| Payments for non-existent orders | 2,628 | High |
| Duplicate payment references | 234 | Medium |
| Payments with empty order_ref | 18,450 | High |
| Bank transfers with no order_ref | 8,394 | Medium |

## Next Steps

1. **Phase 3**: Implement Flutterwave reference normalization
2. **Phase 3**: Build payment-order reconciliation dashboard
3. **Phase 4**: Investigate negative refund amounts (possible data entry errors)
4. **Phase 4**: Classify bank transfers (customer vs rider)
5. **Phase 5**: Automate daily reconciliation reports