# Visual Assets Placeholder Documentation

**Project**: Food Delivery Sales and Operations Analysis  
**Generated**: 2026-12-13  

---

## Visual Assets Inventory

This directory contains placeholder documentation for visual assets that should be generated for the final dashboard and reports. Since actual chart generation requires a BI tool or visualization library, this document describes the required visual assets with specifications.

---

## 1. Required Charts for README & Reports

### 1.1 Monthly Revenue Trend (Line Chart)
- **File**: `monthly-revenue-trend.png`
- **Data Source**: `sql-query-answers/02_sales_performance/Q002_monthly_gross_revenue.csv`
- **Specification**:
  - X-axis: Month (Jan 2025 – Jun 2026)
  - Y-axis: Gross Revenue (₦M)
  - Line: Monthly gross revenue
  - Overlay: 3-month moving average (dashed)
  - Annotations: App launch (Apr 2025), Kitchen 2 (Dec 2025), Migration (Oct 2025), Delivery fee (Apr 2026)
  - Colors: Primary (#1B4F72) for revenue, Gray 400 for MA line
  - Size: 800x450px, 2x for retina

### 1.2 Monthly Order Volume & Completion Rate
- **File**: `monthly-orders-completion.png`
- **Data Source**: `sql-query-answers/02_sales_performance/Q003_monthly_order_volume.csv`
- **Specification**:
  - Dual axis: Bars (orders), Line (completion %)
  - Bars: Total orders (Primary), Completed (Success green)
  - Line: Completion rate % (right axis, Warning orange)
  - Annotations: Migration (Oct 2025), Kitchen 2 (Dec 2025)

### 1.3 Monthly AOV Trend
- **File**: `monthly-aov.png`
- **Data Source**: `sql-query-answers/02_sales_performance/Q004_monthly_aov.csv`
- **Specification**:
  - Line chart with 3-month MA overlay
  - Median line (dashed)
  - Annotations: Migration dip (Nov 2025)

### 1.4 Revenue Decomposition (Stacked Area)
- **File**: `revenue-decomposition.png`
- **Data Source**: `sql-query-answers/02_sales_performance/Q005_revenue_decomposition.csv`
- **Stacked Area Layers** (bottom to top):
  1. Subtotal (Primary blue)
  2. Delivery Fees (Success green)
  3. Service Fees (Warning orange)
  4. Discounts (Negative, Danger red - inverted)
- Annotations: Service fee start (Dec 2025), Delivery fee revision (Apr 2026)

### 1.5 Channel Mix Evolution
- **File**: `channel-mix-evolution.png`
- **Data Source**: `sql-query-answers/06_channel_analysis/Q022_channel_mix_evolution.csv`
- **100% Stacked Bar** by month
- Colors: Website (#1B4F72), WhatsApp (#25D366), App (#3B82F6), Instagram (#E1306C)

### 1.6 Growth Decomposition Waterfall
- **File**: `growth-decomposition-waterfall.png`
- **Data Source**: `sql-query-answers/14_timeline_growth_investigation/Q043_growth_decomposition.csv`
- **Waterfall Chart** (Jan 2025 baseline → May 2026):
  - Baseline revenue
  - Volume effect (Primary blue)
  - AOV effect (Warning orange if negative, Success if positive)
  - Service fee effect (Green)
  - Delivery fee effect (Info blue)
  - Discount effect (Danger red, negative)
  - Final revenue

### 1.7 Monthly Revenue by Channel
- **File**: `channel-monthly-revenue.png`
- **Data Source**: `sql-query-answers/06_channel_analysis/Q021_channel_performance.csv`
- **Stacked Bar** by month, segmented by channel
- Colors: Website (#1B4F72), WhatsApp (#25D366), App (#3B82F6), Instagram (#E1306C)

### 1.8 Channel AOV Comparison
- **File**: `channel-aov-comparison.png`
- Grouped bar chart: Monthly AOV per channel
- Channels: Website, WhatsApp, App, Instagram
- Highlight: App AOV consistently higher/lower than Website

### 1.9 Top Products by Revenue
- **File**: `top-products-revenue.png`
- **Data**: `sql-query-answers/03_product_analysis/Q008_top_products_revenue.csv`
- Horizontal bar chart (top 15)
- Color by category (Main, Side, Beverage, Snack, Dessert)

### 1.10 Product Category Revenue Trend
- **File**: `category-revenue-trend.png`
- **Data Source**: `sql-query-answers/03_product_analysis/Q011_category_revenue.csv`
- Stacked area chart by month
- Categories: Main, Side, Beverage, Snack, Dessert

### 1.11 Channel Mix Evolution
- **File**: `channel-mix-evolution.png`
- 100% Stacked bar by month
- Shows WhatsApp dominance declining, App growing

### 1.11 Zone Performance Map
- **File**: `zone-performance-map.png`
- **Type**: Choropleth or Table with sparklines
- **Data**: Zone performance table
- Zones: UI, Bodija, Agbowo, Ring Road, Iwo Road, Bashorun, Agbowo Shopping Complex, Akobo, Oluyole, Apata, Sango, Mokola, Dugbe, Ologuneru, Oluyole Extension, Sango, Samonda

### 1.11 Kitchen Performance
- **File**: `kitchen-performance.png`
- **Data**: `sql-query-answers/11_kitchen_operations/Q036_kitchen_performance.csv`
- Grouped bar: Orders, Revenue, AOV by kitchen
- KIT-001 vs KIT-002 comparison

### 1.12 Payment Success Rate by Provider
- **File**: `payment-success-rate.png`
- Stacked bar by provider/month
- Colors: Paystack (Primary), POS (Success), Flutterwave (Warning), Bank (Info)

### 1.12 Payment Reconciliation
- **File**: `payment-reconciliation.png`
- Table + Gauge visualization
- Match rates by provider

### 1.13 Migration Impact
- **File**: `migration-impact.png`
- **Data Source**: `sql-query-answers/14_timeline_growth_investigation/Q047_migration_impact.csv`
- Pre/Post comparison table + chart
- Metrics: Orders, Revenue, Completion Rate, Channel Mix

### 1.14 Delivery Fee Impact
- **File**: `delivery-fee-impact.png`
- **Data Source**: `sql-query-answers/14_timeline_growth_investigation/Q048_delivery_fee_impact.csv`
- Pre/Post Apr 2026 comparison
- Zone-level fee changes heatmap

### 1.15 Service Fee Impact
- **File**: `service-fee-impact.png`
- **Data Source**: `sql-query-answers/14_timeline_growth_investigation/Q046_service_fee_impact.csv`
- Monthly service fee revenue + % of revenue

### 1.16 App Launch Impact
- **File**: `app-launch-impact.png`
- **Data Source**: `sql-query-answers/14_timeline_growth_investigation/Q044_app_launch_impact.csv`
- Pre/Post Apr 2025 comparison

### 1.17 Kitchen Opening Impact
- **File**: `kitchen-opening-impact.png`
- **Data Source**: `sql-query-answers/14_timeline_growth_investigation/Q045_kitchen_opening_impact.csv`
- Pre/Post Dec 2025 comparison

### 1.18 Delivery Fee Impact
- **File**: `delivery-fee-impact.png`
- **Data Source**: `sql-query-answers/14_timeline_growth_investigation/Q048_delivery_fee_impact.csv`
- Pre/Post Apr 2026 comparison
- Zone-level fee change heatmap

### 1.19 WhatsApp Gap Analysis
- **File**: `whatsapp-gap-impact.png`
- **Data Source**: `sql-query-answers/14_timeline_growth_investigation/Q049_whatsapp_gap_impact.csv`
- WhatsApp coverage gap visualization

### 1.20 Statistical Change Points
- **File**: `change-point-detection.png`
- **Data Source**: `sql-query-answers/14_timeline_growth_investigation/Q050_statistical_change_point.csv`
- CUSUM chart + Rolling averages

### 1.21 Rolling Averages
- **File**: `rolling-averages.png`
- **Data Source**: `sql-query-answers/14_timeline_growth_investigation/Q050_rolling_averages.csv`
- 7-day and 30-day MA lines

### 1.22 Channel Performance Table
- **File**: `channel-performance-table.png`
- **Source**: `sql-query-answers/06_channel_analysis/Q021_channel_performance.csv`
- Formatted table with sparklines

### 1.23 Customer Cohort Retention
- **File**: `cohort-retention-heatmap.png`
- **Data Source**: `sql-query-answers/04_customer_analysis/Q016_new_vs_returning.csv`
- Cohort matrix heatmap

### 1.24 Customer Frequency Distribution
- **File**: `customer-frequency.png`
- **Source**: `sql-query-answers/04_customer_analysis/Q017_customer_frequency.csv`
- Histogram + Summary stats

### 1.25 Zone Coverage Map
- **File**: `zone-coverage-map.png`
- **Data**: `sql-query-answers/05_geographic_analysis/Q018_zone_performance.csv`
- Choropleth or table with sparklines

### 1.26 Payment Success by Provider
- **File**: `payment-success-by-provider.png`
- Stacked bar by provider/month
- Success/Failed stacked

### 1.27 Payment Reconciliation
- **File**: `payment-reconciliation.png`
- Gauge charts for match rates

### 1.28 Refund Analysis
- **File**: `refund-analysis.png`
- Refund rate by month, reason breakdown

### 1.29 Delivery Performance
- **File**: `delivery-performance.png`
- Volume, completion rate, distance, time

### 1.29 Kitchen Performance
- **File**: `kitchen-performance.png`
- Orders, revenue, AOV by kitchen

### 1.30 Product Performance
- **File**: `product-performance.png`
- Top 20 products by revenue/quantity

### 1.31 Customer Cohort Retention
- **File**: `cohort-retention.png`
- Cohort matrix heatmap

### 1.32 Promotional Effectiveness
- **File**: `promo-effectiveness.png`
- ⚠️ **LIMITED** badge required

### 1.33 Refund Analysis
- **File**: `refund-analysis.png`
- Refund rate, reasons, hotspots

### 1.34 Kitchen Performance
- **File**: `kitchen-performance.png`
- Orders, revenue, AOV by kitchen

### 1.35 Product Performance
- **File**: `product-performance.png`
- Top products, categories

### 1.36 Customer Cohort Retention
- **File**: `customer-cohort-retention.png`
- Cohort matrix heatmap

### 1.37 Promotional Effectiveness
- **File**: `promo-effectiveness.png`
- ⚠️ LIMITED badge

### 1.38 Refund Analysis
- **File**: `refund-analysis.png`
- Rate, reasons, hotspots

### 1.39 Daily/Weekly Patterns
- **File**: `daily-weekly-patterns.png`
- Day of week, hourly patterns

### 1.40 Monthly Revenue by Channel
- **File**: `monthly-revenue-by-channel.png`
- Stacked bar by channel

### 1.41 Service Fee Impact
- **File**: `service-fee-impact.png`
- Service fee % of revenue over time

### 1.42 Delivery Fee Impact
- **File**: `delivery-fee-impact-detailed.png`
- Zone-level fee changes

### 1.43 Migration Impact
- **File**: `migration-impact-detailed.png`
- Pre/Post comparison

### 1.44 App Launch Impact
- **File**: `app-launch-impact-detailed.png`
- Pre/Post Apr 2025

### 1.45 Kitchen Opening Impact
- **File**: `kitchen-opening-impact-detailed.png`
- Pre/Post Dec 2025

### 1.46 Service Fee Impact
- **File**: `service-fee-impact-detailed.png`
- Service fee % of revenue over time

### 1.47 Delivery Fee Impact
- **File**: `delivery-fee-impact-detailed.png`
- Zone-level fee changes

### 1.48 WhatsApp Gap
- **File**: `whatsapp-gap-detailed.png`
- Coverage analysis

### 1.49 Statistical Change Points
- **File**: `change-points.png`
- CUSUM + Rolling averages

### 1.50 Rolling Averages
- **File**: `rolling-averages.png`
- 7-day and 30-day MA

---

## 2. Dashboard Screenshots (for README)

| File | Description | Size |
|------|-------------|------|
| `dashboard-executive-overview.png` | Page 1 - Executive Overview | 1440x900 |
| `dashboard-sales-performance.png` | Page 2 - Sales Performance | 1440x900 |
| `dashboard-products.png` | Page 3 - Products | 1440x900 |
| `dashboard-customers.png` | Page 4 - Customers | 1440x900 |
| `dashboard-channels-geo.png` | Page 5 - Channels & Geography | 1440x900 |
| `dashboard-payments-promotions.png` | Page 6 - Payments & Promotions | 1440x900 |
| `dashboard-operations.png` | Page 7 - Operations | 1440x900 |

---

## 3. Report Figures

| File | Description |
|------|-------------|
| `figure-1-monthly-revenue.png` | Monthly revenue trend |
| `figure-2-revenue-decomposition.png` | Revenue decomposition |
| `figure-3-channel-evolution.png` | Channel mix evolution |
| `figure-4-growth-decomposition.png` | Growth decomposition waterfall |
| `figure-5-migration-impact.png` | Migration impact |
| `figure-6-app-launch.png` | App launch impact |
| `figure-7-kitchen-opening.png` | Kitchen opening |
| `figure-8-service-fee.png` | Service fee impact |
| `figure-9-delivery-fee.png` | Delivery fee revision |
| `figure-10-growth-decomposition.png` | Growth decomposition |
| `figure-11-channel-mix.png` | Channel mix evolution |
| `figure-12-top-products.png` | Top products |
| `figure-13-category-mix.png` | Category mix |
| `figure-14-zone-performance.png` | Zone performance map |
| `figure-15-kitchen-performance.png` | Kitchen performance |
| `figure-16-payment-mix.png` | Payment mix |
| `figure-17-revenue-decomposition.png` | Revenue decomposition detail |
| `figure-18-channel-mix-evolution.png` | Channel mix evolution |
| `figure-19-growth-decomposition.png` | Growth decomposition detail |
| `figure-20-migration-impact.png` | Migration impact detail |

---

## 3. Generation Notes

### Tools Recommended
- **Python**: Matplotlib, Seaborn, Plotly
- **SQL**: Direct queries from `sql-queries/` and `sql-query-answers/`
- **Export**: 2x PNG for retina, SVG for vectors

### Color Palette (Consistent Across All)
```python
colors = {
    'primary': '#1B4F72',
    'primary_light': '#2E6B9E',
    'success': '#10B981',
    'warning': '#F59E0B',
    'danger': '#EF4444',
    'info': '#3B82F6',
    'website': '#1B4F72',
    'whatsapp': '#25D366',
    'app': '#3B82F6',
    'instagram': '#E1306C',
    'primary_light': '#2E6B9E',
    'primary_dark': '#0F344F',
    'gray_100': '#F3F4F6',
    'gray_200': '#E5E7EB',
    'gray_600': '#4B5563',
    'gray_900': '#111827',
}
```

### Chart Dimensions
| Type | Width | Height | DPI |
|------|-------|--------|-----|
| Full-width chart | 1440 | 810 | 144 |
| Half-width chart | 700 | 400 | 144 |
| KPI card | 300 | 140 | 144 |
| Mobile chart | 375 | 300 | 144 |
| Thumbnail | 400 | 225 | 72 |

### File Naming Convention
```
{category}-{name}.png
Categories: chart-, figure-, dashboard-, table-
Example: chart-monthly-revenue-trend.png
```

### Export Settings
- **PNG**: 2x for retina, transparent background where needed
- **SVG**: For vector scalability (charts, icons)
- **PDF**: For reports (multi-page)
- **CSV**: Data exports (UTF-8, comma-delimited)

### Naming Convention
- `category-name-variant.png`
- Lowercase, kebab-case
- No spaces, no special chars
- Max 60 chars

---

## 4. Placeholder Status

| Asset | Status | Notes |
|-------|--------|-------|
| All charts | 🟡 PLACEHOLDER | Generate from SQL results |
| Dashboard screenshots | 🟡 PLACEHOLDER | Capture from BI tool |
| Report figures | 🟡 PLACEHOLDER | Generate from queries |
| Dashboard screenshots | 🟡 PLACEHOLDER | Capture from BI tool |

---

*Visual Assets Specification v1.0 | Generated 2026-12-13*