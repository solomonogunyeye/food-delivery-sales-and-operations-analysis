# Database Architecture

**Generated**: 2026-12-12  
**Project**: food-delivery-sales-and-operations-analysis  
**Database**: food_delivery_analytics

## Schema Overview

```
food_delivery_analytics
├── staging/          -- Raw ingestion layer (source-aligned tables)
├── core/             -- Standardised operational entities
├── analytics/        -- Analytical views and derived datasets
└── audit/            -- Ingestion tracking and data quality
```

## Design Principles

1. **Source Lineage**: Every record traces back to its source file via `source_file` and `ingestion_batch_id`
2. **Historical Preservation**: Price history, status transitions, schema changes preserved
3. **Migration Awareness**: Pre/post Nov 2025 platform migration handled explicitly
4. **Privacy**: Only pseudonymised identifiers stored (CUSTOMER_XXXXX, RIDER_XXXXX, etc.)
5. **Reproducibility**: Ingestion scripts are idempotent where practical

## Entity Relationship Diagram (Core Schema)

```
┌─────────────┐       ┌──────────────┐       ┌────────────────┐
│   customers │       │    orders    │       │  order_items   │
├─────────────┤       ├──────────────┤       ├────────────────┤
│ customer_id │◄──────│ customer_id  │       │ order_id       │
│ pseudonym   │       │ order_id     │──────►│ line_no        │
│ ...         │       │ ...          │       │ menu_id        │
└─────────────┘       └──────┬───────┘       │ qty, prices    │
                             │               └───────┬────────┘
              ┌──────────────┼──────────────┐       │
              ▼              ▼              ▼       ▼
       ┌───────────┐  ┌────────────┐  ┌──────────┐ ┌─────────┐
       │ payments  │  │  refunds   │  │deliveries│ │kitchens │
       ├───────────┤  ├────────────┤  ├──────────┤ ├─────────┤
       │ order_id  │  │ order_id   │  │ order_id │ │kitchen_ │
       │ payment_  │  │ refund_id  │  │ rider_id │ │  id     │
       │   id      │  │ ...        │  │ ...      │ │ ...     │
       └───────────┘  └────────────┘  └──────────┘ └─────────┘
              │
              ▼
       ┌───────────┐       ┌─────────────┐
       │  riders   │       │  products   │
       ├───────────┤       ├─────────────┤
       │ rider_id  │       │ menu_id     │
       │ pseudonym │       │ ...         │
       └───────────┘       └──────┬──────┘
                                  │
                    ┌─────────────┴─────────────┐
                    ▼                           ▼
             ┌─────────────┐             ┌─────────────┐
             │  categories │             │price_history│
             └─────────────┘             └─────────────┘
```

## Schema: staging

### Purpose
Initial landing zone for all source files. Tables mirror source CSV structure with minimal transformation.

### Tables

| Table | Source | Description |
|-------|--------|-------------|
| staging.website_orders | web_orders_*.csv | Website orders (pre & post migration) |
| staging.mobile_orders | app_orders_*.jsonl | Mobile app orders |
| staging.whatsapp_orders | whatsapp_order_book_*.csv | WhatsApp orders (parsed) |
| staging.order_items | order_items_*.csv | Order line items |
| staging.paystack_payments | paystack_transactions_*.csv | Paystack payments |
| staging.flutterwave_payments | flw_transactions_*.json | Flutterwave payments |
| staging.pos_payments | moniepoint_pos_*.csv | POS payments |
| staging.bank_transfers | cash_collection_*.csv | Cash collections |
| staging.refunds | refund_ledger_*.csv | Refund records |
| staging.refund_requests | refund_requests_*.csv | Refund requests |
| staging.dispatch_logs | dispatch_*.csv | Dispatch assignments |
| staging.delivery_records | delivery_records_*.csv | Delivery completions |
| staging.rider_profiles | rider_profiles.csv | Rider master data |
| staging.rider_payments | rider_payout_*.csv | Rider payments |
| staging.rider_attendance | attendance_*.csv | Rider attendance |
| staging.staff_records | employee_master.csv | Employee master data |
| staging.staff_attendance | attendance_*.csv | Staff attendance |
| staging.staff_payroll | payroll_*.csv | Payroll records |
| staging.menu_prices | menu_price_history.csv | Historical menu prices |
| staging.recipes | recipe_sheet_kitchen_copy.csv | Recipe ingredients |
| staging.inventory_movements | stock_movements_*.csv | Stock movements |
| staging.waste_records | waste_*.csv | Waste records |
| staging.stock_counts | stock_count_*.csv | Stock counts |
| staging.procurement | purchase_orders_*.csv | Purchase orders |
| staging.suppliers | supplier_directory.csv | Supplier master |
| staging.campaigns | campaign_master.csv | Marketing campaigns |
| staging.promo_redemptions | promo_redemptions_*.csv | Promo code redemptions |
| staging.weather | ibadan_daily_weather.csv | Daily weather |
| staging.holidays | nigeria_public_holidays.csv | Public holidays |
| staging.fuel_prices | pms_price_oyo.csv | Fuel prices |

### Common Staging Columns
```sql
source_file        TEXT        -- Original file path
ingestion_batch_id UUID        -- Batch identifier for this ingestion run
ingested_at        TIMESTAMPTZ -- When this record was loaded
row_number         INTEGER     -- Row number in source file
```

## Schema: core

### Purpose
Cleaned, standardised, and linked operational entities ready for analysis.

### Tables

#### core.customers
```sql
customer_id       TEXT PRIMARY KEY,      -- Pseudonymised (CUSTOMER_XXXXX)
source_customer_id TEXT,                 -- Original ID from source (CUS-XXXXXX)
registration_date DATE,
source_channel    TEXT,                  -- website, whatsapp, instagram, app
primary_area      TEXT,                  -- Normalised delivery zone
is_active         BOOLEAN,
created_at        TIMESTAMPTZ,
updated_at        TIMESTAMPTZ
```

#### core.orders
```sql
order_id              TEXT PRIMARY KEY,      -- Original order_id (ORD-XXXXXX or ORD-YYYY-XXXXXX)
order_id_norm         TEXT,                  -- Normalised for cross-period comparison
source_order_id       TEXT,                  -- Original source reference
customer_id           TEXT REFERENCES core.customers(customer_id),
channel               TEXT,                  -- website, app, whatsapp, instagram, facebook
order_created_at      TIMESTAMPTZ,
order_date            DATE,
kitchen_id            TEXT,                  -- KIT-001, KIT-002 (post-migration)
delivery_area_raw     TEXT,
delivery_area_norm    TEXT,                  -- Normalised to 17 standard zones
subtotal_ngn          NUMERIC(12,2),
discount_ngn          NUMERIC(12,2),
delivery_fee_ngn      NUMERIC(12,2),
service_fee_ngn       NUMERIC(12,2),         -- 0 for pre-migration
total_ngn             NUMERIC(12,2),
payment_method        TEXT,
payment_status        TEXT,                  -- completed, pending, failed, refunded
fulfillment_status    TEXT,                  -- completed, cancelled, pending
is_post_migration     BOOLEAN,               -- True for orders on/after 2025-11-08
source_file           TEXT,
ingestion_batch_id    UUID
```

#### core.order_items
```sql
order_item_id       BIGSERIAL PRIMARY KEY,
order_id            TEXT REFERENCES core.orders(order_id),
line_no             INTEGER,
menu_id             TEXT,
item_name           TEXT,
category            TEXT,
qty                 INTEGER,
unit_price_ngn      NUMERIC(10,2),
line_discount_ngn   NUMERIC(10,2),
line_total_ngn      NUMERIC(12,2),
source_file         TEXT,
ingestion_batch_id  UUID,
UNIQUE (order_id, line_no)
```

#### core.products
```sql
menu_id          TEXT PRIMARY KEY,
item_name        TEXT,
category         TEXT,
current_price_ngn NUMERIC(10,2),
is_active        BOOLEAN,
created_at       TIMESTAMPTZ,
discontinued_at  TIMESTAMPTZ
```

#### core.product_price_history
```sql
price_id      BIGSERIAL PRIMARY KEY,
menu_id       TEXT REFERENCES core.products(menu_id),
effective_from DATE,
price_ngn     NUMERIC(10,2),
source_file   TEXT
```

#### core.kitchens
```sql
kitchen_id    TEXT PRIMARY KEY,   -- KIT-001, KIT-002
location      TEXT,
opened_date   DATE,
closed_date   DATE,
is_active     BOOLEAN,
latitude      NUMERIC(10,6),      -- Generalised coordinates
longitude     NUMERIC(10,6)
```

#### core.delivery_zones
```sql
zone_code       TEXT PRIMARY KEY,  -- Normalised zone identifier
zone_name       TEXT,              -- Display name
kitchen_id      TEXT REFERENCES core.kitchens(kitchen_id),
base_fee_ngn    NUMERIC(8,2),
per_km_fee_ngn  NUMERIC(8,2),
effective_from  DATE,
effective_to    DATE
```

#### core.payments
```sql
payment_id         BIGSERIAL PRIMARY KEY,
order_id           TEXT REFERENCES core.orders(order_id),
payment_ref        TEXT,                 -- Provider reference
provider           TEXT,                 -- paystack, flutterwave, pos, bank, cash
channel            TEXT,                 -- card, transfer, ussd, pos
amount_ngn         NUMERIC(12,2),
fee_ngn            NUMERIC(10,2),
status             TEXT,                 -- completed, failed, pending, refunded
payment_initiated_at TIMESTAMPTZ,
payment_completed_at TIMESTAMPTZ,
currency           TEXT DEFAULT 'NGN',
source_file        TEXT,
ingestion_batch_id UUID
```

#### core.refunds
```sql
refund_id          BIGSERIAL PRIMARY KEY,
order_id           TEXT REFERENCES core.orders(order_id),
payment_id         BIGINT REFERENCES core.payments(payment_id),
customer_id        TEXT REFERENCES core.customers(customer_id),
amount_ngn         NUMERIC(12,2),
reason             TEXT,
status             TEXT,                 -- processed, pending, failed, duplicate
requested_at       TIMESTAMPTZ,
processed_at       TIMESTAMPTZ,
method             TEXT,
approved_by        TEXT,
source_file        TEXT,
ingestion_batch_id UUID
```

#### core.deliveries
```sql
delivery_id        BIGSERIAL PRIMARY KEY,
order_id           TEXT REFERENCES core.orders(order_id),
rider_id           TEXT,                 -- Pseudonymised (RIDER_XXXXX)
kitchen_id         TEXT,
dispatch_assigned_at TIMESTAMPTZ,
picked_at          TIMESTAMPTZ,
delivered_at       TIMESTAMPTZ,
distance_km        NUMERIC(6,2),
estimated_min      INTEGER,
actual_min         INTEGER,
traffic_level      TEXT,
outcome            TEXT,                 -- completed, failed, returned
failure_reason     TEXT,
source_file        TEXT,
ingestion_batch_id UUID
```

#### core.riders
```sql
rider_id       TEXT PRIMARY KEY,   -- Pseudonymised (RIDER_XXXXX)
source_rider_id TEXT,              -- Original (RDR-XXX)
vehicle_type   TEXT,
shift_type     TEXT,
joined_date    DATE,
left_date      DATE,
status         TEXT,
base_kitchen   TEXT REFERENCES core.kitchens(kitchen_id)
```

#### core.staff
```sql
staff_id        TEXT PRIMARY KEY,   -- Pseudonymised (EMPLOYEE_XXXXX)
source_staff_id TEXT,              -- Original (EMP-XXX)
role            TEXT,
department      TEXT,
monthly_salary_ngn NUMERIC(12,2),
hired_date      DATE,
exited_date     DATE,
shift_type      TEXT,
location        TEXT
```

#### core.inventory_movements
```sql
movement_id      BIGSERIAL PRIMARY KEY,
kitchen_id       TEXT REFERENCES core.kitchens(kitchen_id),
ingredient_id    TEXT,
ingredient_name  TEXT,
movement_type    TEXT,              -- receipt, consumption, adjustment, waste
qty              NUMERIC(10,3),
unit             TEXT,
unit_cost_ngn    NUMERIC(10,2),
total_cost_ngn   NUMERIC(12,2),
movement_date    DATE,
reference        TEXT,
source_file      TEXT,
ingestion_batch_id UUID
```

#### core.procurement
```sql
po_id            BIGSERIAL PRIMARY KEY,
po_no            TEXT,
po_date          DATE,
supplier_id      TEXT,              -- Pseudonymised (SUPPLIER_XXXXX)
ingredient_id    TEXT,
ingredient_name  TEXT,
qty_ordered      NUMERIC(10,3),
unit             TEXT,
unit_price_ngn   NUMERIC(10,2),
total_ngn        NUMERIC(12,2),
expected_date    DATE,
received_date    DATE,
qty_received     NUMERIC(10,3),
status           TEXT,
source_file      TEXT,
ingestion_batch_id UUID
```

#### core.campaigns
```sql
campaign_id      TEXT PRIMARY KEY,
campaign_name    TEXT,
channel          TEXT,
start_date       DATE,
end_date         DATE,
budget_ngn       NUMERIC(12,2),
spend_ngn        NUMERIC(12,2),
promo_code       TEXT,
discount_pct     NUMERIC(5,2),
free_delivery    BOOLEAN
```

## Schema: analytics

### Purpose
Pre-computed views and materialised tables for common analytical queries.

### Views (Examples)

#### analytics.daily_sales
```sql
SELECT
    order_date,
    COUNT(DISTINCT order_id) AS order_count,
    SUM(total_ngn) AS gross_revenue_ngn,
    SUM(subtotal_ngn) AS subtotal_ngn,
    SUM(delivery_fee_ngn) AS delivery_fees_ngn,
    SUM(service_fee_ngn) AS service_fees_ngn,
    SUM(discount_ngn) AS discounts_ngn,
    AVG(total_ngn) AS avg_order_value_ngn,
    COUNT(DISTINCT customer_id) AS unique_customers,
    COUNT(DISTINCT CASE WHEN fulfillment_status = 'completed' THEN order_id END) AS completed_orders
FROM core.orders
GROUP BY order_date
```

#### analytics.monthly_sales
```sql
SELECT
    DATE_TRUNC('month', order_date)::DATE AS month_start,
    COUNT(DISTINCT order_id) AS order_count,
    SUM(total_ngn) AS gross_revenue_ngn,
    SUM(subtotal_ngn) AS subtotal_ngn,
    SUM(service_fee_ngn) AS service_fees_ngn,
    AVG(total_ngn) AS avg_order_value_ngn
FROM core.orders
GROUP BY DATE_TRUNC('month', order_date)
```

#### analytics.channel_performance
```sql
SELECT
    channel,
    DATE_TRUNC('month', order_date)::DATE AS month_start,
    COUNT(DISTINCT order_id) AS order_count,
    SUM(total_ngn) AS revenue_ngn,
    AVG(total_ngn) AS avg_order_value_ngn
FROM core.orders
GROUP BY channel, DATE_TRUNC('month', order_date)
```

## Schema: audit

### Tables

#### audit.ingestion_log
```sql
ingestion_batch_id  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
started_at          TIMESTAMPTZ DEFAULT now(),
completed_at        TIMESTAMPTZ,
source_schema       TEXT,
source_table        TEXT,
source_file_pattern TEXT,
records_read        BIGINT,
records_loaded      BIGINT,
records_rejected    BIGINT,
records_duplicates  BIGINT,
status              TEXT,           -- running, completed, failed
error_message       TEXT
```

#### audit.table_row_counts
```sql
check_id        BIGSERIAL PRIMARY KEY,
checked_at      TIMESTAMPTZ DEFAULT now(),
schema_name     TEXT,
table_name      TEXT,
staging_count   BIGINT,
core_count      BIGINT,
difference      BIGINT,
notes           TEXT
```

#### audit.validation_results
```sql
validation_id     BIGSERIAL PRIMARY KEY,
checked_at        TIMESTAMPTZ DEFAULT now(),
validation_type   TEXT,           -- pk, fk, duplicate, financial, temporal
table_name        TEXT,
check_description TEXT,
expected_count    BIGINT,
actual_count      BIGINT,
passed            BOOLEAN,
details           JSONB
```

## Migration Handling Strategy

### Pre-Migration (Before 2025-11-08)
- `customer_id` column used
- `delivery_status` column used
- No `service_fee` column (implied 0)
- No `kitchen_id` column (single kitchen KIT-001)
- Order ID format: `ORD-XXXXXX`

### Post-Migration (2025-11-08 onwards)
- `customer_ref` → mapped to `customer_id`
- `fulfillment_status` → mapped to `delivery_status`
- `service_fee` column present
- `kitchen_id` column present (KIT-001 or KIT-002)
- Order ID format: `ORD-YYYY-XXXXXX`

### Implementation
- Staging tables preserve original column names
- Core tables use unified column names
- `is_post_migration` flag on every order
- `service_fee_ngn = 0` for pre-migration orders
- `kitchen_id = 'KIT-001'` for pre-migration orders

## Data Quality Flags

Each core table includes:
```sql
data_quality_flags  JSONB DEFAULT '{}'::jsonb
```
Examples:
- `{"unmatched_customer": true}`
- `{"ambiguous_delivery_area": true}`
- `{"payment_amount_mismatch": true}`
- `{"whatsapp_parsed": true}`

## Indexing Strategy

### Primary Keys
All core tables have explicit PRIMARY KEY constraints.

### Foreign Keys
Declared where relationship is verified. Not declared for ambiguous relationships (documented in validation reports).

### Analytical Indexes
```sql
-- Core orders
CREATE INDEX idx_orders_customer_date ON core.orders (customer_id, order_date);
CREATE INDEX idx_orders_date_status ON core.orders (order_date, fulfillment_status);
CREATE INDEX idx_orders_channel_date ON core.orders (channel, order_date);
CREATE INDEX idx_orders_kitchen_date ON core.orders (kitchen_id, order_date);
CREATE INDEX idx_orders_area_date ON core.orders (delivery_area_norm, order_date);

-- Order items
CREATE INDEX idx_order_items_order ON core.order_items (order_id);
CREATE INDEX idx_order_items_menu ON core.order_items (menu_id);

-- Payments
CREATE INDEX idx_payments_order ON core.payments (order_id);
CREATE INDEX idx_payments_date ON core.payments (payment_completed_at);

-- Deliveries
CREATE INDEX idx_deliveries_order ON core.deliveries (order_id);
CREATE INDEX idx_deliveries_rider_date ON core.deliveries (rider_id, delivered_at);
```

## Deviations from Recommended Architecture

1. **No separate `analytics` materialised tables yet** — Will be created in Phase 3 based on query patterns
2. **Customer/Staff/Rider pseudonymisation** — Handled in Phase 1; core tables store only pseudonyms
3. **WhatsApp orders** — Require custom parsing; will be staged separately then merged
4. **Financial workbooks (XLSX)** — Not yet ingested; pending inspection
5. **Text/log files** — Not ingested into relational tables; relevant events extracted manually for timeline

## Next Steps

1. Create staging tables (SQL scripts in `sql-queries/database/`)
2. Create core tables with constraints
3. Build ingestion scripts (`sql-queries/ingestion/`)
4. Implement WhatsApp parser (Python)
5. Implement structural reconciliation for 13 problematic CSVs
6. Run validation suite
7. Create analytical views