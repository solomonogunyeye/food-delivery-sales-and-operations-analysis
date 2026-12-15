# Phase 4B Remediation Plan

**Generated**: 2026-12-13  
**Project**: food-delivery-sales-and-operations-analysis  
**Database**: food_delivery_analytics  
**Phase**: 4B — Controlled Data Remediation, Payment Integration and Product-Level Completeness

---

## 1. Remediation Scope

Based on Phase 4A audit findings, five workstreams require remediation:

| Workstream | Issue | Target |
|------------|-------|--------|
| A. WhatsApp Item Parsing | 32,718 items in staging, 0 in core.order_items | Parse and integrate |
| B. Flutterwave Payment Integration | 2,458 matched but 0 inserted into core.payments | Insert and associate |
| C. Bank Transfer Integration | 1,772 matched but 0 inserted into core.payments | Insert and associate |
| D. Promotional Redemption Integration | 30,716 in staging, 0 in core | Investigate and integrate |
| E. Cost Allocation Framework | No defensible cost model | Establish framework |

---

## 2. Workstream Dependencies

```
WhatsApp Item Parsing (A) → Product-level analysis
    ↓
Flutterwave Integration (B) → Payment reconciliation
    ↓
Bank Transfer Integration (C) → Payment reconciliation
    ↓
Promotional Redemption (D) → Marketing attribution
    ↓
Cost Allocation (E) → Profitability framework
```

---

## 3. Implementation Sequence

### Checkpoint 1: Project, Database and Backup Verification ✅ COMPLETED
- Database: food_delivery_analytics (PostgreSQL 18.1)
- Backup: phase4b_pre_backup_20261213_031048.dump (155 MB, SHA-256: 367417CB3A828240D8196E7124A938EA492C3E6DDC96F26CE439547AE26824CE)
- Restore test: ✅ Successful (food_delivery_test_restore_4b)

### Checkpoint 2: WhatsApp Item Parser and Integration
- [ ] Inspect WhatsApp staging data structure
- [ ] Develop/improve parser for pipe-separated items
- [ ] Implement product matching (exact → fuzzy → manual)
- [ ] Load into core.order_items with lineage
- [ ] Validate quantities, prices, product mapping
- [ ] Reconcile against order totals

### Checkpoint 3: Flutterwave Payment Integration
- [ ] Fix Flutterwave staging ingestion (currently empty)
- [ ] Load matched transactions to core.payments
- [ ] Verify payment_ref uniqueness
- [ ] Reconcile amounts and statuses
- [ ] Classify remaining 3,990 unmatched

### Checkpoint 3: Bank Transfer Integration
- [ ] Verify matched transactions (1,772)
- [ ] Insert into core.payments with correct classification
- [ ] Classify remaining 3,124 (rider settlements, etc.)
- [ ] Ensure no duplicate payment_ref

### Checkpoint 4: Promotional Redemption Integration
- [ ] Investigate 30,716 staging records
- [ ] Match to orders (order_ref mostly empty)
- [ ] Classify funding source (business/partner/customer)
- [ ] Integrate valid redemptions

### Checkpoint 5: Cost Allocation Framework
- [ ] Document cost categories and sources
- [ ] Define attribution rules
- [ ] Create cost register
- [ ] Validate against known costs

### Checkpoint 6: Database-Wide Regression and Financial Validation
- [ ] Run all regression tests
- [ ] Financial reconciliation
- [ ] Referential integrity
- [ ] Privacy validation

### Checkpoint 7: Corrected Analytical Baseline
- [ ] Recalculate headline metrics
- [ ] Before/after comparison
- [ ] Phase 5 readiness assessment

### Checkpoint 8: Final Report

---

## 4. Implementation Approach

### WhatsApp Item Parser Design

The WhatsApp items column contains pipe-separated values like:
```
"1x Fried Rice & Chicken; 2x Jollof Rice; 1x Salad"
```

Parsing strategy:
1. Split by semicolon (;) → individual items
2. Parse each item: `(\d+)x\s+(.+)`
3. Match item_name to core.products.menu_id
4. Estimate unit price from order total / quantity (if not available)
4. Assign category from matched product

Product matching hierarchy:
1. Exact menu_id match
2. Exact item_name match (case-insensitive, trimmed)
3. Fuzzy match (Levenshtein distance ≤ 2)
5. Flag for manual review

### Flutterwave Payment Fix

Root cause: Flutterwave JSON files never loaded to staging in Phase 2.
Fix:
1. Load Flutterwave JSON files to staging.flutterwave_payments
2. Run reconciliation script
3. Load matched transactions to core.payments

### Bank Transfer Fix

Root cause: load_phase4_data.py reads from staging.bank_transfers but matched records have no payment_ref that conflicts.
Fix:
1. Ensure bank transfer payments have unique payment_ref (BT-{order_ref})
2. Insert into core.payments with correct classification

### Promotional Redemptions

Root cause: 30,716 records in staging but order_ref mostly empty.
Fix:
1. Match by customer_id + redeemed_at date proximity
2. Or by promo_code + campaign_id
2. Classify funding source

---

## 5. Validation Checklist

Each workstream must pass:
- [ ] Source-to-staging reconciliation
- [ ] Staging-to-core reconciliation
- [ ] Idempotency (re-run produces same result)
- [ ] Referential integrity (FK constraints pass)
- [ ] Monetary precision (no floating-point errors)
- [ ] Duplicate prevention (re-run = no new inserts)
- [ ] Financial reconciliation (totals match source)
- [ ] Privacy scan (no PII in analytical outputs)

---

## 6. Phase 4B Deliverables

1. `phase-4b-remediation-plan.md` (this document)
2. `phase-4b-whatsapp-item-integration-report.md`
3. `phase-4b-flutterwave-integration-report.md`
4. `phase-4b-bank-transfer-integration-report.md`
5. `phase-4b-promotional-redemption-integration-report.md`
5. `phase-4b-cost-allocation-framework.md`
6. `phase-4b-data-reconciliation-report.md`
6. `phase-4b-before-after-comparison.csv`
6. `phase-4b-data-quality-report.md`
6. `phase-4b-regression-test-report.md`
6. `phase-4b-exceptions-register.csv`
6. `phase-4b-sql-execution-register.csv`
6. `phase-4b-execution-log.md`
6. `phase-4b-completion-report.md`
7. `phase-5-readiness-assessment-updated.md`

---

## 7. Phase 5 Readiness Criteria (Post-Remediation)

| Area | Target | Current | Gap |
|------|--------|---------|-----|
| Product Performance | 100% items parsed | 0% WhatsApp | 32,718 items |
| Gross Margin | 100% products | 0% WhatsApp | Cost allocation needed |
| Contribution Margin | 100% orders | Partial | Delivery/rider costs |
| Operating Profit | Full coverage | No cost allocation | Cost framework |
| Customer 360 | Cross-channel | Partial | WhatsApp linkage |
| Promotional ROI | Full coverage | 0% in core | Promo integration |

---

## 8. Risk Register

| Risk | Likelihood | Impact | Mitigation |
|------|------------|--------|------------|
| WhatsApp product matching < 80% | Medium | High | Manual review queue |
| Flutterwave tx_ref collisions | Low | Medium | Collision detection |
| Bank transfer rider misclassification | Medium | Medium | Rider ID mapping |
| Promo redemption order linkage < 50% | High | Medium | Accept partial |
| Cost allocation assumptions | High | High | Sensitivity analysis |

---

## 9. Checkpoint Status

| Checkpoint | Status | Target Date |
|------------|--------|-------------|
| 1. Project & Backup Verification | ✅ Complete | Day 1 |
| 2. WhatsApp Item Parser | 🔄 In Progress | Day 1-2 |
| 3. Flutterwave Integration | ⏳ Pending | Day 2-3 |
| 5. Bank Transfer Integration | ⏳ Pending | Day 3 |
| 7. Promotional Integration | ⏳ Pending | Day 4 |
| 9. Cost Allocation Framework | ⏳ Pending | Day 5 |
| 11. Regression Testing | ⏳ Pending | Day 6 |
| 13. Corrected Baseline | ⏳ Pending | Day 6 |
| 15. Final Report | ⏳ Pending | Day 7 |

---

## 10. Authorization

This plan is authorized for execution. Any deviation from scope requires explicit approval.

**Authorized by**: Phase 4A completion report
**Executed by**: Phase 4B remediation team
**Review**: Phase 4B completion report