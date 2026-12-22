# Food Delivery Sales & Operations Analysis

A business analytics portfolio project examining food-delivery sales and operational performance using SQL, Python and Microsoft Power BI. The analysis covers order demand, revenue performance, sales channel contribution, order completion and fulfilment over an 18-month reporting period.

---

## Project overview

| Field | Description |
|---|---|
| **Project** | Food Delivery Sales & Operations Analysis |
| **Industry** | Food delivery |
| **Analysis focus** | Sales and operational performance |
| **Reporting period** | January 2025 – June 2026 (18 months) |
| **Primary analytical tool** | SQL (63% of analytical work) |
| **Supporting analytical tool** | Python (37% of analytical work) |
| **Dashboard platform** | Microsoft Power BI |

---

## Business context

A food-delivery business operating owned kitchens with employed riders across multiple ordering channels (website, mobile app, WhatsApp and Instagram/Facebook DMs). The analysis examines whether sales genuinely increased during the reporting period and what drove that change — order volume, order values, new fees, new channels, a second kitchen, or better data capture after a platform migration.

A secondary goal is to establish which operational and commercial questions can be answered from the available data, and which cannot, so that reporting does not overstate what the data supports.

---

## Business questions

- How did order volume change over the reporting period?
- How did gross revenue change over the reporting period?
- Which sales channels contributed the most orders and revenue?
- How did order completion differ across channels?
- How were orders distributed across their recorded outcomes?
- How did monthly order completion change over time?
- How did average delivery fees change from January to June 2026?
- What proportion of gross revenue came from delivery fees?
- How did service-fee revenue change after its introduction?

---

## Dataset overview

The dataset represents an altered and anonymised demonstration of real-world business experience, informed by operating circumstances in the food-delivery sector. It is not an untouched production database or a direct export of identifiable business records.

**Reporting period:** January 2025 – June 2026 (18 months)

**Currency:** Nigerian Naira (₦ / NGN). All monetary values are in NGN.

**Channels:** website, mobile app, WhatsApp, Instagram (Instagram/Facebook DMs)

**Kitchens:** KIT-001 (Bodija) and KIT-002 (Ring Road, first orders December 2025)

**System change:** An order-platform migration occurred mid-October 2025, changing order-ID format, status vocabulary and adding new columns (kitchen_id, service_fee).

**Commercial changes:** Service fee introduced December 2025; delivery-fee revision April 2026.

**Limitations:**
- All delivery dispatch/pickup/delivery timestamp columns are NULL, so delivery duration, on-time performance and rider efficiency cannot be computed.
- WhatsApp orders lack order references; some WhatsApp records have incomplete retained-export support.
- Promotion redemptions were matched in staging but are not represented in core tables.
- Flutterwave and bank-transfer payment populations remain partially unmatched.

The dataset has been altered and anonymised for analytical demonstration. It does not expose customer names, phone numbers or other personal identifiers.

---

## Technology stack

| Technology | Role | Contribution |
|---|---|---:|
| SQL | Primary analytical tool — data exploration, preparation, validation, aggregation, KPI calculations, business analysis | 63% |
| Python | Supporting analytical tool — data parsing, transformation and validation | 37% |
| Microsoft Power BI | Dashboard and reporting platform | — |

SQL was used for the majority of analytical work including data preparation, aggregation, business analysis and KPI calculation. Python supported data parsing and transformation tasks. Power BI was used for dashboard design and reporting.

### Technologies

![SQL](https://img.shields.io/badge/SQL-63%25-4479A1?style=for-the-badge&logo=postgresql&logoColor=white)
![Python](https://img.shields.io/badge/Python-37%25-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Microsoft Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)

### Tools and Platforms

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![Git](https://img.shields.io/badge/Git-F05032?style=for-the-badge&logo=git&logoColor=white)
![GitHub](https://img.shields.io/badge/GitHub-181717?style=for-the-badge&logo=github&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)

---

## Analytical workflow

**Data → SQL Analysis → Python → Power BI → Business Insights**

1. **Data:** Anonymised source exports across orders, order items, payments, refunds, deliveries, riders, kitchen, menu and campaign data.
2. **SQL Analysis:** 48 SQL queries covering database creation, staging and core table population, analytics views and 21 business questions (Q001–Q007, Q042–Q050).
3. **Python:** WhatsApp order book parsing and data transformation (see `python/parse_whatsapp.py`).
4. **Power BI:** Dashboard design and stakeholder reporting.
5. **Business Insights:** Five stakeholder dashboards presenting verified findings.

---

## Dashboard suite

Five stakeholder dashboards present the verified analytical findings. Each dashboard is embedded below with its key findings.

### Dashboard 1 — Business at a Glance

![Business at a Glance](dashboard/food_delivery_dashboard_01_business_at_a_glance.png)

Executive overview of overall food-delivery business performance across the reporting period.

**Key metrics:**
- Total orders: 48,904
- Gross revenue: ₦478,848,541
- Completed orders: 38,911 (79.57% completion rate)
- Reporting period: January 2025 – June 2026

**Business question answered:** What is the overall scale and performance of the food-delivery business?

---

### Dashboard 2 — Demand & Revenue Performance

![Demand & Revenue Performance](dashboard/02_demand_and_revenue_performance.png)

Monthly trends in order demand and gross revenue across the 18-month reporting period.

**Key metrics:**
- Gross revenue: ₦478.85m
- Total orders: 48,904
- Average monthly revenue: ₦26.60m
- Average monthly orders: 2,717
- Highest monthly revenue: May 2026 (₦49,445,300)
- Highest monthly orders: May 2026 (4,614)
- Lowest monthly revenue: January 2025 (₦11,567,095)
- Lowest monthly orders: November 2025 (1,163)

**Business question answered:** How did order demand and gross revenue change over the reporting period, and which months were strongest and weakest?

---

### Dashboard 3 — Sales Channel Performance

![Sales Channel Performance](dashboard/03_sales_channel_performance.png)

Comparison of sales channel performance across orders, completion and revenue.

| Channel | Orders | Completed | Gross revenue | Completion rate | Order share | Revenue share |
|---|---:|---:|---:|---:|---:|---:|
| Website | 28,379 | 25,800 | ₦278,534,591 | 90.91% | 58.03% | 58.17% |
| App | 12,944 | 6,183 | ₦126,673,494 | 47.77% | 26.47% | 26.45% |
| WhatsApp | 5,682 | 5,207 | ₦55,533,113 | 91.64% | 11.62% | 11.60% |
| Instagram | 1,899 | 1,721 | ₦18,107,343 | 90.63% | 3.88% | 3.78% |
| **Total** | **48,904** | **38,911** | **₦478,848,541** | **79.57%** | **100%** | **100%** |

**Key metrics:**
- Leading revenue channel: Website (₦278.53m, 58.17% of revenue)
- Leading order channel: Website (28,379 orders, 58.03% of orders)
- Highest completion: WhatsApp (91.64%)
- Lowest completion: App (47.77%)

**Business question answered:** Which sales channels contribute the most orders and revenue, and how does completion differ across channels?

---

### Dashboard 4 — Order Fulfilment & Operational Performance

![Order Fulfilment & Operational Performance](dashboard/04_order_fulfilment_and_operational_performance.png)

Order outcomes and completion performance over time.

| Outcome | Count | Share |
|---|---:|---:|
| Completed | 38,911 | 79.57% |
| Pending | 5,784 | 11.83% |
| Cancelled | 2,671 | 5.46% |
| Failed | 1,538 | 3.14% |
| **Total** | **48,904** | **100%** |

**Key metrics:**
- Completed orders: 38,911
- Completion rate: 79.57%
- Pending orders: 5,784
- Cancelled orders: 2,671
- Completion remained above 89% through October 2025, fell sharply in November 2025 (52.45%), and recovered partially in subsequent months.

**Business question answered:** How are orders distributed across outcomes, and how did monthly completion performance change over time?

---

### Dashboard 5 — Commercial Performance & Business Opportunities

![Commercial Performance & Business Opportunities](dashboard/05_commercial_performance_and_business_opportunities.png)

Commercial signals relating to delivery fees and service fees.

| KPI | Value |
|---|---:|
| January 2026 average delivery fee | ₦1,353.98 |
| June 2026 average delivery fee | ₦1,730.92 |
| January 2026 delivery-fee share | 10.31% |
| June 2026 delivery-fee share | 13.34% |
| Seven-month service-fee total (Dec 2025 – Jun 2026) | ₦4,695,120 |
| Highest monthly service fee | May 2026 (₦891,150) |

**Key metrics:**
- Average delivery fee increased from ₦1,353.98 (Jan 2026) to ₦1,730.92 (Jun 2026)
- Delivery-fee share of gross revenue rose from 10.31% to 13.34%
- Service fees first appeared December 2025 and totalled ₦4,695,120 over seven months

**Business question answered:** How did average delivery fees and delivery-fee share change, and what is the scale of service-fee revenue?

**Note:** Delivery fees and service fees are revenue components, not profit. No profitability or margin claims are made.

---

## Key findings

- **Revenue growth:** Gross revenue rose from ₦11.57m (Jan 2025) to a peak of ₦49.45m (May 2026), with November 2025 showing a sharp dip to ₦11.78m coinciding with the platform migration.
- **Channel dominance:** Website is the largest channel, contributing 58.03% of orders and 58.17% of revenue. The App has the lowest completion rate (47.77%), presenting a clear operational opportunity.
- **Completion:** Overall completion is 79.57%. Completion stayed above 89% from January to October 2025, collapsed to 52.45% in November 2025, and recovered to the 69–73% range through June 2026.
- **Delivery fees:** Average delivery fee increased ~28% from January to June 2026, and delivery fees grew from 10.31% to 13.34% of gross revenue.
- **Service fees:** Introduced December 2025, service fees totalled ₦4.70m over seven months, peaking at ₦891,150 in May 2026.

---

## Business implications

- The website channel drives the majority of orders and revenue, making it the priority channel for retention and experience investment.
- The App's 47.77% completion rate — well below WhatsApp's 91.64% — indicates a channel-specific fulfilment or checkout issue that warrants investigation.
- Completion performance was stable and strong through October 2025, then deteriorated sharply during the migration period (November 2025). Fulfilment operations should be reviewed around platform changes.
- Rising delivery fees and delivery-fee share suggest a shifting cost structure that may affect order economics; this should be monitored alongside order volume.
- Service fees have become a meaningful revenue component since December 2025 and should be tracked as a separate line item.

---

## Data integrity & validation

The project applies a disciplined approach to data handling and reporting. Every published figure is traceable to its underlying analytical result.

**Checks performed:**
- **Source-data inspection:** All 34 CSV query exports were inspected against their matching SQL query definitions.
- **Data structure checks:** Column names, data types and date coverage verified across Q001–Q007 and Q042–Q050 exports.
- **Missing-value and duplicate checks:** Null handling and duplicate records assessed during query development; 28 duplicate promo-redemption rows identified and documented.
- **Date and category validation:** Monthly series verified across all 18 months (January 2025 – June 2026); channel categories confirmed as website, app, WhatsApp and Instagram.
- **SQL calculation checks:** Baseline totals independently recalculated by summing Q002 monthly exports and Q021 channel exports — both agree exactly on 48,904 orders, 38,911 completed orders and ₦478,848,541 gross revenue.
- **Channel and overall reconciliation:** Channel orders (28,379 + 12,944 + 5,682 + 1,899 = 48,904), completed orders (25,800 + 6,183 + 5,207 + 1,721 = 38,911) and channel revenue (₦278,534,591 + ₦126,673,494 + ₦55,533,113 + ₦18,107,343 = ₦478,848,541) all reconcile to the baseline.
- **Dashboard-to-source verification:** Dashboard KPIs match the verified baseline figures above. Delivery-fee shares (10.31% → 13.34%) and service-fee totals (₦4,695,120) verified against Q002 monthly exports.

**Distinction:** Figures published here are verified against retained CSV exports. Independent Python recalculation was not performed for all metrics; where Python and SQL both address the same measure, results were cross-checked rather than independently recalculated.

**Limitations:**
- Revenue decomposition components do not fully reconcile to gross revenue (residual of ₦84,508,571, 17.6% of gross).
- Delivery timestamps are all NULL; delivery duration and on-time performance cannot be computed.
- WhatsApp item linkage is incomplete; promotion redemptions are not in core tables.
- The larger post-integration population (67,614 orders, ₦662,348,687, 57,321 completed) reported in earlier phase documents is not reproducible from retained CSV exports and is not published as verified.

Unresolved analytical limitations are documented rather than concealed, and no unsupported causal claims are made.

---

## Skills demonstrated

### Analytical Skills

![Data Cleaning](https://img.shields.io/badge/Data%20Cleaning-4479A1?style=for-the-badge)
![Data Validation](https://img.shields.io/badge/Data%20Validation-4479A1?style=for-the-badge)
![Exploratory Data Analysis](https://img.shields.io/badge/Exploratory%20Data%20Analysis-4479A1?style=for-the-badge)
![SQL Analytics](https://img.shields.io/badge/SQL%20Analytics-4479A1?style=for-the-badge)
![Data Reconciliation](https://img.shields.io/badge/Data%20Reconciliation-4479A1?style=for-the-badge)
![Business Intelligence](https://img.shields.io/badge/Business%20Intelligence-4479A1?style=for-the-badge)
![Data Visualisation](https://img.shields.io/badge/Data%20Visualisation-4479A1?style=for-the-badge)
![Operational Performance Analysis](https://img.shields.io/badge/Operational%20Performance%20Analysis-4479A1?style=for-the-badge)
![Revenue Analysis](https://img.shields.io/badge/Revenue%20Analysis-4479A1?style=for-the-badge)
![Business Reporting](https://img.shields.io/badge/Business%20Reporting-4479A1?style=for-the-badge)

---

## AI assistance

We used AI to accelerate selected parts of the project workflow, support analytical and documentation tasks, and improve efficiency. AI-assisted outputs were reviewed against the available analytical evidence, with emphasis on preserving data integrity and ensuring that published results remained grounded in the source data.

---

## Repository structure

```text
food-delivery-sales-and-operations-analysis/
│
├── dashboard/
│   ├── food_delivery_dashboard_01_business_at_a_glance.png
│   ├── 02_demand_and_revenue_performance.png
│   ├── 03_sales_channel_performance.png
│   ├── 04_order_fulfilment_and_operational_performance.png
│   └── 05_commercial_performance_and_business_opportunities.png
│
├── data/
│   └── csv/                          # Retained analytical CSV exports (34 files)
│
├── docs/
│   └── Data-Dictionary.md            # Field-level data definitions
│
├── python/
│   └── parse_whatsapp.py             # WhatsApp order book parser (sanitised)
│
├── sql/
│   ├── 02_sales_performance/         # Q001–Q007
│   ├── 14_timeline_growth_investigation/  # Q042–Q050
│   ├── database/                     # DDL (01–05) + legacy fix-ups
│   └── ingestion/                    # Population scripts (01–22)
│
├── sql-query-answers/                # Corresponding CSV exports (34 files)
│
├── README.md
├── LICENSE
└── .gitignore
```

---

## Reproducibility

**Requirements:** PostgreSQL 15+ (project ran on 18.1) with `uuid-ossp` and `pgcrypto` extensions, plus Python 3 with `pandas` for the WhatsApp parser.

**To inspect the SQL analysis:**
1. Review `sql/database/01_create_database.sql` through `05_create_constraints_indexes.sql` for schema definitions.
2. Review `sql/ingestion/01_populate_core_tables.sql` through `22_populate_remaining_final.sql` for population logic.
3. Open any `sql/*/*.sql` file alongside its matching `sql-query-answers/*/*.csv` to see the query definition and its result.

**To run the WhatsApp parser:**
1. Place WhatsApp order book CSV files in `data/raw/whatsapp_orders/`.
2. Run `python python/parse_whatsapp.py` to parse and output to `data/staging/whatsapp_parsed/`.
3. The script requires `pandas`; no database credentials are needed.

**Dashboard:** The five PNG images in `dashboard/` are visual exports. No editable `.pbix` Power BI project file is included in this repository.

---

## License

The code and documentation in this repository are released under the [MIT License](LICENSE). The dataset is anonymised and altered demonstration data; the MIT License does not grant redistribution rights over any third-party or private source data.