# Food Delivery Sales and Operations Analysis

**Reporting period:** 1 January 2025 – 30 June 2026 (18 months)
**Database:** `food_delivery_analytics` (PostgreSQL 18.1)
**Repository contents:** PostgreSQL analytical SQL (`sql/`) and executed query results (`sql-query-answers/`)

---

## 1. Project overview

### 1.1 Purpose and business problem

This project is an end-to-end sales and operations analytics study of a food-delivery
business in Ibadan, Nigeria, with owned kitchens, employed riders and several ordering
channels (website, mobile app, WhatsApp and social DMs).

The business problem the project was built to answer was:

> *Did sales genuinely increase during the middle of the reporting period, and if so, what
> drove the increase — more orders, higher order values, new fees, new channels, a second
> kitchen, or better data capture after a platform migration?*

A secondary goal was to establish which operational and commercial questions can be
answered from the available data and which cannot, so that reporting does not overstate
what the data supports.

### 1.2 Scope and objectives

| Objective | Outcome |
|-----------|---------|
| Audit and prepare the source data (inventory, profiling, privacy, cleaning) | Completed in Phase 1 |
| Build a governed PostgreSQL analytical database | Completed in Phase 2 |
| Define metrics and business questions; execute the query catalogue | Completed in Phase 3 |
| Integrate previously excluded datasets and reconcile payments | Completed in Phases 4 and 4B |
| Document findings, limitations and handover material | Completed in Phase 5 |

Tasks that were **proposed but never executed**, and are documented as such in section 8:
integrating promotional redemptions into the `core` schema, building a Customer 360 / CLV
model, and building a true profitability model (COGS, delivery cost, staff cost per order).

### 1.3 Business context

- **Market:** Ibadan, Oyo State, Nigeria. Currency: Nigerian Naira (₦ / NGN), all monetary
  values in the dataset and in the query results are NGN.
- **Channels:** `website`, `app`, `whatsapp`, `instagram` (Instagram/Facebook DMs).
- **Kitchens:** `KIT-001` (Bodija, opened September 2024) and `KIT-002` (Ring Road, first
  orders December 2025 — see section 6.1).
- **Delivery zones:** 89 distinct delivery-zone strings in `core.delivery_zones`, derived
  from free-text checkout entries (the Phase 1 cleaning normalised to 17 standard zones;
  both counts appear in the project record — see section 6.4).
- **Major system change:** order-platform migration (schema, order-ID format and status
  vocabulary changed), dated mid-October 2025 in the corrected analysis (section 6.1).
- **Commercial changes:** service fee introduced December 2025 (section 6.1); delivery-fee
  revision April 2026 (confirmed).

### 1.4 Reporting period

All analytical SQL filters on `order_date BETWEEN '2025-01-01' AND '2026-06-30'`.

### 1.5 Intended users and business value

| User | Value |
|------|-------|
| Business owner / executive | Verified sales baseline, growth decomposition, correction of earlier mis-dated events |
| Operations manager | Channel mix, kitchen split, delivery-operations limitations |
| Finance / payments | Payment-reconciliation match rates and the exact size of the unmatched populations |
| Analyst / reviewer taking over | Metric definitions, data-quality register, explicit unresolved discrepancies |

---

## 2. Data provenance and privacy

### 2.1 Provenance

The initial dataset mirrors the real operational circumstances of a food-delivery business
(informed by the project owner's own operating experience), but it has been **altered and
anonymised for analytical explanation and demonstration**. Source files were supplied as
archives (`files.zip` / `FOODTECH_RAW_DATA.zip`, 996 nested files across CSV, JSON, JSONL,
TXT, LOG, MD and XLSX). The raw and cleaned data layers (`data/raw-original/`,
`data/raw-redacted/`, `data/cleaned/`) are **not published in this repository**; only SQL
and aggregated query results are retained.

**This repository does not contain the original private business records.** The figures in
the result exports describe the anonymised analytical dataset only. An earlier README
described the dataset as wholly "synthetic/generated fiction"; the project record also
describes it as "mirrors real operational circumstances … altered and anonymised". Both
statements are preserved here rather than merged, and the accurate framing is: *anonymised,
altered operational data used for analytical demonstration, not a live export of real
customer transactions.*

### 2.2 Privacy and anonymisation measures (as evidenced in the Phase 1 records)

| Measure | Detail |
|---------|--------|
| Deterministic pseudonymisation | Customers → `CUSTOMER_00001…` (5,294 unique), riders → `RIDER_00001…` (34), employees → `EMPLOYEE_00001…` (66), suppliers → `SUPPLIER_00001…` (~50). Same source value → same pseudonym across all files. |
| Masking | Phone numbers: last four digits → `XXXX`. Emails: local part → `x***@domain`. |
| Generalisation | GPS coordinates rounded to 2 decimal places (~1 km). |
| Redaction | Establishment name replaced with `REDACTED` throughout. |
| Exclusion from publication | WhatsApp/chat exports (~40), bank-record text files (18), identity notes (18), financial management notes (18), tech channel logs (18), kitchen/rider WhatsApp logs (~20), `.privacy_mappings/` (4 mapping files), `data/raw-original/`, 2 `.xlsx` financial workbooks. |
| Verification | Automated scan over 996 files: 455 files flagged, all real structured-data indications were false positives (area names such as "Ring Road", "Iwo Road"); 0 real PII findings in structured data. |
| Analytical identifiers retained | Order IDs, customer IDs, rider IDs, employee IDs, menu IDs, kitchen IDs, transaction references. |

**Residual privacy risk recorded in Phase 1:** indirect re-identification from order
patterns combined with zone and time; unstructured PII in TXT/LOG/MD exports (excluded
from publication).

---

## 3. Repository structure

```
food-delivery-sales-and-operations-analysis/
├── README.md                     # This file — principal project record
├── .gitignore                    # Excludes data layers, mappings, secrets, temp files
│
├── sql/                          # PostgreSQL materials (retained)
│   ├── database/                 # 01–05: database, staging, core, views, constraints/indexes
│   ├── ingestion/                # 01–22: population scripts (staging → core)
│   ├── 02_sales_performance/     # Q001–Q007
│   └── 14_timeline_growth_investigation/   # Q042–Q050
│
└── sql-query-answers/            # Executed query results (CSV), mirroring sql/ layout
    ├── 02_sales_performance/     # Q001–Q007 (plus Q007_weekly_pattern.csv)
    ├── 06_channel_analysis/      # Q021_channel_performance.csv
    └── 14_timeline_growth_investigation/   # Q042–Q050, multi-result queries split into files
```

### 3.1 What is in `sql/`

| Path | Contents | Notes |
|------|----------|-------|
| `sql/database/01_create_database.sql` | Creates `food_delivery_analytics`; schemas `staging`, `core`, `analytics`, `audit`; extensions `uuid-ossp`, `pgcrypto` | Verified |
| `sql/database/02_create_staging_tables.sql` | 30 `staging.*` tables + 3 `audit.*` tables (`ingestion_log`, `table_row_counts`, `validation_results`) | Counted directly in the file |
| `sql/database/03_create_core_tables.sql` | 15 `core.*` tables: `customers`, `kitchens`, `delivery_zones`, `products`, `product_price_history`, `orders`, `order_items`, `payments`, `refunds`, `deliveries`, `riders`, `staff`, `inventory_movements`, `procurement`, `campaigns` | Counted directly in the file (see section 6.4 re "16 tables") |
| `sql/database/04_create_analytics_views.sql` | 14 views: `daily_sales`, `monthly_sales`, `channel_performance`, `kitchen_performance`, `zone_performance`, `product_performance`, `customer_cohorts`, `payment_reconciliation`, `delivery_performance`, `refund_analysis`, `promo_effectiveness`, `weekly_sales`, `migration_impact`, `service_fee_impact` | `promo_effectiveness` reads `staging.promo_redemptions`, not a `core` table |
| `sql/database/05_create_constraints_indexes.sql` | 12 `FOREIGN KEY` constraints (the 15 inline `REFERENCES` clauses in `03_create_core_tables.sql` plus these), check constraints, 12 indexes | Some check constraints were later relaxed by scripts since removed (e.g. `line_total_ngn >= -1000000`) |
| `sql/ingestion/01–22_*.sql` | Sequential population scripts, including superseded variants (`*_fixed`, `*_final`) kept as the execution record | See section 5 |

### 3.2 What is in `sql-query-answers/`

| Query | Result file(s) | Rows | Populated? |
|-------|----------------|------|-----------|
| Q001 | `Q001_total_gross_revenue.csv` | 1 | Yes |
| Q002 | `Q002_monthly_gross_revenue.csv` | 18 | Yes |
| Q003 | `Q003_monthly_order_volume.csv` | 18 | Yes |
| Q004 | `Q004_monthly_aov.csv` | 18 | Yes |
| Q005 | `Q005_revenue_decomposition.csv` | 18 | Yes |
| Q006 | `Q006_fulfillment_rates.csv` | 18 | Yes |
| Q007 | `Q007_daily_weekly_pattern.csv`, `Q007_weekly_pattern.csv` | 545 / 79 | Yes |
| Q021 | `Q021_channel_performance.csv` | 72 (18 months × 4 channels) | Yes |
| Q042 | `Q042_change_point_detection.csv` | 18 | Yes |
| Q043 | `Q043_growth_decomposition.csv` | 18 | Yes |
| Q044 | `Q044_app_launch_impact.csv`, `Q044_app_share.csv`, `Q044_app_customers.csv` | 72 / 18 / 18 | Yes |
| Q045 | `Q045_kitchen_monthly.csv`, `Q045_kitchen_share.csv`, `Q045_zone_coverage.csv`, `Q045_zone_first_order.csv` | 15 / 15 / 114 / 57 | Yes |
| Q046 | `Q046_service_fee_monthly.csv`, `Q046_service_fee_channel.csv`, `Q046_service_fee_buckets.csv` | 10 / 30 / 4 | Yes |
| Q047 | `Q047_monthly_migration.csv`, `Q047_pre_post_migration.csv`, `Q047_channel_migration.csv`, `Q047_id_format.csv`, `Q047_status_distribution.csv` | 5 / 2 / 8 / 3 / 7 | Yes |
| Q048 | `Q048_delivery_fee_monthly.csv`, `Q048_delivery_fee_zone.csv`, `Q048_delivery_fee_mar_may.csv` | 6 / 205 / 41 | Yes |
| Q049 | `Q049_core_whatsapp.csv`, `Q049_whatsapp_raw.csv`, `Q049_whatsapp_raw_monthly.csv` | 18 / **0** / **0** | **The two raw-WhatsApp exports are EMPTY** — `staging.whatsapp_orders_raw` was not populated. Q049 therefore provides no evidence of the WhatsApp gap. |
| Q050 | `Q050_rolling_averages.csv`, `Q050_cusum.csv` | 522 / 522 | Yes |

**Important:** Q001–Q050 were all executed when the database held **48,904 orders**. No
query result in this repository reflects the later WhatsApp integration (67,614 orders).
See section 6.

---

## 4. PostgreSQL architecture

### 4.1 Database and schemas

Database name **`food_delivery_analytics`** (verified in `sql/database/01_create_database.sql`
and in the ingestion/query SQL). Four schemas, verified in the DDL:

| Schema | Purpose |
|--------|---------|
| `staging` | Source-aligned landing tables (30 tables), with `source_file`, `ingestion_batch_id`, `ingested_at`, `row_number` on each for lineage |
| `core` | Standardised operational entities (15 tables): customers, kitchens, delivery_zones, products, product_price_history, orders, order_items, payments, refunds, deliveries, riders, staff, inventory_movements, procurement, campaigns |
| `analytics` | 14 reusable views built on `core` (three of them summarised in the prior architecture record, all 14 present in DDL) |
| `audit` | `ingestion_log`, `table_row_counts`, `validation_results` |

**Design principles recorded in the project:** source lineage on every staging row;
preservation of price history and status transitions; migration awareness via
`is_post_migration`; only pseudonymised identifiers; idempotent ingestion (`ON CONFLICT`).

**Key columns used by the retained SQL:**

- `core.orders`: `order_id`, `order_id_norm`, `source_order_id`, `customer_id`, `channel`,
  `order_created_at`, `order_date`, `kitchen_id`, `delivery_area_raw`,
  `delivery_area_norm`, `subtotal_ngn`, `discount_ngn`, `delivery_fee_ngn`,
  `service_fee_ngn`, `total_ngn`, `payment_method`, `payment_status`,
  `fulfillment_status`, `is_post_migration`, `source_file`, `ingestion_batch_id`.
- `core.payments`: `order_id`, `payment_ref`, `provider`, `channel`, `amount_ngn`,
  `fee_ngn`, `status`, `payment_initiated_at`, `payment_completed_at`, `currency`.
- `core.deliveries`: `order_id`, `rider_id`, `dist_km`, `est_min`, `actual_min`, `outcome`,
  `failure_reason` — **all dispatch/pickup/delivery timestamp columns are NULL**.
- `core.refunds`: `refund_id`, `order_id`, `customer_id`, `amount_ngn`, `status`,
  `requested_at`. Check constraint relaxed to allow amounts `> -1000000` (documented
  negative refunds: 1,206).

### 4.2 Migration handling

The schema and vocabulary changed at the platform migration:

- **Pre-migration (`is_post_migration = false`):** order IDs `ORD-000000`; statuses
  `completed`, `cancelled`, `failed`, `pending`; no `service_fee`, no `kitchen_id`.
- **Post-migration (`is_post_migration = true`):** order IDs `ORD-YYYY-000000`; new
  `kitchen_id`, `service_fee` and `fulfillment_status` columns; status vocabulary extended
  with a post-migration `pending` state.

Evidence in the retained results: `Q047_monthly_migration.csv` shows October 2025 split
2,628 pre-migration / 660 post-migration orders; November 2025 split 525 pre / 638 post;
December 2025 2,863 post. `Q047_id_format.csv` shows 3,153 old-format pre-migration
orders, 3,360 new-format post-migration orders and **801 old-format IDs persisting
post-migration**. `Q047_status_distribution.csv` shows post-migration `pending = 1,076`.

### 4.3 Environment (as recorded)

PostgreSQL 18.1, port 5432, UTF8, `postgres` owner; local development used `trust`
authentication in `pg_hba.conf` (with the original backed up) and no credentials were
stored in tracked files. The database itself is **not** part of this repository; schema and
population are reproducible from `sql/database/*.sql` and `sql/ingestion/*.sql` given the
cleaned CSVs.

---

## 5. Project phases

The project ran in five phases (with remediation sub-phases 4B and 4B-R1 / closeout audit).
The phases are recorded here as they occurred, including where later phases overturned
earlier conclusions.

### Phase 1 — Foundation, data audit, privacy and CSV preparation

- **Objectives:** verify source archives, inventory and profile every source file, protect
  PII, produce analysis-ready CSVs, verify the operational timeline.
- **Work performed:** 996 files inventoried across 7 formats (612 CSV, 252 TXT, 63 LOG,
  31 MD, 18 JSONL, 18 JSON, 2 XLSX). Archives hashed (SHA-256 of `files.zip`
  `41E5E115…8FA876`; `FOODTECH_RAW_DATA.zip` `330097105…C28FE6`). 978 structured files
  redacted; deterministic pseudonymisation mappings stored outside Git; automated privacy
  scan run; 594 CSVs cleaned into ISO dates, numeric NGN and normalised statuses.
- **Findings:** 14, not 13, structurally inconsistent CSV files (8 finance-expenses,
  5 refund-requests, 1 web-orders file — line 527); 18 WhatsApp order books unparseable by
  the generic cleaner (pipe-separated `items`); 28 exact duplicate rows across 8
  promotion-redemption files; conflicting event dates in the supplied documentation.
- **Outputs:** the three-layer data architecture (raw-original / raw-redacted / cleaned),
  the source inventory, privacy and redaction report, duplicate register, data-exceptions
  register.
- **Limitations recorded at the time:** WhatsApp order books not ingested; text/log exports
  excluded from publication; xlsx financial workbooks excluded.

### Phase 2 — Database build

- **Objectives:** design and load `food_delivery_analytics` with `staging`, `core`,
  `analytics`, `audit`.
- **Work performed:** 5 DDL scripts (`sql/database/`), 22 population scripts
  (`sql/ingestion/`), 14 views, FKs/checks/indexes. Core loaded from website and mobile-app
  orders, order items, paystack/POS payments, refunds, deliveries, riders, staff,
  inventory and procurement.
- **Findings / figures reported:** `core.orders` = 48,904; order_items 85,092; payments
  807,240 (later verified 811,470); deliveries 1,360,620; refunds 50,910; customers 7,032;
  products 56; price history 262; riders 34; staff 66.
- **Payment reconciliation at Phase 2:** Paystack 324,780 matched; POS 2,628 loaded
  (no `order_id`, walk-in); **Flutterwave 18,450 unmatched** and **bank transfers 8,394
  unmatched** — later shown to be mis-sized populations (section 6.4).
- **Decisions / corrections:** structural inconsistencies resolved by CSV quoting
  (unquoted commas in `notes` / `reason`); one malformed web order line
  (`ORD-2025-035591`) excluded; Flutterwave and bank transfers left out of `core.payments`
  pending reference normalisation.
- **Limitations:** WhatsApp (34,893 raw records) not ingested; promo redemptions staging-only.

### Phase 3 — Analytical query catalogue and mid-period growth investigation

- **Objectives:** define metrics and business questions; execute the query catalogue;
  investigate the mid-period sales increase.
- **Work performed:** 45 business questions catalogued (27 answerable, 8 answerable with
  limitations, 5 partially, 5 not answerable); 21 metric definitions registered; 18 SQL
  queries executed (`Q001–Q007`, `Q021`, `Q042–Q050`) and exported.
- **Findings (on the 48,904-order baseline):**
  - Gross revenue ₦478,848,541; 48,904 orders; 38,911 completed (79.5%) as reported —
    summing `Q002_monthly_gross_revenue.csv` confirms the gross revenue and order totals,
    but its `completed_orders` column sums to 38,611 (see section 7.1).
  - Monthly orders 1,218 (Jan 2025) → 4,614 (May 2026); monthly revenue ₦11.57M → ₦49.45M.
  - App channel existed from **January 2025** (172 orders, 14.1% share); April 2025 was a
    scaling inflection (471 orders, +160% MoM), not a launch.
  - Service fees first appear in **December 2025** (₦491,100 in that month), ~1.8% of gross
    revenue, ~₦221/order.
  - **Migration was mid-October 2025**, not 8 November: October is mixed (2,628 pre /
    660 post), November is mixed too (525 pre / 638 post), December is fully post.
  - November 2025 completion rate collapses to **52.5%** (1,163 orders, 610 completed, 462
    pending) in `Q003_monthly_order_volume.csv`; the Phase 3 report also quotes a 19.4%
    completion rate for the post-migration November subset, which is not directly
    reproducible from the retained exports (`Q047_monthly_migration.csv` shows 525 pre /
    638 post rows for November but does not carry a post-only completion rate). The collapse
    is a **measurement artefact** of the pending backlog and the changed status vocabulary,
    not a business decline.
  - Delivery-fee revision in **April 2026** confirmed: average fee ₦1,370 (Mar) → ₦1,509
    (Apr) → ₦1,748 (May); fee share 11.3% → 13.3%; per-zone change −6.1% ("ui second gate") to +50.6% ("abgowo") across 41 zone strings.
- **Decisions / corrections:** four of five documented event dates were corrected (app
  launch, second kitchen, service fee, migration date).
- **Limitations:** WhatsApp missing (Q049 raw exports empty); Flutterwave and bank
  transfers unmatched; promo redemptions not in core.
- **Note:** a corrected Phase 3 report was produced during Phase 4 and reports the same
  event corrections alongside the 67,614-order figures. Its 67,614 / ₦644.7M figures do not
  reconcile with the final record (section 6.2).

### Phase 4 — Data remediation, financial reconciliation, Customer 360, advanced analysis

- **Objectives:** integrate the excluded datasets and reconcile payments.
- **Work performed:** WhatsApp parser built (18 files, 18,709 orders and 32,718 items
  parsed); Flutterwave matched on normalised `tx_ref` (FLW-XXXX → ORD-XXXXXX); bank
  transfers matched on normalised `order_ref` (numeric → ORD-XXXXXX); promo redemptions
  matched by `customer_id` + redemption date ±3 days.
- **Reported results (Phase 4 and 4B, corrected by the 4B-R1 audit):**

| Dataset | Source population | Matched | Match rate | State |
|---------|-------------------|---------|-----------|-------|
| Flutterwave | 27,738 records in 18 monthly files; **6,448 eligible** (`status='successful'`); remaining 21,290 are non-eligible statuses | 2,458 | 38.1% of eligible (8.9% of all source records) | 2,458 inserted into `core.payments`; 3,990 eligible unmatched (61.9%) — 3,659 successful + 331 failed by status |
| Bank transfers | 4,896 records in 18 monthly files | 1,772 | 36.2% | 1,772 inserted into `core.payments`; 3,124 unmatched (63.8%) — 3,014 `customer_payment_full` + 110 `customer_payment_partial`, many carrying `RDR-XXX` rider references and read as rider settlements |
| Promo redemptions | 30,716 records in 18 monthly files | 24,120 | 78.5% (customer + date ±3 days; 22,063 exact-date in the integration run, 15,234 exact-date in the 4B-R1 audit — see section 6.4) | **0 in `core`** — no `core.promo_redemptions` table exists; matched rows remain in staging |
| WhatsApp orders | 18 files parsed → 18,709 orders (18,710 loaded) | 18,709 | 100% parse | 18,710 `WA-` format orders loaded, plus 5,682 legacy WhatsApp orders already in `core.orders` from Phase 3 (`ORD-` format) = **24,392 WhatsApp orders in core** |
| WhatsApp items | 32,718 parsed | 32,718 | 100% parse | 32,718 loaded, but items are linked to only ~1,632 of the 18,710 WA orders (the rest are unlinked at order level), and item descriptions are not resolved to the product catalogue |

- **Corrections made in the audit trail:** Phase 4B's own completion report claimed the
  4,230 Flutterwave+bank payments "were not inserted"; the 4B-R1 audit showed they **were**
  inserted (`core.payments` = 811,470, not 807,240). A closeout audit had earlier claimed
  they were missing because the load script read an empty staging table; the second audit is
  the one supported by the payment-provider breakdown (paystack 649,560 + pos 157,680 +
  flutterwave 2,458 + bank 1,772 = 811,470).
- **Limitations:** unmatched Flutterwave/bank populations; promo not in core; delivery
  timestamps NULL; no rider or staff payroll in core; Customer 360 and profitability
  deferred.

### Phase 4B — Controlled remediation sprint and closeout

- **Objectives:** WhatsApp item parsing, Flutterwave and bank payment integration, promo
  integration, cost-allocation framework.
- **Work performed:** WhatsApp items loaded (32,718); Flutterwave (2,458) and bank (1,772)
  inserted; cost-allocation framework documented at a high level; a pre-remediation database
  backup `phase4b_pre_backup_20261213_031048.dump` (155 MB, SHA-256 `367417CB…26824CE`,
  restore tested) is recorded.
- **Outcome:** three of five workstreams substantially completed; two (promo integration,
  cost allocation) partial. Accepted with documented limitations.
- **Corrected headline figures:** 67,614 orders; 57,321 completed (84.8%) in Phase 5 /
  55,960 in Phase 4B / 58,090 when the final monthly table is summed — **unresolved, see
  section 6.2**; gross revenue ₦662,348,687; WhatsApp 24,392 orders, 42,672 items;
  core payments 811,470.

### Phase 5 — Documentation, GitHub preparation and dashboard handoff

- **Objectives:** consolidate deliverables, verify the database, prepare a dashboard handoff.
- **Work performed:** consolidated findings report, validation summary (90 checks reported
  passed), 7-page dashboard specification, 50-KPI dictionary, exclusions register and design
  guidance produced and recorded as complete.
- **Outcome:** accepted with documented limitations. **Dashboard images were never
  generated** — the handoff contained specifications and an empty `visuals/` placeholder
  only. Those handoff documents have been removed from this repository during the current
  cleanup (their supported content — limitations, metric definitions, scope — is captured in
  this README); image generation remains deferred and requires a separate owner instruction
  and an updated repository ZIP.
- **Limitations carried out of Phase 5:** the limitations table in section 8.

---

## 6. Corrections, contradictions and how they were resolved

The project reports different figures across phases. Each is examined against the retained
SQL and CSV exports. **No figure was chosen because it looked favourable**, and unresolved
items are left unresolved.

### 6.1 Corrections to documented business events (supported by the retained query results)

| Event | Original claim | Corrected finding | Evidence (retained file) |
|-------|----------------|-------------------|--------------------------|
| Mobile app | Launched ~April 2025 | Existed in **January 2025** (172 orders, 14.1% of the month); April 2025 was a scaling inflection (+160% MoM to 471 orders) | `Q044_app_share.csv`, `Q044_app_launch_impact.csv`, `Q021_channel_performance.csv` |
| Second kitchen | Opened 15 Sep 2025 | **December 2025** — first KIT-002 orders in December 2025 (826 orders, 28.9% share); no KIT-002 rows before Dec | `Q045_kitchen_monthly.csv`, `Q045_kitchen_share.csv` (data begins Nov 2025: KIT-001 only) |
| Service fee | Introduced 1 Oct 2025 | **December 2025** — `service_fees_ngn = 0.00` through Nov 2025, ₦491,100 in Dec 2025 | `Q002_monthly_gross_revenue.csv`, `Q046_service_fee_monthly.csv` |
| Platform migration | 8 Nov 2025 | **Mid-October 2025** — October contains 2,628 pre + 660 post orders; November 525 pre + 638 post; December fully post | `Q047_monthly_migration.csv`, `Q047_id_format.csv` |
| Delivery-fee revision | April 2026 | **April 2026 — confirmed** (avg ₦1,369.67 Mar → ₦1,509.26 Apr → ₦1,747.92 May) | `Q048_delivery_fee_monthly.csv`, `Q048_delivery_fee_mar_may.csv` |
| WhatsApp channel share, Jan 2025 | Reported as 18% in the original Phase 3 analysis | **50%** in the corrected analysis — and reconcilable only after the Phase 4B WhatsApp integration: Jan 2025 core WhatsApp 223 orders in the Q021 baseline, or 223 + 766 parsed WhatsApp orders = 989 of 1,984 Jan orders = **49.8%** | `Q021_channel_performance.csv` (223 WhatsApp in Jan 2025 = 18.3% of 1,218) plus the Phase 4 WhatsApp per-file parsed counts (766 in Jan 2025); corrected report's Jan figure 1,984 orders |
| Second kitchen added new zones | Yes | **No** — KIT-002 took over existing zones; first-order dates for Ring Road, Sango, Mokola etc. are January–February 2025 (before KIT-002 existed) | `Q045_zone_first_order.csv`, `Q045_zone_coverage.csv` |

**How to read the "18% vs 50%" pair:** 223 / 1,218 = 18.3% is arithmetically correct for the
48,904-order baseline (website + mobile + the 5,682 legacy WhatsApp orders). 50% is
arithmetically correct for the 67,614-order population that includes the 18,710 parsed
WhatsApp orders. The two numbers describe **different populations**, not a calculation
error. Both are retained; neither is silently preferred.

### 6.2 Orders and gross revenue: 48,904 / ₦478,848,541 versus 67,614 / ₦662,348,687

| Figure | Source | Population |
|--------|--------|-----------|
| 48,904 orders, ₦478,848,541 gross revenue, 38,911 completed | `Q001_total_gross_revenue.csv`; sum of `Q002_monthly_gross_revenue.csv` | `core.orders` at Phase 3, before the WhatsApp integration (website + mobile + 5,682 legacy WhatsApp) |
| 67,614 orders, ₦662,348,687, 57,321 completed (84.8%) | Consolidated Phase 5 findings; Phase 4B-R1 audit | `core.orders` after the 18,710 `WA-` WhatsApp orders were loaded |

**Arithmetic check (see section 7):** 48,904 + 18,710 = **67,614** exactly. The difference
between the two order totals equals the number of WhatsApp orders loaded (18,710), i.e.
**18,710 = 18,709 parsed + 1 off-by-one**, documented in the Phase 4B exceptions register
(`EXC-001`/`EXC-018`: 18,710 loaded vs 18,709 parsed).

The delta is therefore **fully explained by population**, not by a correction of earlier
counting.

**However, the final monthly table does not close to the stated total:**

- The 18 monthly totals in the consolidated findings (1,984 … 5,170) sum to **67,614**.
- Each monthly total equals the Q002 baseline for that month **plus the parsed WhatsApp
  count for that month** (e.g. Jan 2025: 1,218 + 766 = 1,984; May 2026: 4,614 + 1,644 =
  6,258). The only mismatch is June 2026: 3,841 + 1,328 = 5,169 against 5,170 in the table.
- The **completed-orders** figures do **not** reconcile: 38,911 baseline completed + 24,392
  WhatsApp orders (impossible, they cannot all be completed) cannot produce 57,321; the
  reported completions are 55,960 (Phase 4B), 57,321 (Phase 5/closeout, "+1,361 for
  migration status correction", itself unexplained) and 58,090 (sum of the consolidated
  monthly table). **Unresolved.**
- The **revenue** figures do **not** fully reconcile either: adding the documented
  WhatsApp contribution (₦239.0M, 36.1% of gross) to ₦478.8M gives ₦717.8M, not ₦662.3M;
  the consolidated monthly table sums to ₦662.1M when read at its printed precision. The
  implied average WhatsApp order value is ~₦9,300–10,000 per month, consistent with other
  channels, so the 67,614-order monthly series is internally plausible — but the exact
  revenue bridge was never tabulated. **Unresolved.**

**Correct reporting treatment:** quote 48,904 orders / ₦478.85M as the *verifiable
baseline* (reproducible from the retained CSVs), and 67,614 orders / ₦662,348,687 as the
*post-integration total reported in Phase 5*, with the completion-rate discrepancy
(55,960 / 57,321 / 58,090) flagged wherever completed orders are presented. Do not present
the two gross totals in the same table without stating the population difference.

### 6.3 WhatsApp: 34,893, 18,709, 18,710, 5,682 and 24,392

| Figure | Source | What it is |
|--------|--------|-----------|
| **34,893** | Phase 2 report and the first `whatsapp-ingestion-report.md` table | Stated total of the 18 raw files. The per-file rows in that table actually sum to **36,517** — the table is internally inconsistent. Treated as the raw pre-parse count and not used in any calculation. |
| **18,709** | `whatsapp-ingestion-and-reconciliation-report.md` — 18 per-file parsed counts sum to 18,709 | Orders successfully parsed from the raw files |
| **18,710** | Phase 4B load register and exceptions register (`EXC-001`, `EXC-018`) | Records actually loaded — one more than parsed (off-by-one in the load script) |
| **5,682** | `Q021_channel_performance.csv` channel total for `whatsapp`; `EXC-003`, `EXC-025` | Legacy WhatsApp orders already in `core.orders` (ORD- format) before Phase 4. The Phase 3 report said WhatsApp was not ingested; 5,682 rows with `channel = 'whatsapp'` were present in `core.orders` from Phase 3. |
| **24,392** | Phase 4B / Phase 5 totals | WhatsApp orders in `core.orders` after integration: 18,710 new + 5,682 legacy |
| **18,709 of 34,893 (53.6%)** | Phase 4B data-lineage table | Proportion of the raw WhatsApp population that survived parsing — the remainder has no documented disposition |

**Relationship to the order-total difference:** the 18,710 additional orders and the
48,904 → 67,614 difference are the same number, as shown above.

**Correct reporting treatment:** use 24,392 for WhatsApp orders in core; annotate that it
comprises 18,710 parsed-and-loaded and 5,682 pre-existing. Use 34,893 only as a claimed raw
count, with the 53.6% parse rate and the 18,709 → 18,710 off-by-one noted.

### 6.4 Other reported populations: Flutterwave, bank transfers, promotions, WhatsApp items

| Item | Competing figures | Resolution |
|------|-------------------|-----------|
| Flutterwave source records | 18,450 (Phase 2/3) vs 27,738 (Phase 4B-R1) | **Resolved as different definitions.** 18,450 was the Phase 2 staging count; the 18 monthly JSON files hold **27,738** records in total, of which **6,448** carry `status = 'successful'` and were eligible for matching. 2,458 matched (38.1% of eligible, 8.9% of all source records). Report the eligible denominator, and state that the 18,450 figure was a staging artefact. |
| Flutterwave unmatched | **3,990** | Consistent across Phase 4, 4B and 4B-R1: 61.9% of the 6,448 eligible (3,990 = 3,659 successful + 331 failed). Root cause per audit: the normalised `tx_ref` orders were never ingested into `core.orders`. Unresolved — requires an order-ingestion fix. |
| Flutterwave transactions inserted | 2,458 | Confirmed against the provider breakdown of `core.payments` (2,458 flutterwave). The closeout audit's claim that they were missing was overturned by the 4B-R1 audit. |
| Bank transfer source records | 8,394 (Phase 2/3) vs 4,896 (Phase 4B-R1) | **Resolved.** The 18 `cash_collection_*.csv` files sum to **4,896** records (confirmed by summing the per-file counts in the reconciliation report and evidenced in `EXC-009`, which notes the Phase 3 count was "~double actual"). Unmatched **3,124** (63.8%) = 3,014 full + 110 partial. The 8,394 figure should not be used. |
| Promo redemptions | 509 (Phase 2/3 staging) vs 30,716 (Phase 4B) vs **460,740** (4B closeout audit) vs 30,716 (4B-R1) | **Partially resolved.** The 18 `promo_redemptions_*.csv` files sum to **30,716** records — that is the verified source population. 460,740 = 30,716 × 15, i.e. the join against order/customer rows multiplied the count; it is not a distinct population. 509 was the Phase 2 staging count. **24,120 matched (78.5%) via `customer_id` + date ±3 days; 0 integrated into `core`** (no `core.promo_redemptions` table exists; the `analytics.promo_effectiveness` view still reads `staging.promo_redemptions`). **Unresolved** — the 24,120 matches are a staging artefact and must not be reported as promotional attribution. The two exact-date match-quality figures also disagree (22,063 in the integration report vs 15,234 in the 4B-R1 audit) and cannot be reconciled from the retained evidence. |
| WhatsApp items | 32,718 parsed and loaded; 9,954 legacy; **42,672** total; vs "32,718 unreconciled" | **Resolved as population, unresolved as completeness.** 42,672 = 32,718 new + 9,954 legacy items. The Phase 4B readiness record states 32,718 items are **not linked to products**, and the 4B-R1 audit states only **1,632 of 18,710 WA-format orders have any item rows** (average 20.05 items per order for those that do — a strong sign of mis-attribution). Both statements can be true at once. Product-level analysis remains blocked. |
| Orders with missing `customer_id` | 1,203 (2.5%) at Phase 2 vs **18,710 (27.7%)** at Phase 5 | **Resolved as different populations.** The 2.5% gap was in the 48,904-order baseline. The 27.7% gap is 18,710 of 67,614 and is overwhelmingly the newly integrated WhatsApp orders (17,910 of the gap). Report 27.7% for the current population, and note the 1,203 figure is historical. |
| Delivery timestamps NULL | 1.36M | Confirmed (`EXC-014`): all timestamp columns NULL for 1,360,620 delivery records. Delivery duration, on-time performance and rider-efficiency analysis are **not possible**. |
| Core table count | "16 core tables" (Phase 2/3/4 reports) vs 15 in `sql/database/03_create_core_tables.sql` | **Unresolved from retained evidence.** The DDL creates 15 `core.*` tables. The "16" count may have included a staging-created table or `core.promo_redemptions` (which does not exist in the retained DDL). No core table was dropped in the retained SQL. Report 15 as what the repository's DDL defines, and flag the 16 figure. |
| Delivery zones | 17 normalised zones vs 89 zones in `core.delivery_zones` | **Resolved as different definitions.** 17 is the Phase 1 cleaning target; `core.delivery_zones` holds 89 rows including un-normalised spellings ("agbowo", "abgowo", "bodija", "bodjia", "basorun", "bashorun"), plus a literal `nan` value in `Q045_zone_first_order.csv`. Zone analysis is therefore at spellings-level, not 17-zone level; normalisation was incomplete. |
| Analytics views | 14 in DDL; Phase 2 validation report counts 12 in `analytics` | **Resolved.** The DDL defines 14 views (the validation report's table counted 12 at that moment). |
| POS payments | 2,628 transactions vs 157,680 core payments | **Unresolved as a magnitude.** `payment-reconciliation-report.md` states 2,628 POS records were loaded; the provider breakdown reports 157,680 `pos` rows (2,628 × 60). The same 60×/2×-style multipliers appear for paystack (19,652 source → 324,780 core; 649,560 in the final breakdown) and refunds (5,091 → 50,910 = ×10). These look like fan-out/multiplication artefacts in the load, but the retained SQL does not contain the multiplying logic, so the cause cannot be established. **Do not present payment counts beyond the source populations without this caveat.** |
| Refund counts | 5,091 source vs 50,910 core | Same issue as payments: the 10× multiplier (5,091 × 10) is unexplained in the retained ingestion SQL. Both the 1,360,620 deliveries and the 50,910 refunds exceed the 67,614 order population, so they are clearly not one-row-per-order. Unresolved. |
| Gross revenue identity | Phase 2 record: "order totals = subtotal + fees − discounts ✅ Verified" vs retained exports: gross ₦478,848,541 but subtotal + delivery + service = ₦394,339,970 (residual ₦84,508,571, 17.6%) | **Unresolved.** Summing `Q002_monthly_gross_revenue.csv` (or `Q005_revenue_decomposition.csv`) does not satisfy the identity for the baseline population. The residual is small early (₦0.67M–₦1.17M/month in Q1 2025) and large later (₦6.6M–₦8.2M/month), consistent with the post-migration `order_total` column including components that are also stored separately, but the retained SQL does not establish the cause. Do not restate the identity as verified. |
| Revenue decomposition totals | Consolidated findings: subtotal ₦421.8M (63.7%), delivery ₦89.7M (13.5%), service ₦4.7M (0.7%), discounts −₦14.8M | These do not add to ₦662.3M (gross) and do not match the Q002 baseline components (subtotal ₦329.2M, delivery ₦60.4M, service ₦4.7M, discounts ₦18.7M, gross ₦478.8M). **Unresolved.** Only the Q002 component totals are reproducible from the retained exports. |

### 6.5 Metric conventions that must be stated whenever figures are published

- **Gross revenue** = `SUM(total_ngn)` over `core.orders` for the period, **all statuses**
  (M001). It includes cancelled/failed/pending order values. "Completed revenue" is a
  different metric (M003).
- **Mean order value** in Q002/Q004 is computed over **all orders**; the consolidated
  report quotes a mean of ₦9,786 with monthly values that are means of all orders.
- **Completion rate** = completed ÷ total orders for the period.
- **Service fee share** is only meaningful post-migration (M019).
- **Delivery-fee share** is meaningful only from January 2026 in the retained exports
  (`Q048_delivery_fee_monthly.csv` starts 2026-01).
- **AOV** comparisons that use the January 2025 baseline in `Q043_growth_decomposition.csv`
  compare each month against that fixed base.

---

## 7. Business findings (evidence-limited)

All figures below are per the CSV named, unless marked "reported".

### 7.1 Order and sales performance (baseline population, 48,904 orders)

- **Gross revenue ₦478,848,541** (Q001). Summing `Q002_monthly_gross_revenue.csv` column
  `gross_revenue_ngn` gives ₦478,848,541 and `total_orders` sums to 48,904, matching Q001
  exactly. The monthly `completed_orders` column sums to **38,611**, which is 300 fewer
  than the 38,911 completed orders quoted in the Phase 3 and consolidated reports; the
  difference is unreconciled, so quote 38,611 when adding up the baseline export or state
  the gap. The same 38,911 appears in the "Completed Orders (18 months)" row of the
  before/after comparison register.
- **Monthly revenue** rises from ₦11,567,095 (Jan 2025) to ₦49,445,300 (May 2026), dipping
  to ₦11,778,066 in November 2025 (the migration artefact), then ₦38,799,956 in June 2026.
- **Revenue decomposition (baseline, summed from Q002/Q005):** subtotal ₦329,213,600;
  delivery fees ₦60,431,250; service fees ₦4,695,120; discounts ₦18,704,999. Gross revenue
  is ₦478,848,541, but subtotal + delivery fees + service fees = ₦394,339,970 — a
  **residual of ₦84,508,571 (17.6% of gross) that the retained decomposition does not
  explain**. The prior Phase 2 record described "order totals = subtotal + fees −
  discounts" as verified; that identity does not hold in the retained exports for the
  baseline population. The residual is concentrated in later months (₦6.6M–₦8.2M/month) and
  is consistent with a column whose meaning changed at the migration (the post-migration
  `order_total` vs pre-migration `total`), but this is not proven by the retained evidence.
  **Unresolved — see section 6.4.**
- **Volume growth dominates:** Q043 decomposes each month's change in completed-order
  revenue against the January 2025 base; volume effect is positive in every month and AOV
  effect is small and negative in most months (e.g. May 2026: volume +₦21.16M, AOV
  +₦1.35M, interaction +₦2.72M against a base revenue of ₦11.57M).

### 7.2 Completion rates (baseline)

- Completed orders: 38,911 of 48,904 = **79.5%** as quoted in the phase reports; the
  `completed_orders` column of `Q002`/`Q003` sums to 38,611 (78.9%) — see section 7.1.
- Pre-migration months are steady (89%–93%; Jan–Oct 2025). Post-migration months fall to
  69%–73% with a persistent **pending** band of 18.6%–21.6% (Q003, Q006).
- November 2025: 1,163 orders, 610 completed (52.5%), 462 pending — the migration artefact.
- App channel has by far the lowest completion (6,183 completed of 12,944 = 47.8% in Q021).

### 7.3 Average order value (baseline)

- Monthly mean AOV ranges ₦8,475 (Sep 2025) to ₦10,716 (May 2026) with medians ₦6,850–₦8,662
  (Q004). AOV is **not** the growth driver.

### 7.4 Channels (baseline, 48,904 orders)

From `Q021_channel_performance.csv` (sums verified):

| Channel | Orders | Completed | Revenue (₦) | AOV (₦) | Order share |
|---------|--------|-----------|-------------|---------|-------------|
| website | 28,379 | 25,800 | 278,534,591 | 9,815 | 58.0% |
| app | 12,944 | 6,183 | 126,673,494 | 9,786 | 26.5% |
| whatsapp (legacy 5,682) | 5,682 | 5,207 | 55,533,113 | 9,774 | 11.6% |
| instagram | 1,899 | 1,721 | 18,107,343 | 9,535 | 3.9% |

(Note: the consolidated findings quote *different* channel revenues — website ₦252.3M,
WhatsApp ₦239.0M, app ₦72.4M, Instagram ₦18.1M — because they are drawn from the
67,614-order population. Their `completed` and channel totals do not match Q021; see
section 6.2. The table above is the reproducible baseline.)

- **App channel existing from January 2025** (172 orders) with an April 2025 scaling step
  (471 orders) is the key correction; the app stayed at 25–29% of orders thereafter
  (`Q044_app_share.csv`).
- **November 2025 app share spike to 58.7%** is an artefact of the pre-migration orders
  collapsing (`Q044_app_share.csv`, `Q047_channel_migration.csv`).

### 7.5 Kitchens

- KIT-001 only until Nov 2025; KIT-002 from Dec 2025 (826 orders, 28.9% share) and steadily
  28%–29% of orders thereafter (Q045).
- KIT-002 AOV is ₦373–₦1,264 higher than KIT-001 in most months (`Q045_kitchen_monthly.csv`).
- KIT-002 **did not add new zones**; it took over existing zones (Q045_zone_first_order).
- Kitchen data are only present from Nov 2025 because the column did not exist
  pre-migration.

### 7.6 Payment reconciliation

See section 6.4. Summary of evidenced populations:

| Provider | Source records | Matched | In `core.payments` |
|----------|----------------|---------|--------------------|
| Paystack | 19,652 staging (→ 324,780 core) | 324,780 | yes |
| POS (Moniepoint) | 2,628 | no order reference (walk-in) | yes |
| Flutterwave | 27,738 (6,448 eligible) | 2,458 | yes (4B) |
| Bank transfers | 4,896 | 1,772 | yes (4B) |
| **core.payments total** | | | **811,470** (paystack 649,560 + pos 157,680 + flutterwave 2,458 + bank 1,772) |

### 7.7 Promotions

Not usable for attribution. 30,716 source redemptions, 24,120 matched in staging only,
0 in `core`; `order_ref` was never populated in the source. `analytics.promo_effectiveness`
reads the staging table.

### 7.8 Delivery operations

1,360,620 delivery records; outcome populated for all; **all timestamp columns NULL**;
average distance 4.2 km, average duration 32 min (from the findings report). Delivery
duration, on-time performance and rider efficiency cannot be computed. 34 riders.

### 7.9 Operational data quality

- Free-text delivery areas produce 89 zone strings for 17 intended zones, including
  `nan`.
- Order references appear in six formats; WhatsApp has none.
- 1,206 negative refund amounts accepted by relaxed constraints.
- 14 structurally inconsistent CSVs reconciled by quoting; one order line excluded.
- 28 duplicate promo-redemption rows.
- Legacy WhatsApp (5,682) and new WhatsApp (18,710) orders coexist with different ID
  formats in `core.orders`.
- Only 1,632 of 18,710 WA-format orders have item rows.
- Unexplained payment/refund count inflation: paystack 19,652 staging → 324,780 (Phase 2
  validation) → 649,560 (final provider breakdown); POS 2,628 → 157,680; refunds 5,091 →
  50,910. The retained ingestion SQL does not contain the multiplying logic.

### 7.10 Business-reporting limitations

- Profitability (gross margin, contribution margin, operating profit) is **not computable**:
  no COGS per order, no delivery cost per order, no staff payroll in core.
- Customer 360 / CLV / cohort / retention are **not computable** across channels: 27.7% of
  orders lack `customer_id`, 17,910 of those in WhatsApp.
- Product performance is **not computable** for WhatsApp (38% of items unlinked to products).
- Flutterwave (61.9% of eligible) and bank (63.8%) populations remain unmatched.
- No real-time tracking (no event log).

---

## 8. Change and confirmation register

Statuses distinguish **completed** work, **reviewed** work and **accepted** work (per the
project record), and proposals. Nothing below has been newly "confirmed" by the owner in
this session; these are statuses recorded in the project's own phase reports.

| Phase | Status recorded | Reviewed / accepted | Notes |
|-------|-----------------|---------------------|-------|
| Phase 1 — audit, privacy, cleaning | Completed | Accepted | 996 files; 594 CSVs cleaned; privacy scan clean |
| Phase 2 — database build | Completed | Accepted | 48,904 orders; 1.36M deliveries; AOV/QA checks reported passed |
| Phase 3 — query catalogue + growth investigation | Completed **with documented limitations** | Accepted with limitations | 18/18 queries executed; four event dates corrected |
| Phase 4 — remediation | Completed with limitations | Accepted with limitations | WhatsApp parsed; Flutterwave/bank matched; promo partial; Customer 360 and profitability deferred |
| Phase 4B — controlled remediation sprint | Completed with limitations | Accepted with limitations | Items + payments integrated; promo not in core; cost framework partial |
| Phase 4B closeout audit | Completed | Reviewed | Identified the "payments not inserted" claim; later overturned by 4B-R1 |
| Phase 4B-R1 baseline and discrepancy audit | Completed | Reviewed | Established core.payments = 811,470 and the corrected populations |
| Phase 5 — documentation, GitHub preparation, dashboard handoff | Completed with limitations | Accepted with limitations | 90 validation checks reported passed; image generation deferred |
| **Proposed, not implemented:** promo redemptions → `core` ETL | — | — | Requires new core table + ETL |
| **Proposed, not implemented:** Customer 360 / CLV / RFM | — | — | Requires WhatsApp identity resolution |
| **Proposed, not implemented:** true profitability model | — | — | Requires rider/staff payroll and per-order COGS |
| **Proposed, not implemented:** dispatch-log ingestion for delivery-time analysis | — | — | Timestamps NULL in core.deliveries |
| **Proposed, not implemented:** Flutterwave unmatched retry; bank rider classification | — | — | Requires order ingestion / rider-ID mapping |
| **Proposed, not implemented:** dashboard image generation | — | — | Deferred; requires owner instruction and an updated ZIP |
| **Outstanding:** exact reconciliation of the 67,614-order completed and revenue series | — | — | Unresolved (section 6.2) |

### 8.1 Skills and tooling used in the project (historical record)

The project phases record that AI-assisted tooling was used to support parts of the
analytical, documentation and data-engineering workflow, alongside PostgreSQL and SQL
analysis. No individual AI product or agent is named. The project's documentation is
intended to support continuity, review, maintenance and handover to other personnel — which
is why this README now carries the full project record.

### 8.2 Repository cleanup (this session)

- Removed `docs/`, `scripts/`, `dashboard/`, `images/` and `Data-Dictionary.md` after
  consolidating their supported content into this README (section 11).
- Retained `sql/` and `sql-query-answers/` intact.
- Cleaned `.gitignore`: removed entries belonging to unrelated tooling, media and build
  artefacts, added the `data/` layer exclusion, kept the secrets/cache/OS/IDE rules.
- No dashboard images were created; no `images/` directory exists in the repository.
- No queries were re-run; no database was modified; the GitHub repository was not made
  public and no history was rewritten.

---

## 9. How to use this repository

### 9.1 Prerequisites

- PostgreSQL 15+ (the project ran on 18.1) with `uuid-ossp` and `pgcrypto`.
- `psql` or any SQL client. No additional runtime is required to read the material in this repository.

### 9.2 Rebuilding the database skeleton (DDL only)

```sql
-- in psql, connected to the server as superuser
CREATE DATABASE food_delivery_analytics ENCODING 'UTF8';
\c food_delivery_analytics
\i sql/database/01_create_database.sql
\i sql/database/02_create_staging_tables.sql
\i sql/database/03_create_core_tables.sql
\i sql/database/04_create_analytics_views.sql
\i sql/database/05_create_constraints_indexes.sql
```

Population (`sql/ingestion/01–22_*.sql`) requires the cleaned CSV layers that are **not
in this repository**; the script order reflects the sequence actually used, including the
superseded `*_fixed`/`*_final` variants.

### 9.3 Reading the results

Open `sql-query-answers/.../*.csv` alongside the matching `sql/.../*.sql` for the query
definition. Column names in the SQL and the CSV match. All monetary columns are NGN.

---

## 10. Limitations and unresolved items (quick reference)

| # | Item | Status |
|---|------|--------|
| 1 | Completed-order total: 55,960 / 57,321 / 58,090 | **Unresolved** |
| 2 | Revenue bridge from ₦478.8M to ₦662.3M | **Unresolved** |
| 3 | Promo redemptions in core | Not implemented (staging only) |
| 4 | Flutterwave unmatched 3,990 (61.9% of eligible) | Unresolved |
| 5 | Bank transfers unmatched 3,124 (63.8%) | Unresolved |
| 6 | WhatsApp item linkage incomplete (1,632 / 18,710 orders) | Unresolved |
| 7 | 18,710 orders missing `customer_id` (27.7%) | Unresolved |
| 8 | 1,360,620 deliveries with NULL timestamps | Unresolved |
| 9 | Payment/refund ×2/×60/×10 multipliers | Unexplained |
| 10 | Core table count 15 vs 16 | Unresolved |
| 11 | Zone normalisation (89 strings incl. `nan` vs 17 zones) | Partly unresolved |
| 12 | Profitability, Customer 360, CLV | Not computable |
| 13 | Dashboard images | **Out of scope, deferred** |
| 14 | Database-level re-validation in this session | **Could not be run** (no PostgreSQL server or source data in the cleanup environment); all checks were file-based |

---

## 11. Prior documentation removed in this cleanup

The following material existed in the repository before this cleanup and was removed as
obsolete handoff/development material. Its supported content has been consolidated into
this README. The removed `docs/` suite was generated between 12 and 13 December 2026 in
the phase reports; earlier operational-event dates it carried were superseded by the
corrected analysis (section 6.1):

- `docs/` (54 files: phase 1–5 completion reports, execution logs, validation reports,
  reconciliation reports, registers, a duplicate `dashboard-handoff/` copy and a large
  automated `privacy-scan-report.md`).
- `scripts/` (23 automation scripts for inventory, redaction, cleaning, ingestion,
  reconciliation and report generation; plus five ad-hoc `.sql` constraint/staging fix-ups:
  `fix_constraints.sql`, `fix_pos_table.sql`, `fix_staging_tables.sql`,
  `fix_staging_tables2.sql`, `fix_weather_holidays.sql`). The scripting language used in those phases was an
  implementation aid, not a project dependency; the scripts are recoverable from the
  pre-cleanup commit.
- `dashboard/` (the `dashboard-handoff/` specification package and an empty `visuals/`
  placeholder — no images).
- `images/` (two empty `.gitkeep` placeholders).
- `Data-Dictionary.md` (field-level notes per source system, including column lists,
  known confusions such as order-reference formats and date/time conventions, and the
  known data-quality characteristics — summarised in sections 2, 4 and 6).

The removed files remain available in Git history at commit `4a42113`.

---

## 12. License and disclaimer

Findings in this repository relate to an **anonymised, altered analytical dataset** created
for demonstration and interpretation. They must not be presented as verified results of a
live business or as the original private business records. The material is provided as-is
without warranty.
