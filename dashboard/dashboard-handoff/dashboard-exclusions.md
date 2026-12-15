# Dashboard Exclusions — Unsupported Metrics

**Project**: Food Delivery Sales and Operations Analysis  
**Database**: food_delivery_analytics  
**Generated**: 2026-12-13  

---

## Purpose

This document explicitly identifies metrics that **must not be displayed as established facts** on any dashboard or report. These metrics are unsupported by current data, rely on incomplete populations, or require assumptions that cannot be validated with available evidence.

Each exclusion includes:
- **Metric name**
- **Reason for exclusion**
- **Impact if displayed**
- **Required condition for future inclusion**

---

## 1. Profitability & Margin Metrics

| Excluded Metric | Reason | Impact if Displayed | Required for Inclusion |
|---|---|---|---|
| **Gross Margin** | Product COGS incomplete (62% coverage; WhatsApp 38% gap) | Inflated margin; misleading profitability | WhatsApp items linked to products + procurement linkage |
| **Product Margin** | COGS missing for 38% of items (WhatsApp); no per-product cost | Misleading product profitability | Item-level COGS via recipe/procurement linkage |
| **Contribution Margin** | Delivery cost, marketing, overhead missing | Overstated profitability | Delivery cost per order + marketing attribution |
| **Operating Profit** | Most operating costs missing | False profitability picture | Complete cost allocation |
| **Net Profit** | Operating profit missing + taxes unknown | Fundamentally misleading | Full P&L with all cost categories |
| **Customer LTV** | WhatsApp revenue unattributed; churn calculation broken | Grossly underestimated LTV | Cross-channel identity resolution |

---

## 2. Promotional & Marketing Metrics

| Excluded Metric | Reason | Impact if Displayed | Required for Inclusion |
|---|---|---|---|
| **Promotional ROI** | 0/30,716 redemptions in core schema; 24,120 matched in staging only | False zero ROI; misleading campaign effectiveness | Create `core.promo_redemptions` table + ETL |
| **Campaign ROI** | Spend tracked; redemptions not linked to orders in core | False ROI; cannot attribute revenue | ETL: staging.promo_redemptions → core.promo_redemptions |
| **Promo Redemption Rate** | 24,120 matched in staging; 0 in core | Understated redemption rates | Core.promo_redemptions table + ETL |
| **Discount Attribution** | WhatsApp discounts unlinked to orders | Discount impact understated | WhatsApp order_ref linkage |
| **Campaign Attribution** | No order_ref in promo redemptions | Cannot attribute orders to campaigns | Order linkage in promo schema |

---

## 3. Customer Analytics

| Excluded Metric | Reason | Impact if Displayed | Required for Inclusion |
|---|---|---|---|
| **Customer LTV** | 27.7% orders missing customer_id (WhatsApp 73.4%) | Grossly underestimated LTV | Cross-channel identity resolution |
| **Repeat Purchase Rate** | WhatsApp orders lack customer_id (73.4% gap) | Understated repeat rate | WhatsApp customer linkage |
| **Monthly Retention** | WhatsApp cohorts missing | Biased retention curves | WhatsApp customer linkage |
| **Cohort Retention** | WhatsApp cohorts missing | Biased retention curves | Cross-channel identity resolution |
| **RFM Segmentation** | 27.7% orders lack customer_id | Segments biased toward web/app | Identity resolution |
| **Customer Acquisition Cost** | Promo redemptions not in core; marketing spend unlinked | CAC inaccurate | Promo redemptions in core + marketing spend linkage |
| **Channel Attribution** | WhatsApp orders lack customer_id | Channel mix distorted | Cross-channel identity resolution |

---

## 4. Payment & Financial Metrics

| Excluded Metric | Reason | Impact if Displayed | Required for Inclusion |
|---|---|---|---|
| **Flutterwave Payment Success Rate** | 38.1% match rate (61.9% unmatched) | Overstates failures | Fix ingestion + re-match 3,990 |
| **Bank Transfer Success Rate** | 36.2% matched; 63.8% unmatched | Misleading success rate | Order ingestion + rider classification |
| **Payment Reconciliation Rate** | 78.7% of orders have matched payment | Overstates reconciliation | Flutterwave ingestion fix + bank transfer matching |
| **Refund Rate (WhatsApp)** | WhatsApp refunds unmatched to orders | Understated refund rate | WhatsApp refund linkage |
| **Payment Channel Attribution** | 1.7M Flutterwave unmatched; 3,124 bank unmatched | Channel mix distorted | Ingestion fix + rider classification |
| **Refund Rate by Channel** | WhatsApp refunds unlinked | Channel refund rates wrong | WhatsApp refund linkage |

---

## 3. Product & Category Metrics

| Excluded Metric | Reason | Impact if Displayed | Required for Inclusion |
|---|---|---|---|
| **Product Revenue (Total)** | 38% of items (WhatsApp) unlinked to products | Understates top products | WhatsApp item parsing + product linkage |
| **Product Margin** | No COGS for WhatsApp items; procurement linkage incomplete | Margin inflated/deflated | Recipe → ingredient → procurement linkage |
| **Category Performance** | WhatsApp items (38% of volume) missing categories | Category mix distorted | WhatsApp item parsing + category mapping |
| **Top Products by Revenue** | Missing WhatsApp top items | Ranking distorted | WhatsApp item parsing |
| **Product Margin** | No COGS for WhatsApp items | Margin wrong | Product COGS complete |
| **Category Margin** | Same as above | Category margin wrong | Category COGS complete |

---

## 4. Customer Analytics

| Excluded Metric | Reason | Impact if Displayed | Required for Inclusion |
|---|---|---|---|
| **Customer LTV** | 27.7% orders missing customer_id | Severely underestimated | Cross-channel identity resolution |
| **Repeat Purchase Rate** | WhatsApp 73.4% orders lack customer_id | Severely understated | WhatsApp customer linkage |
| **Monthly Retention** | WhatsApp cohorts missing | Retention underestimated | WhatsApp customer linkage |
| **Cohort Retention** | WhatsApp cohorts missing | Biased retention curves | Cross-channel identity resolution |
| **RFM Segmentation** | 27.7% orders excluded | Segments biased to web/app | Cross-channel ID resolution |
| **Repeat Purchase Rate** | 42.1% reported; actual higher | Understated repeat rate | WhatsApp customer linkage |
| **RFM Segments** | 27.7% orders unassigned | Segments biased to web/app | Cross-channel ID |
| **Customer Acquisition Cost** | Promo redemptions not in core | CAC inflated | Promo redemptions → core |
| **Channel Attribution** | WhatsApp isolated | Attribution wrong | Cross-channel linkage |

---

## 4. Delivery & Operations

| Excluded Metric | Reason | Impact if Displayed | Required for Inclusion |
|---|---|---|---|
| **Avg Delivery Duration** | All timestamps NULL (1.36M records) | Cannot calculate | Dispatch log ingestion |
| **Avg Pickup-to-Delivery** | All timestamps NULL | Cannot calculate | Dispatch log ingestion |
| **Avg Pickup-to-Dispatch** | All timestamps NULL | Cannot calculate | Dispatch log ingestion |
| **Rider Efficiency** | No rider payroll; timestamps NULL | Cannot calculate efficiency | Rider payroll + timestamps |
| **Delivery Duration by Zone** | Timestamps NULL | Cannot analyze | Timestamp remediation |
| **Pickup-to-Delivery Time** | Timestamps NULL | Cannot measure | Dispatch log ingestion |
| **Rider Efficiency** | No cost data; timestamps NULL | Cannot calculate | Rider payroll + timestamps |
| **Kitchen Prep Time** | No prep timestamps | Cannot measure | Kitchen log ingestion |

---

## 4. Promotional & Marketing

| Excluded Metric | Reason | Impact if Displayed | Required for Inclusion |
|---|---|---|---|
| **Promo ROI** | 0/30,716 redemptions in core | False zero ROI | Core promo table + ETL |
| **Campaign Attribution** | No order_ref in promo redemptions | Cannot attribute orders | Order linkage in promo schema |
| **Promo Redemption Rate** | 24,120 matched in staging; 0 in core | Understated redemption | Core promo table + ETL |
| **Discount Attribution** | WhatsApp discounts unlinked to orders | Discount impact understated | WhatsApp order_ref linkage |
| **Promo Cost Allocation** | Business/partner funding unknown | Cost allocation wrong | Funding source field |

---

## 5. Delivery & Operations

| Excluded Metric | Reason | Impact if Displayed | Required for Inclusion |
|---|---|---|---|
| **Avg Delivery Duration** | All timestamps NULL (1.36M records) | Cannot calculate | Dispatch log ingestion |
| **Avg Pickup-to-Delivery** | All timestamps NULL | Cannot calculate | Dispatch log ingestion |
| **Avg Pickup-to-Dispatch** | All timestamps NULL | Cannot calculate | Dispatch log ingestion |
| **Rider Efficiency** | No rider payroll; timestamps NULL | Cannot calculate | Rider payroll + timestamps |
| **Delivery Duration by Zone** | Timestamps NULL | Cannot analyze | Dispatch log ingestion |
| **Pickup-to-Delivery Time** | Timestamps NULL | Cannot measure | Dispatch log ingestion |
| **Rider Workload (time-based)** | No timestamps; no payroll | Cannot calculate | Rider payroll + timestamps |
| **Kitchen Prep Time** | No prep timestamps | Cannot measure | Kitchen log ingestion |
| **Cancellation Reason Analysis** | 5,876 cancelled; reasons in outcome field | Partial | Outcome field analysis |

---

## 6. Customer Analytics

| Excluded Metric | Reason | Impact if Displayed | Required for Inclusion |
|---|---|---|---|
| **Customer LTV** | 27.7% orders missing customer_id | Severely underestimated | Cross-channel ID resolution |
| **Repeat Purchase Rate** | 73.4% WhatsApp orders lack customer_id | Severely understated | WhatsApp customer linkage |
| **Monthly Retention** | WhatsApp cohorts missing | Biased retention curves | WhatsApp customer linkage |
| **Cohort Retention** | WhatsApp cohorts missing | Biased retention curves | Cross-channel ID resolution |
| **RFM Segmentation** | 27.7% orders excluded | Segments biased to web/app | Identity resolution |
| **Repeat Purchase Rate** | 42.1% reported; actual higher | Understated repeat rate | WhatsApp customer linkage |
| **RFM Segments** | 27.7% orders excluded | Segments biased to web/app | Identity resolution |
| **Customer Acquisition Cost** | Promo redemptions not in core | CAC inflated | Promo redemptions → core |
| **Channel Attribution** | WhatsApp isolated | Attribution wrong | Cross-channel linkage |

---

## 6. Delivery & Operations

| Excluded Metric | Reason | Impact if Displayed | Required for Inclusion |
|---|---|---|---|
| **Avg Delivery Duration** | All timestamps NULL (1.36M records) | Cannot calculate | Dispatch log ingestion |
| **Avg Pickup-to-Delivery** | All timestamps NULL | Cannot calculate | Dispatch log ingestion |
| **Avg Pickup-to-Dispatch** | All timestamps NULL | Cannot calculate | Dispatch log ingestion |
| **Rider Efficiency** | No rider payroll; timestamps NULL | Cannot calculate | Rider payroll + timestamps |
| **Delivery Duration by Zone** | Timestamps NULL | Cannot analyze | Dispatch log ingestion |
| **Pickup-to-Delivery Time** | Timestamps NULL | Cannot measure | Dispatch log ingestion |
| **Rider Workload (time)** | No timestamps; no payroll | Cannot calculate | Rider payroll + timestamps |
| **Kitchen Prep Time** | No prep timestamps | Cannot measure | Kitchen log ingestion |
| **Cancellation Reason Analysis** | 5,876 cancelled; reasons in outcome field | Partial | Outcome field analysis |

---

## 6. Customer Analytics

| Excluded Metric | Reason | Impact if Displayed | Required for Inclusion |
|---|---|---|---|
| **Customer LTV** | 27.7% orders missing customer_id | Severely underestimated | Cross-channel ID resolution |
| **Repeat Purchase Rate** | 73.4% WhatsApp orders lack customer_id | Severely understated | WhatsApp customer linkage |
| **Monthly Retention** | WhatsApp cohorts missing | Biased retention curves | WhatsApp customer linkage |
| **Cohort Retention** | WhatsApp cohorts missing | Biased retention curves | Cross-channel ID resolution |
| **RFM Segmentation** | 27.7% orders excluded | Segments biased to web/app | Identity resolution |
| **Repeat Purchase Rate** | 42.1% reported; actual higher | Understated repeat rate | WhatsApp customer linkage |
| **RFM Segments** | 27.7% orders excluded | Segments biased to web/app | Identity resolution |
| **Customer Acquisition Cost** | Promo redemptions not in core | CAC inflated | Promo redemptions → core |
| **Channel Attribution** | WhatsApp isolated | Attribution wrong | Cross-channel linkage |

---

## 7. Color Coding for Limitation Badges

| Badge | Color | Usage |
|---|---|---|
| 🔴 **BLOCKED** | Red | Analysis not possible; missing critical data |
| 🟡 **LIMITED** | Yellow | Analysis possible with caveats |
| 🟢 **READY** | Green | No significant limitations |

---

## 8. Mandatory Display Rules

1. **Every visualization with a LIMITED or BLOCKED metric MUST display the appropriate badge**
2. **Badge must be clickable/toggable** to show limitation detail
3. **Badges must appear** in dashboard header, visualization title, or tooltip
4. **Hover/click on badge** shows detailed limitation description
5. **Export/PDF** must include limitation disclaimers
5. **Export/Download** must include limitation disclaimers in footer

---

## 9. Maintenance

| Trigger | Action |
|---|---|
| New data source added | Re-evaluate all affected metrics |
| Schema change | Re-validate all affected KPIs |
| New remediation completed | Update status from BLOCKED/LIMITED to READY |
| Schema migration | Re-validate all KPI definitions |

---

*Dashboard Exclusions v1.0 | Generated 2026-12-13 | Database: food_delivery_analytics*