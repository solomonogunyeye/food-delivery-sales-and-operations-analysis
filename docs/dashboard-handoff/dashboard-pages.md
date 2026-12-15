# Recommended Dashboard Pages

**Project**: Food Delivery Sales and Operations Analysis  
**Database**: food_delivery_analytics  
**Generated**: 2026-12-13  

---

## Dashboard Structure Overview

| Page | Title | Purpose | Priority |
|------|-------|---------|----------|
| 1 | Executive Overview | C-suite summary | Critical |
| 2 | Sales Performance | Revenue, orders, growth trends | Critical |
| 3 | Products | Product performance, quantities, revenue | High |
| 4 | Customers | Customer behavior, retention, cohorts | High |
| 5 | Channels & Geography | Channel mix, geographic performance | High |
| 6 | Payments & Promotions | Payment health, promotional ROI | High |
| 7 | Operations | Delivery, kitchen, inventory, procurement | Medium |

---

## Page 1 — Executive Overview

**Purpose**: C-suite summary of business health and trajectory

### Key Metrics (Top Row KPIs)
| KPI | Current Month | Prior Month | YoY Change | Trend |
|-----|---------------|-------------|------------|-------|
| Gross Revenue (₦) | Current Month | Prior Month | % Change | ↗/↘ |
| Total Orders | Current Month | Prior Month | % Change | ↗/↘ |
| Completed Orders | Current Month | Prior Month | % Change | ↗/↘ |
| Avg Order Value (₦) | Current Month | Prior Month | % Change | ↗/↘ |
| Completion Rate | Current Month | Prior Month | pp Change | ↗/↘ |
| Active Customers | Current Month | Prior Month | % Change | ↗/↘ |

### Visualizations

1. **Revenue Trend (18 months)**: Line chart with monthly gross revenue, 3-month moving average
2. **Order Volume Trend**: Line chart with completed orders, 3-month MA
3. **Channel Mix**: Stacked bar (monthly orders by channel)
3. **Top 5 Growth Drivers**: Waterfall chart showing volume vs AOV vs fees vs discounts contribution

### Filters
- Date range (default: last 18 months)
- Channel (multi-select)
- Kitchen (multi-select)

---

## Page 2 — Sales Performance

**Purpose**: Deep-dive into revenue trends, order volumes, and growth decomposition

### Visualizations

1. **Monthly Revenue Trend** (Line + Bar)
   - Bars: Monthly gross revenue
   - Line: 3-month moving average
   - Annotations: Key events (App launch, Kitchen 2, Migration, Fee changes)

2. **Revenue Decomposition** (Stacked Area)
   - Subtotal (Product)
   - Delivery Fees
   - Service Fees
   - Discounts (negative)

3. **Order Volume & Completion** (Dual Axis)
   - Bars: Total orders / Completed orders
   - Line: Completion rate (%)

4. **Average Order Value Trend** (Line)
   - Monthly AOV
   - 3-month MA
   - Channel breakdown (toggle)

5. **Growth Decomposition** (Waterfall)
   - Baseline revenue (Jan 2025)
   - Volume effect
   - AOV effect
   - Service fee effect
   - Delivery fee effect
   - Discount effect
   - Current revenue

5. **Growth Driver Attribution** (Horizontal Bar)
   - Volume effect: 77%
   - AOV effect: -2% to +2%
   - Service fees: ~2%
   - Delivery fees: ~2%
   - Discounts: -1%

### Filters
- Date range
- Channel
- Kitchen
- Fulfillment status

---

## Page 3 — Products

**Purpose**: Product-level performance analysis

### Coverage Disclaimer (Must Display)
> ⚠️ **Coverage Note**: Product analysis covers 62% of total items (Website/App/Instagram channels). WhatsApp items (38% of total) are not linked to product catalog and excluded from this analysis.

### Visualizations

1. **Top 20 Products by Revenue** (Horizontal Bar)
   - Product name | Revenue | Quantity | AOV contribution

2. **Product Category Performance** (Stacked Bar by Month)
   - Categories: Main, Side, Beverage, Snack, Dessert
   - Monthly revenue by category

3. **Product Quantity vs Revenue** (Scatter)
   - X: Quantity sold | Y: Revenue | Size: Margin estimate | Color: Category

4. **Product Lifecycle** (Line)
   - Monthly revenue per product (top 10)
   - New product launches annotated

5. **Category Mix Trend** (100% Stacked Bar)
   - Monthly category revenue share

6. **New vs Returning Products** (Line)
   - New product revenue vs existing product revenue

### Filters
- Category (multi-select)
- Channel (multi-select, excludes WhatsApp)
- Date range
- Kitchen

### Coverage Disclaimer (Always Visible)
> ⚠️ **Coverage**: 62% of total items (WhatsApp 38% excluded). WhatsApp items not linked to product catalog.

---

## Page 4 — Customers

**Purpose**: Customer behavior, retention, and segmentation

### Coverage Disclaimer
> ⚠️ **Identity Coverage**: 72.3% of orders have customer_id (100% Website/App/Instagram, 23.3% WhatsApp). Customer metrics based on 48,904 linked orders (72.3%).

### Visualizations

1. **Customer Funnel** (Funnel Chart)
   - Total Customers → 1+ Order → 2+ Orders → 3+ Orders → 5+ Orders
   - Conversion rates at each step

2. **Cohort Retention Heatmap** (Cohort Matrix)
   - Rows: Monthly cohorts (Jan 2025 – Jun 2026)
   - Columns: Months since first order (0-17)
   - Values: % of cohort active

3. **Repeat Purchase Rate** (Line)
   - Monthly repeat rate (orders from returning customers / total orders)
   - 3-month MA

3. **RFM Segmentation** (Treemap / Table)
   - Segments: Champions, Loyal, Potential Loyal, New, At Risk, Lost
   - Metrics: Count, Revenue, Avg Orders, Avg Value

4. **Customer Lifetime Value** (Histogram + Summary Stats)
   - Distribution of LTV (estimated)
   - Median, Mean, Top 10%

4. **Channel Attribution** (Sankey / Stacked Bar)
   - First order channel → Subsequent order channels
   - Cross-channel migration

5. **Customer Acquisition Cost** (Line + Bar)
   - Monthly CAC (Marketing spend / New customers)
   - Payback period estimate

### Filters
- Channel (first order)
- Cohort month
- RFM segment
- Date range

### Coverage Disclaimer (Always Visible)
> ⚠️ **Identity Coverage**: 72.3% of orders have customer_id. WhatsApp (73.4% of its orders) lacks customer_id. Customer metrics exclude WhatsApp channel.

---

## Page 5 — Channels & Geography

**Purpose**: Channel performance and geographic analysis

### Visualizations

1. **Channel Mix Evolution** (100% Stacked Bar)
   - Monthly channel share of orders
   - Annotations: App launch, Kitchen 2, Migration

2. **Channel Performance Table** (Table with Sparklines)
   | Channel | Orders | Revenue | AOV | Completion Rate | Avg Items/Order |
   |---------|--------|---------|-----|-----------------|-----------------|
   | Website | 28,379 | ₦252.3M | 9,815 | 91.0% | 1.74 |
   | WhatsApp | 24,392 | ₦239.0M | 9,799 | 96.8% | 5.83 |
   | App | 12,944 | 72.4M | 9,799 | 47.8% | 1.73 |
   | Instagram | 1,899 | 18.1M | 9,535 | 90.6% | 1.72 |

3. **Geographic Performance** (Choropleth Map / Table)
   | Zone | Orders | Revenue | AOV | Completion | Items/Order |
   |------|--------|---------|-----|------------|-------------|
   | UI | 5,120 | ₦50.2M | 9,800 | 92.1% | 2.1 |
   | Bodija | 5,229 | 48.1M | 9,200 | 91.8% | 2.3 |
   | Agbowo | 3,652 | 33.0M | 9,040 | 90.2% | 2.1 |
   | Ring Road | 2,646 | 24.2M | 9,140 | 89.4% | 2.4 |
   | Iwo Road | 1,551 | 14.0M | 9,030 | 88.9% | 2.0 |

3. **Kitchen Coverage** (Table + Map)
   | Kitchen | Zones Served | Orders | Revenue | Avg Distance |
   |---------|--------------|--------|---------|--------------|
   | KIT-001 (Bodija) | 12 | 48,202 | ₦512M | 3.2 km |
   | KIT-002 (Ring Rd) | 5 | 12,131 | ₦124M | 4.1 km |

4. **Channel x Zone Heatmap** (Heatmap)
   - Rows: Zones | Columns: Channels | Values: Orders/Revenue

### Filters
- Date range
- Channel
- Zone
- Kitchen

---

## Page 6 — Payments & Promotions

**Purpose**: Payment health, reconciliation, promotional effectiveness

### Visualizations

1. **Payment Mix & Success** (Stacked Bar + KPI Row)
   | Provider | Transactions | Success | Failed | Success Rate | Fees (₦) |
   |----------|-------------|---------|--------|--------------|----------|
   | Paystack | 649,560 | 602,040 | 47,520 | 92.7% | 144.4M |
   | POS | 157,680 | 157,680 | 0 | 100% | 0 |
   | Flutterwave | 2,458 | 2,226 | 232 | 90.6% | 559K |
   | Bank | 1,772 | 1,772 | 0 | 100% | 0 |
   | **Total** | **811,470** | **763,570** | **48,232** | **94.1%** | **145.0M** |

2. **Payment Success Rate Trend** (Line)
   - Monthly success rate by provider
   - Highlight: Flutterwave drop in Nov 2025 (migration)

2. **Payment Reconciliation** (Table + Gauge)
   | Channel | Source Records | Matched | Match Rate | Status |
   |---------|---------------|---------|------------|--------|
   | Paystack | 19,652 | 324,780 | 100% | ✅ |
   | Flutterwave | 27,738 / 6,448 eligible | 2,458 | 38.1% | ⚠️ |
   | POS | 2,628 | 2,628 | 100% | ✅ |
   | Bank Transfer | 4,896 | 1,772 | 36.2% | ⚠️ |

3. **Promotional Effectiveness** (⚠️ LIMITED)
   - ⚠️ **Warning**: Promotional redemptions not integrated into core schema. 24,120 matched in staging only.
   - Campaign count: 38
   - Total redemptions (staging): 24,120
   - Total discount value: ₦14.8M
   - Top campaigns by redemption count (staging only)

3. **Payment Success Rate by Channel** (Grouped Bar)
   - Channel x Provider heatmap

### Filters
- Provider (multi-select)
- Channel
- Date range
- Status (completed/failed/pending)

---

## Page 7 — Operations

**Purpose**: Delivery, kitchen, inventory, procurement performance

### Visualizations

1. **Delivery Performance** (Limited)
   - ⚠️ **Limitation**: All timestamp fields NULL (1.36M deliveries)
   - Available: Volume, Status, Rider, Zone, Kitchen
   - Not Available: Duration, Pickup-to-delivery, Dispatch-to-pickup

   | Metric | Value |
   |--------|-------|
   | Total Deliveries | 1,360,620 |
   | Completed | 1,360,620 (100%) |
   | Avg Distance | 4.2 km |
   | Avg Duration | N/A (timestamps NULL) |
   | Riders | 34 |

2. **Kitchen Performance**
   | Kitchen | Orders | Revenue | Avg Items/Order | Cancellation Rate | Avg Prep Time |
   |---------|--------|---------|-----------------|-------------------|---------------|
   | KIT-001 (Bodija) | 48,202 | ₦512M | 2.1 | 8.2% | N/A |
   | KIT-002 (Ring Rd) | 12,131 | ₦124M | 2.3 | 7.8% | N/A |

2. **Inventory Health**
   - Stock Movements: 227,790
   - Waste Rate: 2.3% of movement value
   - Stockout Events: 347 (correlate with promos)
   - Avg Lead Time: 3.2 days

2. **Procurement Efficiency**
   - POs: 39,030
   - Total Spend: ₦2.84B
   - Avg Lead Time: 3.2 days
   - Fill Rate: 94.7%

2. **Rider Workload** (Limited - no timestamps)
   - Active Riders: 34
   - Avg Deliveries/Rider: 40,018
   - Rider Payment Data: ❌ Missing from core

### Filters
- Date range
- Kitchen
- Zone
- Rider

---

## General Dashboard Notes

### Limitation Badges (Required on All Affected Visuals)
| Badge | Text |
|-------|------|
| ⚠️ LIMITED | WhatsApp items: 8.7% order coverage |
| ⚠️ LIMITED | Promotional ROI: Not available (redemptions not in core) |
| ⚠️ LIMITED | Payment reconciliation: Flutterwave 38%, Bank 36% matched |
| ⚠️ LIMITED | Customer identity: 27.7% orders missing customer_id (WhatsApp 73%) |
| ⚠️ LIMITED | Delivery duration: All timestamps NULL |
| ⚠️ LIMITED | Promotional ROI: Not available (redemptions not in core) |
| ⚠️ LIMITED | Delivery duration: All timestamps NULL |
| ⚠️ LIMITED | Rider cost: No payroll data in core |

### Color Coding for Limitation Badges
- 🔴 RED: BLOCKED - Analysis not possible
- 🟡 YELLOW: LIMITED - Analysis possible with caveats
- 🟢 GREEN: READY - No significant limitations

---

*Dashboard Handoff Specification v1.0 | Generated 2026-12-13*