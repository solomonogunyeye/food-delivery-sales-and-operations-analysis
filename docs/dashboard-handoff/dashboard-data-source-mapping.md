# Dashboard Data Source Mapping

**Project**: Food Delivery Sales and Operations Analysis  
**Database**: food_delivery_analytics  
**Generated**: 2026-12-13  

---

## Data Source Mapping

| Dashboard Visual | Database Schema | Table/View | Key Fields | Required Filters | Known Limitations | Query Reference |
|---|---|---|---|---|---|---|
| **Executive Overview** | | | | | | |
| Gross Revenue KPI | core | orders | total_ngn | date range | None | Q001 |
| Total Orders | core.orders | order_id | date range | None | Q001 |
| Completed Orders | core.orders | fulfillment_status='completed' | date range | None | Q003 |
| Avg Order Value | AVG(total_ngn) | core.orders | date range | None | Q004 |
| **Monthly Revenue Trend** | | | | | | |
| Monthly Gross Revenue | core.orders | total_ngn, order_date | DATE_TRUNC('month', order_date) | None | Q002 |
| Monthly Subtotal | core.orders | subtotal_ngn | DATE_TRUNC('month') | None | Q005 |
| Monthly Delivery Fees | core.orders | delivery_fee_ngn | DATE_TRUNC | None | Q005 |
| Monthly Service Fees | core.orders | service_fee_ngn | DATE_TRUNC | Post-migration only | Q005 |
| Monthly Discounts | core.orders | discount_ngn | DATE_TRUNC | None | Q005 |
| **Monthly Order Volume** | | | | | | |
| Total Orders | core.orders | order_id, order_date | DATE_TRUNC('month') | None | Q003 |
| Completed Orders | core.orders | fulfillment_status='completed' | DATE_TRUNC | None | Q003 |
| Cancelled/Failed/Pending | core.orders | fulfillment_status | DATE_TRUNC | None | Q003 |
| Completion Rate | core.orders | fulfillment_status | DATE_TRUNC | None | Q003 |
| **Monthly AOV** | | | | | | |
| AOV Trend | core.orders | total_ngn, order_date | DATE_TRUNC('month') | None | Q004 |
| Median Order Value | core.orders | PERCENTILE_CONT(0.5) | DATE_TRUNC | None | Q004 |
| **Revenue Decomposition** | | | | | | |
| Monthly Subtotal | core.orders | subtotal_ngn | DATE_TRUNC('month') | None | Q005 |
| Monthly Delivery Fees | core.orders | delivery_fee_ngn | DATE_TRUNC | None | Q005 |
| Monthly Service Fees | core.orders | service_fee_ngn | DATE_TRUNC | Post-migration only | Q005 |
| Monthly Discounts | core.orders | discount_ngn | DATE_TRUNC | None | Q005 |
| **Fulfillment Rates** | | | | | | |
| Monthly Completion Rate | core.orders | fulfillment_status | DATE_TRUNC | None | Q006 |
| Cancellation Rate | core.orders | fulfillment_status='cancelled' | DATE_TRUNC | None | Q006 |
| Refund Rate | core.refunds, core.orders | refund status | DATE_TRUNC | Matched refunds only | Q006 |
| **Daily/Weekly Patterns** | | | | | | |
| Daily Revenue | core.orders | order_date, total_ngn | date | None | Q007 |
| Weekly Revenue | core.orders | DATE_TRUNC('week') | WEEK | None | Q007 |
| Day of Week | core.orders | EXTRACT(DOW) | DOW | None | Q007 |
| Hour of Day | core.orders | EXTRACT(HOUR) | HOUR | None | Q007 |
| **Channel Performance** | | | | | | |
| Channel Monthly | core.orders | channel, order_date | DATE_TRUNC, channel | None | Q044 |
| Channel Share | core.orders | channel, total_ngn | DATE_TRUNC | None | Q044 |
| Channel AOV | core.orders | channel, total_ngn | DATE_TRUNC, channel | None | Q044 |
| **Kitchen Performance** | | | | | | |
| Kitchen Monthly | core.orders | kitchen_id, order_date | DATE_TRUNC, kitchen_id | Post-migration only | Q045 |
| Kitchen Share | core.orders | kitchen_id | DATE_TRUNC | Post-migration | Q045 |
| Zone Performance | core.orders | delivery_area_norm | DATE_TRUNC, zone | None | Q045 |
| **Product Performance** | | | | | | |
| Product Revenue | core.order_items + core.products | line_total_ngn, menu_id | DATE_TRUNC, menu_id | WhatsApp excluded | Q011 |
| Product Quantity | core.order_items | qty, menu_id | DATE_TRUNC | WhatsApp excluded | Q011 |
| Category Revenue | core.order_items + products | line_total_ngn, category | DATE_TRUNC | WhatsApp excluded | Q011 |
| **Customer Analytics** | | | | | | |
| Unique Customers | core.orders | customer_id | date range | WhatsApp missing | Q014 |
| New vs Returning | core.orders | customer_id, order_date | customer_id NOT NULL | WhatsApp gap | Q016 |
| Repeat Purchase Rate | core.orders | customer_id HAVING COUNT>1 | date range | WhatsApp gap | Q016 |
| Cohort Retention | core.orders | customer_id, order_date | DATE_TRUNC | WhatsApp gap | Q016 |
| RFM Segments | core.orders | customer_id, order_date | customer_id NOT NULL | WhatsApp gap | Q016 |
| **Channel Analysis** | | | | | | |
| Channel Monthly | core.orders | channel, order_date | DATE_TRUNC, channel | None | Q021 |
| Channel AOV | core.orders | channel, total_ngn | DATE_TRUNC, channel | None | Q023 |
| Channel Completion | core.orders | channel, fulfillment_status | DATE_TRUNC, channel | None | Q021 |
| **Geographic** | | | | | | |
| Zone Performance | core.orders + delivery_zones | delivery_area_norm, total_ngn | DATE_TRUNC, zone_code | None | Q045 |
| Zone AOV | core.orders | delivery_area_norm | DATE_TRUNC | None | Q045 |
| **Kitchen Performance** | | | | | | |
| Kitchen Monthly | core.orders | kitchen_id | DATE_TRUNC, kitchen_id | Post-migration | Q045 |
| Kitchen Share | core.orders | kitchen_id | DATE_TRUNC | Post-migration | Q045 |
| Zone Coverage | core.orders + delivery_zones | kitchen_id, zone_code | DATE_TRUNC | Post-migration | Q045 |
| **Payment Analysis** | | | | | | |
| Payment Success Rate | core.payments | provider, status | payment_completed_at | Flutterwave/Bank unmatched | Q025 |
| Payment Reconciliation | core.payments + core.orders | order_id, amount_ngn | payment_completed_at | Unmatched Flutterwave/Bank | Q026 |
| Payment Channel | core.payments | provider, channel | payment_completed_at | POS no order_id | Q026 |
| **Refund Analysis** | | | | | | |
| Refund Rate | core.refunds + core.orders | status='processed' | requested_at | Matched refunds only | Q030 |
| Refund Reasons | core.refunds | reason, amount_ngn | requested_at | Matched refunds | Q031 |
| **Promotional Analysis** | | | | | | |
| Promo Redemptions | staging.promo_redemptions_matched | matched_order_id | redeemed_at | 0 in core schema | Q028 |
| Campaign Effectiveness | staging.campaigns + promo_redemptions | campaign_id, redeemed_at | staging only | Not in core | Q029 |
| Promo Effectiveness | core.orders + staging.promo | discount_ngn, promo_code | staging only | Not in core | Q028 |
| **Refund Analysis** | | | | | | |
| Refund Rate | core.refunds + core.orders | status='processed' | requested_at | Matched refunds | Q030 |
| Refund Reasons | core.refunds | reason, amount_ngn | requested_at | Matched refunds | Q031 |
| Refund Hotspots | core.refunds + core.orders | reason, menu_id | requested_at | Matched refunds | Q032 |
| **Delivery Performance** | | | | | | |
| Delivery Volume | core.deliveries | order_id | delivered_at | 1.36M records | Q033 |
| Delivery Completion | core.deliveries | outcome='completed' | delivered_at | 100% | Q033 |
| Delivery Performance | core.deliveries | distance_km, actual_min | delivered_at | timestamps NULL | Q034 |
| Rider Performance | core.deliveries | rider_id, distance_km | delivered_at | timestamps NULL | Q034 |
| **Product Performance** | | | | | | |
| Product Revenue | core.order_items + core.products | line_total_ngn, menu_id | order_date | WhatsApp excluded | Q008 |
| Product Quantity | core.order_items | qty, menu_id | order_date | WhatsApp excluded | Q008 |
| Product Category | core.order_items + core.products | line_total, category | order_date | WhatsApp excluded | Q011 |
| **Customer Analytics** | | | | | | |
| Customer Cohorts | core.orders | customer_id, order_date | customer_id NOT NULL | WhatsApp gap | Q016 |
| New vs Returning | core.orders | customer_id, order_date | customer_id NOT NULL | WhatsApp gap | Q016 |
| RFM Segments | core.orders | customer_id, order_date | customer_id NOT NULL | WhatsApp gap | Q017 |
| Customer LTV | core.orders + core.payments | customer_id, total_ngn | customer_id NOT NULL | WhatsApp gap | Q014 |
| RFM Segments | core.orders | customer_id, order_date | customer_id NOT NULL | WhatsApp gap | Q017 |
| **Payment Analysis** | | | | | | |
| Payment Success | core.payments | provider, status | payment_completed_at | Flutterwave/Bank unmatched | Q025 |
| Payment Reconciliation | core.payments + core.orders | order_id, amount_ngn | payment_completed_at | Unmatched FW/Bank | Q026 |
| Channel Payment | core.payments | provider, channel | payment_completed_at | POS no order_id | Q026 |
| **Delivery Performance** | | | | | | |
| Delivery Volume | core.deliveries | order_id | delivered_at | 1.36M records | Q033 |
| Delivery Completion | core.deliveries | outcome='completed' | delivered_at | 100% | Q033 |
| Delivery Performance | core.deliveries | distance_km, actual_min | delivered_at | timestamps NULL | Q034 |
| Rider Performance | core.deliveries | rider_id, distance_km | delivered_at | timestamps NULL | Q034 |
| **Inventory/Procurement** | | | | | | |
| Inventory Velocity | core.inventory_movements | ingredient_id, qty | movement_date | 227K records | Q038 |
| Inventory-Sales Correlation | core.inventory + core.orders | ingredient_id ↔ menu_id | date | recipe linkage needed | Q039 |
| Procurement Costs | core.procurement | total_ngn, po_date | po_date | 39K records | Q039 |
| **Campaigns & Promotions** | | | | | | |
| Campaign Performance | core.campaigns | spend_ngn, reach | start_date, end_date | 38 campaigns | Q027 |
| Promo Redemptions | staging.promo_redemptions_matched | matched_order_id | redeemed_at | 0 in core | Q028 |
| Promo Effectiveness | core.campaigns + staging.promo | campaign_id, redeemed_at | staging only | Not in core | Q029 |
| **Refund Analysis** | | | | | | |
| Refund Rate | core.refunds | status='processed' | requested_at | Matched refunds | Q030 |
| Refund Reasons | core.refunds | reason, amount_ngn | requested_at | Matched refunds | Q031 |
| Refund Hotspots | core.refunds + core.orders | reason, menu_id | requested_at | Matched refunds | Q032 |
| **Kitchen Operations** | | | | | | |
| Kitchen Performance | core.orders | kitchen_id, order_date | DATE_TRUNC | Post-migration only | Q036 |
| Kitchen Distribution | core.orders | kitchen_id, delivery_area_norm | DATE_TRUNC | Post-migration | Q037 |
| **Inventory/Procurement** | | | | | | |
| Inventory Movements | core.inventory_movements | movement_type, qty | movement_date | 227K records | Q038 |
| Waste Analysis | core.inventory_movements | movement_type='waste' | movement_date | waste column | Q038 |
| Stock Accuracy | core.inventory_movements | system_qty vs counted_qty | count_date | count_date | Q038 |
| Procurement | core.procurement | po_date, total_ngn | po_date | 39K records | Q038 |
| **Financial Validation** | | | | | | |
| Revenue Decomposition | core.orders | subtotal, delivery, service, discount, total | order_date | Verified | Q005 |
| Payment Reconciliation | core.payments + core.orders | order_id, amount_ngn | payment_completed_at | 324K matched | Q026 |
| Refund Reconciliation | core.refunds + core.orders | order_id, amount_ngn | requested_at | 50.9K matched | Q031 |
| Migration Impact | core.orders | is_post_migration | order_date | Verified | Q047 |
| Service Fee Impact | core.orders | service_fee_ngn | is_post_migration | Verified | Q046 |
| Delivery Fee Impact | core.orders | delivery_fee_ngn | order_date | Verified | Q048 |

---

## Key Query References

| Query ID | File Path | Purpose |
|---|---|---|
| Q001 | sql-queries/02_sales_performance/Q001_total_gross_revenue.sql | Total gross revenue |
| Q002 | sql-queries/02_sales_performance/Q002_monthly_gross_revenue.sql | Monthly gross revenue |
| Q003 | sql-queries/02_sales_performance/Q003_monthly_order_volume.sql | Monthly order volume |
| Q004 | sql-queries/02_sales_performance/Q004_monthly_aov.sql | Monthly AOV |
| Q005 | sql-queries/02_sales_performance/Q005_revenue_decomposition.sql | Revenue decomposition |
| Q006 | sql-queries/02_sales_performance/Q006_fulfillment_rates.sql | Fulfillment rates |
| Q007 | sql-queries/02_sales_performance/Q007_daily_weekly_pattern.sql | Daily/weekly patterns |
| Q008 | sql-queries/03_product_analysis/Q008_product_revenue.sql | Product revenue |
| Q009 | sql-queries/03_product_analysis/Q009_top_products_quantity.sql | Top products by qty |
| Q011 | sql-queries/03_product_analysis/Q011_category_revenue.sql | Category revenue |
| Q013 | sql-queries/04_customer_analysis/Q014_unique_customers.sql | Unique customers |
| Q014 | sql-queries/04_customer_analysis/Q015_repeat_purchase_rate.sql | Repeat purchase rate |
| Q015 | sql-queries/04_customer_analysis/Q016_new_vs_returning.sql | New vs returning |
| Q016 | sql-queries/04_customer_analysis/Q017_customer_frequency.sql | Customer frequency |
| Q017 | sql-queries/05_geographic_analysis/Q018_zone_performance.sql | Zone performance |
| Q018 | sql-queries/05_geographic_analysis/Q019_zone_growth.sql | Zone growth |
| Q019 | sql-queries/05_geographic_analysis/Q020_kitchen_zone_impact.sql | Kitchen zone impact |
| Q021 | sql-queries/06_channel_analysis/Q021_channel_performance.sql | Channel performance |
| Q022 | sql-queries/06_channel_analysis/Q022_channel_mix_evolution.sql | Channel mix evolution |
| Q023 | sql-queries/06_channel_analysis/Q023_channel_aov.sql | Channel AOV |
| Q024 | sql-queries/06_channel_analysis/Q024_migration_channel_impact.sql | Migration channel impact |
| Q025 | sql-queries/07_payment_analysis/Q025_payment_success_rate.sql | Payment success rate |
| Q026 | sql-queries/07_payment_analysis/Q026_payment_reconciliation.sql | Payment reconciliation |
| Q027 | sql-queries/07_payment_analysis/Q027_payment_channel.sql | Payment channel |
| Q028 | sql-queries/08_marketing_promotions/Q028_discount_impact.sql | Discount impact |
| Q029 | sql-queries/08_marketing_promotions/Q029_campaign_effectiveness.sql | Campaign effectiveness |
| Q030 | sql-queries/09_refunds_cancellations/Q030_cancellation_refund_rates.sql | Cancellation/refund rates |
| Q031 | sql-queries/09_refunds_cancellations/Q031_refund_reasons.sql | Refund reasons |
| Q032 | sql-queries/09_refunds_cancellations/Q032_refund_hotspots.sql | Refund hotspots |
| Q033 | sql-queries/10_delivery_operations/Q033_delivery_performance.sql | Delivery performance |
| Q034 | sql-queries/10_delivery_operations/Q034_delivery_volume_correlation.sql | Delivery-volume correlation |
| Q035 | sql-queries/10_delivery_operations/Q035_kitchen_delivery_impact.sql | Kitchen delivery impact |
| Q036 | sql-queries/11_kitchen_operations/Q036_kitchen_performance.sql | Kitchen performance |
| Q037 | sql-queries/11_kitchen_operations/Q037_kitchen_distribution.sql | Kitchen distribution |
| Q038 | sql-queries/12_inventory_procurement/Q038_inventory_velocity.sql | Inventory velocity |
| Q039 | sql-queries/12_inventory_procurement/Q039_inventory_sales_correlation.sql | Inventory-sales correlation |
| Q040 | sql-queries/12_inventory_procurement/Q040_procurement_costs.sql | Procurement costs |
| Q041 | sql-queries/13_cost_profitability/Q040_product_margin.sql | Product margin |
| Q041 | sql-queries/13_cost_profitability/Q041_operational_costs.sql | Operational costs |
| Q042 | sql-queries/14_timeline_growth_investigation/Q042_change_point_detection.sql | Change point detection |
| Q043 | sql-queries/14_timeline_growth_investigation/Q043_growth_decomposition.sql | Growth decomposition |
| Q044 | sql-queries/14_timeline_growth_investigation/Q044_app_launch_impact.sql | App launch impact |
| Q045 | sql-queries/14_timeline_growth_investigation/Q045_kitchen_opening_impact.sql | Kitchen opening impact |
| Q046 | sql-queries/14_timeline_growth_investigation/Q046_service_fee_impact.sql | Service fee impact |
| Q047 | sql-queries/14_timeline_growth_investigation/Q047_migration_impact.sql | Migration impact |
| Q048 | sql-queries/14_timeline_growth_investigation/Q048_delivery_fee_impact.sql | Delivery fee impact |
| Q049 | sql-queries/14_timeline_growth_investigation/Q049_whatsapp_gap_impact.sql | WhatsApp gap impact |
| Q050 | sql-queries/14_timeline_growth_investigation/Q050_statistical_change_point.sql | Statistical change point |

---

*Data Source Mapping v1.0 | Generated 2026-12-13 | Database: food_delivery_analytics*