# Food Delivery Sales and Operations Analysis

## Project Overview

This repository contains a comprehensive sales and business analytics project for a fictional food-delivery establishment operating in Ibadan, Nigeria. The dataset is **synthetic**—designed to mirror real-world business operations and transactional structures—and is **not a direct export of actual customer transactions**.

**Reporting Period**: 1 January 2025 – 30 June 2026

## Data Provenance

- **Source**: Synthetic dataset generated to simulate a food-delivery business with owned kitchens, riders, and multiple ordering channels
- **Authorization**: The project context and use of supplied materials were authorised
- **Synthetic Nature**: All orders, customers, staff, riders, payments, and operational events are generated fiction. No real individuals or establishments are represented.
- **Real-World Grounding**: Operating environment parameters (wages, fuel prices, inflation, holidays, geography) are based on published Nigerian data to ensure plausible behaviour.

## Privacy Protection

**Establishment-identifying and potentially sensitive information has been redacted or protected:**

- Establishment name replaced with `REDACTED` throughout
- Personal names pseudonymized (e.g., `CUSTOMER_00001`, `RIDER_00001`, `EMPLOYEE_00001`)
- Phone numbers masked (last 4 digits → `XXXX`)
- Email addresses masked (local part → `x***@domain`)
- GPS coordinates generalized to ~1km precision
- Private communications (WhatsApp exports, chat logs) excluded from publication
- Mapping keys stored in `.privacy_mappings/` (Git-ignored, not published)

See [documentation/privacy-and-redaction-report.md](documentation/privacy-and-redaction-report.md) for full details.

## Repository Structure

```
food-delivery-sales-and-operations-analysis/
│
├── README.md                          # This file
├── Data-Dictionary.md                 # Field-level documentation
├── .gitignore                         # Git exclusion rules
│
├── data/
│   ├── raw-original/                  # UNTOUCHED source files (Git-ignored)
│   ├── raw-redacted/                  # Privacy-protected copies (Git-ignored until verified)
│   └── cleaned/                       # Standardized, analysis-ready CSVs (Git-ignored until verified)
│
├── sql-queries/                       # Analytical SQL queries
├── sql-query-answers/                 # Executed query results as CSV
│
├── documentation/
│   ├── source-inventory.csv           # Complete file inventory with hashes
│   ├── data-profiling-report.md       # Dataset condition assessment
│   ├── data-cleaning-report.md        # Transformation documentation
│   ├── data-quality-report.md         # Quality metrics and concerns
│   ├── data-exceptions.csv            # Files with processing issues
│   ├── duplicate-register.csv         # Exact duplicate rows detected
│   ├── privacy-and-redaction-report.md # Privacy protection documentation
│   └── sales-timeline-investigation-plan.md # Operational event chronology
│
├── scripts/
│   ├── source_inventory.py            # File inventory and profiling
│   ├── privacy_redaction.py           # PII protection
│   ├── privacy_scan.py                # Automated privacy verification
│   ├── csv_cleaning.py                # Standardization pipeline
│   └── generate_reports.py            # Report generation
│
├── dashboard/                         # Analytical dashboard assets (Phase 5)
└── images/                            # Charts and visualizations (Phase 5)
```

## Current Status: Phase 5 Complete

This repository has completed all five phases:

| Phase | Status | Description |
|-------|--------|-------------|
| **1. Foundation & Data Audit** | ✅ Complete | Source verification, profiling, privacy protection, CSV cleaning |
| **2. Database Build** | ✅ Complete | PostgreSQL schema design and data loading |
| **3. SQL Query Development** | ✅ Complete | Analytical query catalogue |
| **4. Analysis & Findings** | ✅ Complete | Query execution, statistical analysis, investigation |
| **5. Dashboard & Documentation** | ✅ Complete | Visualization, final reports, handoff |

## Key Dataset Characteristics

- **996 source files** across 7 formats (CSV, JSON, JSONL, TXT, LOG, MD, XLSX)
- **612 CSV files** covering orders, payments, deliveries, riders, staff, inventory, procurement, marketing, finance, technology, and external factors
- **Reporting period**: 18 months (Jan 2025 – Jun 2026)
- **Channels**: Website, Mobile App (launched ~Apr 2025), WhatsApp, Instagram/Facebook DMs
- **Kitchens**: KIT-001 (Bodija, Sep 2024), KIT-002 (Ring Road, opened 15 Sep 2025)
- **Delivery zones**: 17 zones across Ibadan
- **Major system change**: Order platform migration 8 Nov 2025 (schema, ID format, status vocabulary)
- **Commercial changes**: Service fee introduced 1 Oct 2025; delivery fee revised Apr 2026

## Data Quality Notes

- Multiple date formats (DD/MM/YYYY, MM/DD/YYYY, ISO, clock times only)
- Multiple monetary formats (5500, 5,500, NGN 5,500.00, N5,500.00)
- Schema change at Nov 2025 migration (documented and handled)
- Duplicate exports exist (some identical, registered in duplicate-register.csv)
- Customer identity fragmentation across systems (ID, phone, name, handle, email)
- Order reference format variations (ORD-000000, ORD-YYYY-000000, ORD000000, #number, FLW-number)
- 18 WhatsApp order files require custom parsing (items column with pipe-separated values)
- 8 finance expense files and 5 refund request files have inconsistent column counts

## Analytical Focus

The project investigates:

1. Sales and demand patterns (volume, AOV, seasonality, channel mix)
2. Unit economics (cost per order, contribution by item/zone/channel/customer)
3. Profitability over time (monthly P&L reconstruction)
4. Operations (prep time, rider efficiency, on-time performance)
4. Inventory and procurement (stock accuracy, supplier performance)
5. Customer behaviour (cohorts, retention, RFM, service recovery)
6. Payments (failure rates, reconciliation, settlement)
7. Technology incidents (impact on demand, channel substitution)
8. Service quality (response time, resolution, CSAT)
9. Marketing effectiveness (promo redemption, ROAS)

**Particular focus**: Whether sales increase significantly during the middle of the reporting period, and if so, disentangling the contributions of:
- Genuine order volume growth
- Price changes
- New fees (service fee, delivery fee revision)
- New channels (mobile app)
- Operational expansion (second kitchen)
- Improved data capture (migration)
- Seasonal/external factors

## Usage

### Prerequisites
- Python 3.11+
- PostgreSQL 15+ (for Phase 2+)
- Required Python packages: `pandas`, `openpyxl`, `psycopg2`

### Reproducing Phase 1 Results
```bash
# 1. Verify source archives
sha256sum files.zip FOODTECH_RAW_DATA.zip

# 2. Run inventory and profiling
python scripts/source_inventory.py

# 2. Apply privacy redaction
python scripts/privacy_redaction.py

# 3. Verify privacy
python scripts/privacy_scan.py

# 4. Clean and standardize CSVs
python scripts/csv_cleaning.py

# 5. Generate reports
python scripts/generate_reports.py
```

## Disclaimer

**Analytical findings relate to the supplied synthetic dataset and must not be presented as verified findings about a real establishment.** The dataset is fictional and designed for analytical training and demonstration purposes. Any resemblance to actual businesses, persons, or events is coincidental.

## License

This project is for analytical demonstration purposes. The synthetic dataset and analysis are provided as-is without warranty.

---

*Generated as part of Phase 5 completion. See documentation/ for detailed reports.*