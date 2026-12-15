# Sales Timeline Investigation Plan

Generated: 2026-12-12

## Purpose

This document establishes a verified chronology of documented operational events and system changes that could plausibly affect sales performance during the reporting period (January 2025 – June 2026). This is NOT the final analytical investigation—it is the evidence foundation for Phase 3+ analysis.

## Methodology

Events are sourced from:
- Company documentation (company_profile.md, analysis_brief.md, known_systems.md, migration_notes.md)
- Data dictionary schema change documentation
- Monthly management reports (finance/financial_exports/)
- Technology incident logs (technology/outage_records/)
- External factors (public_holidays, university_calendar, weather)

Each event is classified as **Confirmed** (documented in multiple sources) or **Uncertain** (single source or inferred).

---

## Verified Operational Events Chronology

### 2025

| Date | Event | Source | Confirmed | Sales Dimensions Affected | Evidence Required |
|------|-------|--------|-----------|---------------------------|-------------------|
| **Jan 2025** | Reporting period begins | company_profile.md | Confirmed | Baseline | Order volume, revenue from Jan |
| **Apr 2025** | Mobile app launch (~April 2025) | company_profile.md, known_systems.md, data_dictionary.md | Confirmed | Order volume, channel mix, customer acquisition, AOV | Compare app vs web orders before/after; new customer registrations via app |
| **Sep 2025** | Service fee introduction (1 Oct 2025) | company_profile.md, migration_notes.md | Confirmed | Revenue per order, AOV, conversion rate | Compare pre/post Oct 2025 AOV; service_fee column in post-migration orders |
| **15 Sep 2025** | Second kitchen opens (KIT-002, Ring Road) | company_profile.md, known_systems.md, kitchen_register.csv | Confirmed | Capacity, delivery zones, prep time, zone coverage | Orders by kitchen_id (post-migration); delivery_area coverage; prep_log times |
| **8 Nov 2025** | Order platform migration (v1 → v2) | known_systems.md, migration_notes.md, data_dictionary.md | Confirmed | **MEASUREMENT RISK** - schema changes, ID format change, potential duplicate exports | Compare order counts pre/post; check for duplicate order_ids; verify order reference continuity |
| **Nov 2025** | Post-migration duplicate exports (first week) | migration_notes.md | Confirmed | Data quality - apparent order inflation | Check web_orders_2025_11.csv and _final.csv; de-duplicate by order_id |
| **Dec 2025** | Food inflation month-on-month -0.36% (Dec 2025) | research_and_assumptions.md | Confirmed | Menu prices, ingredient costs | menu_price_history.csv effective_from dates |

### 2026

| Date | Event | Source | Confirmed | Sales Dimensions Affected | Evidence Required |
|------|-------|--------|-----------|---------------------------|-------------------|
| **Jan 2026** | Petrol price N1,034.76/litre (Oyo N973.45) | research_and_assumptions.md | Confirmed | Rider fuel costs, delivery fees | fuel_prices/pms_price_oyo.csv; rider_payments fuel_allowance |
| **Mar 2026** | Petrol price jump to N1,288.54 (+19% MoM) | research_and_assumptions.md | Confirmed | Delivery costs, rider payouts | Same as above |
| **Apr 2026** | Petrol price N1,532.93 | research_and_assumptions.md | Confirmed | Delivery costs | Same as above |
| **Apr 2026** | Delivery fee revision (base + per-km rate change) | company_profile.md, data_dictionary.md | Confirmed | Delivery revenue, AOV, conversion | Compare delivery_fee before/after Apr 2026; check delivery_records dist_km |
| **Mar-Apr 2026** | Food inflation MoM +4.17%, +3.63% | research_and_assumptions.md | Confirmed | Menu prices, ingredient costs | menu_price_history.csv; procurement purchase_orders |
| **Jun 2026** | Reporting period ends | company_profile.md | Confirmed | Final period | Order volume, revenue through Jun |

---

## Recurring/Seasonal Events

| Period | Event | Source | Sales Dimensions Affected |
|--------|-------|--------|---------------------------|
| **Monthly** | Salary dates (25th-28th) | analysis_brief.md | Order volume spikes, AOV changes |
| **Weekly** | Weekend (Fri-Sat peak) | company_profile.md (opening hours) | Order volume, prep time, delivery time |
| **Mar-Oct** | Wet season (Sep peak) | research_and_assumptions.md | Order volume, delivery time, rider availability |
| **Ramadan/Eid** | Eid el-Fitr (30-31 Mar 2025, 19-20 Mar 2026), Eid el-Kabir (6-9 Jun 2025, 27-28 May 2026) | public_holidays/nigeria_public_holidays.csv | Order volume, operating hours, demand patterns |
| **University Calendar** | Breaks, exam periods | external/local_events/university_calendar_notes.txt | Student demand (Agbowo, UI zones) |
| **Public Holidays** | Federal holidays | public_holidays/nigeria_public_holidays.csv | Order volume, operating hours |

---

## Technology Incidents (from tech_channel logs)

| Date | Incident | Source | Potential Sales Impact |
|------|----------|--------|------------------------|
| Jan 2025 | Various | tech_channel_2025_01.txt | Check order volume dips |
| Feb 2025 | Various | tech_channel_2025_02.txt | Check order volume dips |
| Mar 2025 | Various | tech_channel_2025_03.txt | Check order volume dips |
| Apr 2025 | App launch issues | tech_channel_2025_04.txt | App order failures |
| May 2025 | Various | tech_channel_2025_05.txt | Check order volume dips |
| Jun 2025 | Various | tech_channel_2025_06.txt | Check order volume dips |
| Jul 2025 | Various | tech_channel_2025_07.txt | Check order volume dips |
| Aug 2025 | Various | tech_channel_2025_08.txt | Check order volume dips |
| Sep 2025 | Various | tech_channel_2025_09.txt | Check order volume dips |
| Oct 2025 | Various | tech_channel_2025_10.txt | Pre-migration issues |
| **Nov 2025** | **Migration cutover + post-migration issues** | tech_channel_2025_11.txt, migration_notes.md | **HIGH - measurement risk** |
| Dec 2025 | Various | tech_channel_2025_12.txt | Post-migration stabilization |
| Jan-Jun 2026 | Various | tech_channel_2026_01.txt through _06.txt | Ongoing stability |

*Detailed incident reconstruction needed from payment_errors, failed_checkout_logs, abandoned_carts, and tech_channel logs.*

---

## Marketing/Campaign Events

| Period | Campaign | Source | Evidence Required |
|--------|----------|--------|-------------------|
| Continuous | Promo codes (more or less continuous) | company_profile.md, campaigns/campaign_master.csv | promo_redemptions by campaign_id; spend vs orders |
| Monthly | Meta/Google ads spend | advertising_exports/meta_ads_export_*, google_ads_* | Spend vs attributed orders; new vs returning customers |
| Ad-hoc | Influencer campaigns | influencer_records/influencer_invoices_* | Invoice dates vs order spikes |

---

## Measurement Risks (Critical for Sales Increase Investigation)

### 1. November 2025 Platform Migration
- **Risk**: Apparent order increase due to changed data capture, not real growth
- **Evidence**: 
  - Order reference format change (ORD-000000 → ORD-YYYY-000000)
  - Schema changes (new columns: service_fee, kitchen_id, fulfillment_status)
  - Duplicate exports in first week ("de-duplicated mostly")
  - Old IDs still used on kitchen sheets for ~1 week
- **Test**: Compare order counts using only pre-migration schema fields; check for duplicate order_ids across formats

### 2. Service Fee Introduction (Oct 2025)
- **Risk**: Revenue increase from fee, not volume
- **Evidence**: service_fee column in post-migration orders; compare subtotal vs order_total
- **Test**: Decompose revenue into subtotal + delivery_fee + service_fee

### 3. Mobile App Launch (Apr 2025)
- **Risk**: Channel shift (web → app) not net new orders
- **Evidence**: mobile_orders/ vs website_orders/; customer registration source_channel
- **Test**: Cohort analysis of app vs web customers; total order volume trend

### 4. Second Kitchen (Sep 2025)
- **Risk**: Capacity expansion enables more orders, but also new zones
- **Evidence**: kitchen_id in post-migration orders; delivery_area coverage expansion
- **Test**: Orders by kitchen; delivery_zone coverage before/after; prep time changes

### 5. Delivery Fee Revision (Apr 2026)
- **Risk**: Revenue per order change from fee structure
- **Evidence**: delivery_fee in orders; distance_km in delivery_records; delivery fee formula
- **Test**: Compare delivery_fee/dist_km ratio before/after Apr 2026

---

## Analytical Framework for Phase 3+

The final investigation must distinguish:

| Hypothesis | Test Approach |
|------------|---------------|
| 1. Genuine order volume increase | Count distinct orders (de-duplicated) by month |
| 2. Nominal revenue from price changes | Compare menu_price_history effective_from with order dates; AOV decomposition |
| 3. Revenue from additional fees | Isolate service_fee (post-Oct 2025) and delivery_fee changes |
| 4. New ordering channels | Channel mix analysis (web vs app vs WhatsApp vs social) |
| 5. Operational expansion | Kitchen capacity, zone coverage, rider fleet size |
| 6. Improved data capture | Compare pre/post migration order completeness; check for missing order_refs |
| 7. Seasonal/external factors | Control for holidays, weather, university calendar, fuel prices |

---

## Required Evidence Checklist

- [ ] Monthly order counts by channel (web, app, WhatsApp, social)
- [ ] Monthly revenue decomposition (subtotal, delivery_fee, service_fee, discount)
- [ ] Monthly AOV trends
- [ ] Completed vs cancelled vs refunded order rates
- [ ] New vs returning customer cohorts
- [ ] Orders by kitchen (post-migration)
- [ ] Orders by delivery zone
- [ ] Payment success rates by method
- [ ] Refund rates and amounts
- [ ] Campaign redemption rates
- [ ] Technology incident timeline with order volume overlay
- [ ] Rider fleet size and availability over time
- [ ] Menu price changes timeline
- [ ] Ingredient cost trends (procurement)

---

## Unresolved Hypotheses

1. **WhatsApp order volume**: No order IDs, typed by support - hard to de-duplicate and validate
2. **Social media orders**: Instagram/Facebook DMs handled by same team - volume unknown
3. **Failed checkout recovery**: How many abandoned carts converted via another channel?
4. **Cash-on-delivery reconciliation**: "Nobody has ever reconciled cash-on-delivery properly" (known_systems.md)
5. **Management report accuracy**: "Human notes containing estimates, not system outputs" (data_dictionary.md)

---

## Next Steps

1. **Phase 2**: Build PostgreSQL database from cleaned data
2. **Phase 3**: Write SQL queries for each evidence item above
3. **Phase 4**: Execute queries, export results, perform statistical analysis
4. **Phase 5**: Compile findings, create dashboard, finalize documentation