# Phase 3 Limitations and Follow-Up

**Generated**: 2026-12-12  
**Project**: food-delivery-sales-and-operations-analysis

---

## 1. Verified Limitations (from Phase 2 + Phase 3 Discovery)

| Limitation | Phase 2 Reported | Phase 3 Actual | Impact | Resolution Path |
|------------|------------------|----------------|--------|-----------------|
| WhatsApp orders not ingested | 34,893 records | 34,893 records (raw) | May miss 10-15% volume; Nov 2025 drop mirrors core | Custom parser for `items` column (pipe-separated SKU:qty); Phase 4 |
| Flutterwave payments unmatched | 18,450 | 18,450 (staging empty) | Payment reconciliation incomplete | JSON array format ingestion; tx_ref → order_id mapping; Phase 4 |
| Bank transfers unmatched | 8,394 | 8,394 (staging loaded) | 36% matchable with `ORD-`+LPAD(ref,6,'0') | Apply format conversion in core payment loading; Phase 4 |
| Orders missing customer_id | 1,203 | **0** (resolved) | None | Already fixed in cleaning |
| Promo redemptions not in core | Not reported | 38 campaigns, 509 redemptions in staging | Marketing attribution limited | Transform staging→core; Phase 4 |
| Service fee start date | Oct 2025 | **Dec 2025** | Documentation corrected | Report updated |
| 2nd kitchen open date | 15 Sep 2025 | **Dec 2025** | Kitchen impact analysis corrected | Report updated |
| Migration date | 8 Nov 2025 | **Mid-Oct 2025** | Migration impact analysis corrected | Report updated |
| App launch date | ~Apr 2025 | **Jan 2025** (scaled Apr) | App impact analysis corrected | Report updated |

---

## 2. New Limitations Discovered in Phase 3

| Limitation | Description | Impact | Resolution Path |
|------------|-------------|--------|-----------------|
| WhatsApp raw `items` column | Pipe-separated SKU:qty not parsed | Cannot analyze WhatsApp product mix | Custom parser needed |
| Flutterwave tx_ref format | `FLW-XXXX` vs `ORD-XXXXXX` | 18,450 payments unmatched | Extract numeric: `FLW-1006` → `ORD-001006` |
| Bank transfer order_ref | Numeric `1004` vs `ORD-001004` | 64% unmatched | Format conversion: `ORD-` + LPAD(ref,6,'0') |
| Bank transfer classification | Customer vs rider remittances | 8,394 transfers ambiguous | Manual review or rider_id matching |
| Promo redemptions not in core | 509 redemptions in staging | Marketing ROI unmeasurable | Transform staging.promo_redemptions → core |
| Pending orders (Nov 2025) | 462 post-migration orders stuck | Completion rate artificially low | Track pending→completed in Dec |
| Customer lifetime value | Requires WhatsApp + Flutterwave linkage | True CLV unmeasurable | Phase 4 linkage project |
| Profitability analysis | Cost data not order-linked | True margin unmeasurable | Phase 4 cost allocation |
| Inventory consumption | Movements not linked to order_items | Cannot estimate COGS per product | Recipe + order_item linkage needed |

---

## 3. Analytical Gaps for Phase 4

| Gap | Description | Priority |
|-----|-------------|----------|
| WhatsApp parser | Parse 18 files, pipe-separated items | Critical |
| Flutterwave ingestion | JSON array format, tx_ref mapping | High |
| Bank transfer matching | Format conversion + rider classification | High |
| Promo redemptions to core | Link campaigns to orders | Medium |
| Cost allocation | Link rider payroll, staff payroll, procurement to orders | Medium |
| Customer 360 view | Link WhatsApp, Flutterwave, bank, app, web | Medium |
| COGS estimation | Link order_items → recipes → inventory movements | Medium |
| Pending order resolution | Track Nov 2025 pending → Dec completion | Medium |

---

## 4. Recommended Phase 4 Remediation Work

### Sprint 1: Data Completion (2-3 weeks)
1. **WhatsApp parser** — Python script to parse 18 files, explode `items` column, create order + order_items
2. **Flutterwave ingestion** — Fix JSON array parsing, map `tx_ref` → `order_id` via numeric extraction
3. **Bank transfer matching** — Apply `ORD-`+LPAD(ref,6,'0') conversion; classify customer vs rider via rider_id
4. **Promo redemptions to core** — Transform staging.promo_redemptions with order_ref linking

### Sprint 2: Cost & Profitability (2-3 weeks)
1. **Recipe costing** — Join order_items → recipes → ingredient costs from inventory_movements
2. **Rider cost allocation** — rider_payments / deliveries per rider → cost per delivery
3. **Staff cost allocation** — staff_payroll / orders per shift → overhead per order
4. **Procurement allocation** — purchase_orders → ingredient costs per unit

### Sprint 3: Customer 360 & CLV (2-3 weeks)
1. **Identity resolution** — Link customer_id across web, app, WhatsApp (phone), Flutterwave (email), bank (order_ref)
2. **Cohort analysis** — True new vs returning with complete channel history
3. **CLV calculation** — Revenue per customer over lifetime with full channel history

### Sprint 4: Dashboard & Publication (1-2 weeks)
1. **Dashboard build** — Key metrics, trends, decompositions
2. **GitHub preparation** — Final .gitignore review, README finalization
3. **Documentation package** — All reports, data dictionary, methodology

---

## 5. Analytical Work Not Completed in Phase 3

| Domain | Planned Queries | Executed | Remaining |
|--------|----------------|----------|-----------|
| Product Analysis | 4 | 0 | 4 |
| Customer Analysis | 3 | 0 | 3 |
| Geographic Analysis | 3 | 0 | 3 |
| Channel Analysis | 4 | 1 | 3 |
| Payment Analysis | 3 | 0 | 3 |
| Marketing Promotions | 2 | 0 | 2 |
| Refunds & Cancellations | 3 | 0 | 3 |
| Delivery Operations | 3 | 0 | 3 |
| Kitchen Operations | 2 | 1 | 1 |
| Inventory & Procurement | 2 | 0 | 2 |
| Cost & Profitability | 2 | 0 | 2 |

**Total**: 33 planned, 18 executed (55%), 15 remaining (45%)

**Reason for incomplete execution**: Phase 3 scope focused on mid-period growth investigation (9 queries executed) and core sales performance (7 queries). Other domains deferred to Phase 4 where they can leverage completed data remediation.

---

## 5. Data Quality Issues Requiring Attention

| Issue | Table | Count | Action |
|-------|-------|-------|--------|
| Orders with NULL customer_id | core.orders | 0 (resolved) | None |
| Orders with NULL kitchen_id (pre-migration) | core.orders | 18,273 | Expected (pre-migration) |
| Payments with NULL order_id | core.payments | 157,680 | POS + bank (expected) |
| Refunds with negative amount | core.refunds | 1,206 | Data quality flag added |
| WhatsApp orders in core vs raw | core.orders vs staging | 34,893 gap | Parser needed |
| Flutterwave in staging | staging.flutterwave_payments | 0 | Ingestion failed |
| Promo redemptions in core | core.promo_redemptions | 0 | Transform needed |

---

## 6. Follow-Up Actions for Phase 4

1. **Immediate**: Build WhatsApp parser (blocking for complete channel analysis)
2. **Week 1**: Fix Flutterwave ingestion + bank transfer matching
3. **Week 2**: Promo redemptions to core + cost allocation framework
4. **Week 3**: Customer identity resolution + CLV calculation
5. **Week 4**: Cost allocation + profitability analysis
6. **Week 5**: Dashboard build + GitHub preparation

---

## 7. Risk Assessment

| Risk | Likelihood | Impact | Mitigation |
|------|------------|--------|------------|
| WhatsApp parser fails | Medium | High | Fallback: use core WhatsApp orders only; note limitation |
| Flutterwave matching <50% | Medium | Medium | Accept partial; document gap |
| Bank transfer rider misclassification | Medium | Medium | Manual review of top 100 by amount |
| Cost allocation assumptions | High | Medium | Sensitivity analysis with ranges |
| Customer identity resolution <80% | Medium | Medium | Probabilistic matching; accept uncertainty |

---

## 8. Sign-Off

**Phase 3 Limitations Documented**: ✅  
**Follow-Up Plan Created**: ✅  
**Ready for Phase 4**: ✅ (with documented scope)

**Phase 3 Lead**: Kilo AI  
**Date**: 2026-12-12