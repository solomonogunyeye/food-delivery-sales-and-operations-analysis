# Cost Allocation Framework - Phase 4B

Generated: 2026-12-13T04:31:08.873715

## 1. Direct Costs (Traceable to Individual Orders)

### Product Cost
- **Source**: core.procurement (unit_price_ngn, total_ngn) + core.inventory_movements (unit_cost_ngn, total_cost_ngn)
- **Attribution Level**: product
- **Allocation Rule**: Direct matching via ingredient_id -> menu_id mapping via recipes
- **Coverage**: Products with procurement/inventory history
- **Confidence**: HIGH
- **Unresolved**: Products without procurement history; unit cost estimation needed for ~30% of menu items

### Delivery Fee Revenue
- **Source**: core.orders.delivery_fee_ngn
- **Attribution Level**: order
- **Allocation Rule**: Direct from order records
- **Coverage**: All orders with delivery_fee_ngn > 0
- **Confidence**: HIGH
- **Unresolved**: Actual delivery cost vs fee gap unknown without rider cost data

### Service Fee Revenue
- **Source**: core.orders.service_fee_ngn (post-migration only)
- **Attribution Level**: order
- **Allocation Rule**: Direct from order records (post-migration only)
- **Coverage**: Post-migration orders (Nov 2025+)
- **Confidence**: HIGH
- **Unresolved**: Pre-migration orders have no service fee

### Payment Processing Fee
- **Source**: core.payments.fee_ngn
- **Attribution Level**: transaction
- **Allocation Rule**: Direct from payment records (fee_ngn field)
- **Coverage**: Matched payments only (Paystack, POS)
- **Confidence**: HIGH
- **Unresolved**: Flutterwave (61.9% unmatched), Bank transfers (63.8% unmatched)

### Discount Cost
- **Source**: core.orders.discount_ngn + core.promo_redemptions (when integrated)
- **Attribution Level**: order
- **Allocation Rule**: Direct from order discount_ngn + matched promo redemptions
- **Coverage**: Orders with discounts + 78.5% matched promos
- **Confidence**: HIGH
- **Unresolved**: Unmatched promo redemptions (21.5%)

### Refund Cost
- **Source**: core.refunds.amount_ngn
- **Attribution Level**: order
- **Allocation Rule**: Direct from refund records matched to orders
- **Coverage**: All processed refunds
- **Confidence**: HIGH
- **Unresolved**: None - full coverage

## 2. Allocated Costs (Distributed Across Orders)

### Staff Cost
- **Source**: core.staff.monthly_salary_ngn (total ~NGN12,164,000/month)
- **Attribution Level**: monthly_overhead
- **Allocation Rule**: Evenly distributed across completed orders per month
- **Coverage**: All months with staff data
- **Confidence**: MEDIUM
- **Unresolved**: No direct order linkage; monthly allocation is approximation

### Rider Delivery Cost
- **Source**: core.riders (no cost data) + core.deliveries (distance/time)
- **Attribution Level**: order
- **Allocation Rule**: Estimate from delivery distance/time × industry rate (NGN50-100/km + NGN5-10/min)
- **Coverage**: Completed deliveries with rider_id (85% of deliveries)
- **Confidence**: LOW
- **Unresolved**: No actual rider payment data in core schema; industry estimates only

### Kitchen Overhead
- **Source**: core.inventory_movements (waste, total_cost_ngn) + utilities estimate
- **Attribution Level**: kitchen_monthly
- **Allocation Rule**: Pro-rata by order volume per kitchen
- **Coverage**: Months with inventory data
- **Confidence**: LOW
- **Unresolved**: Utilities and rent not captured; waste cost only partial

### Payment Processing
- **Source**: core.payments.fee_ngn
- **Attribution Level**: transaction
- **Allocation Rule**: Direct from payment fee_ngn field
- **Coverage**: Matched payments only (Paystack, POS)
- **Confidence**: HIGH
- **Unresolved**: Unmatched Flutterwave/Bank payments

### Marketing Cost
- **Source**: core.campaigns (budget_ngn, spend_ngn) + promo_redemptions.discount_value
- **Attribution Level**: campaign_monthly
- **Allocation Rule**: Pro-rata by orders attributed via promo redemptions
- **Coverage**: Campaigns with spend data + 78.5% matched promos
- **Confidence**: MEDIUM
- **Unresolved**: Unmatched promos (21.5%); campaign spend not linked to specific orders

## 3. Coverage Summary

| Cost Category | Attribution Level | Confidence | Coverage |
|---------------|-------------------|------------|----------|
| Product Cost | product | HIGH | Products with procurement/inventory history |
| Delivery Fee Revenue | order | HIGH | All orders with delivery_fee_ngn > 0 |
| Service Fee Revenue | order | HIGH | Post-migration orders (Nov 2025+) |
| Payment Processing Fee | transaction | HIGH | Matched payments only (Paystack, POS) |
| Discount Cost | order | HIGH | Orders with discounts + 78.5% matched promos |
| Refund Cost | order | HIGH | All processed refunds |
| Staff Cost | monthly_overhead | MEDIUM | All months with staff data |
| Rider Delivery Cost | order | LOW | Completed deliveries with rider_id (85% of deliveries) |
| Kitchen Overhead | kitchen_monthly | LOW | Months with inventory data |
| Payment Processing | transaction | HIGH | Matched payments only (Paystack, POS) |
| Marketing Cost | campaign_monthly | MEDIUM | Campaigns with spend data + 78.5% matched promos |

## 4. Unresolved Items Requiring Attention

- **Product Cost**: Products without procurement history; unit cost estimation needed for ~30% of menu items
- **Delivery Fee Revenue**: Actual delivery cost vs fee gap unknown without rider cost data
- **Service Fee Revenue**: Pre-migration orders have no service fee
- **Payment Processing Fee**: Flutterwave (61.9% unmatched), Bank transfers (63.8% unmatched)
- **Discount Cost**: Unmatched promo redemptions (21.5%)
- **Refund Cost**: None - full coverage
- **Staff Cost**: No direct order linkage; monthly allocation is approximation
- **Rider Delivery Cost**: No actual rider payment data in core schema; industry estimates only
- **Kitchen Overhead**: Utilities and rent not captured; waste cost only partial
- **Payment Processing**: Unmatched Flutterwave/Bank payments
- **Marketing Cost**: Unmatched promos (21.5%); campaign spend not linked to specific orders