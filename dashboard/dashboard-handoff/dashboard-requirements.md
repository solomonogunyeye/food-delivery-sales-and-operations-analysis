# Dashboard Requirements Document

**Project**: Food Delivery Sales and Operations Analysis  
**Database**: food_delivery_analytics  
**Generated**: 2026-12-13  

---

## 1. Dashboard Purpose

This dashboard provides executive-level visibility into the sales and operational performance of a fictional food-delivery business in Ibadan, Nigeria (Jan 2025 – Jun 2026). It supports:

- **Executive Leadership**: Revenue tracking, growth monitoring, strategic decision-making
- **Operations Management**: Channel performance, delivery efficiency, kitchen utilization
- **Marketing**: Campaign effectiveness, promotional ROI, channel attribution
- **Operations**: Delivery performance, kitchen throughput, inventory management

---

## 2. Target Audience

| Role | Primary Questions |
|------|-------------------|
| CEO/Founder | Revenue growth, profitability, strategic direction |
| COO/Operations | Delivery efficiency, kitchen throughput, rider utilization |
| CMO/Marketing | Channel performance, campaign ROI, customer acquisition |
| Finance | Revenue trends, payment reconciliation, cost structure |
| Product Manager | Product performance, menu optimization, pricing |

---

## 3. Principal Business Questions

| # | Business Question | Priority |
|-----|-------------------|----------|
| 1 | What is the monthly revenue trend and growth trajectory? | Critical |
| 2 | Which channels drive the most revenue and orders? | Critical |
| 3 | Which products generate the most revenue and profit? | High |
| 4 | What is the customer retention and repeat purchase rate? | High |
| 5 | How do delivery zones and kitchens perform? | High |
| 6 | What is the payment success rate by channel? | High |
| 8 | What is the promotional ROI? | Medium |
| 9 | How do delivery zones and kitchens perform? | Medium |
| 9 | What are the customer acquisition and retention trends? | Medium |

---

## 4. Data Scope and Limitations

### Included in Scope
- 67,614 orders (Jan 2025 – Jun 2026)
- 57,321 completed orders
- ₦662.3M gross revenue
- 42,672 WhatsApp items integrated
- 811,470 payment records
- 1.36M delivery records

### Known Limitations (Must Be Disclosed on Dashboard)
- **WhatsApp items**: 32,718 items parsed but only 1,632/18,710 orders (8.7%) have item data
- **Promotional redemptions**: 24,120 matched in staging; 0 in core schema (not queryable)
- **Flutterwave payments**: 3,990 unmatched (61.9% of eligible)
- **Bank transfers**: 3,124 unmatched (63.8%), many rider settlements
- **Customer IDs**: 18,710 orders (27.7%) missing customer_id (mostly WhatsApp)
- **Delivery timestamps**: All NULL (dispatch, pickup, delivery timestamps)
- **Rider/Staff payroll**: Not in core schema (cost allocation incomplete)
- **Promotional redemptions**: 24,120 matched in staging; 0 in core schema
- **WhatsApp items**: 17,078 orders (91.3%) lack item data

---

## 4. Technical Requirements

- **Database**: PostgreSQL 18.1 (food_delivery_analytics)
- **Schemas**: staging, core, analytics, audit
- **Refresh**: Monthly (aligned with reporting cycle)
- **Access**: Read-only analytical access; no write permissions
- **Privacy**: All PII pseudonymized; no real PII in database

---

## 5. Success Criteria

| Criterion | Target |
|-----------|--------|
| Query response time | < 5 seconds for standard queries |
| Data freshness | Updated monthly (by 5th business day) |
| Uptime | 99.5% |
| Data freshness indicator | Visible on all pages |
| Limitation badges | Visible on all affected visualizations |