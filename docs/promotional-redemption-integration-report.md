# Promotional Redemption Integration Report (Phase 4B Fixed)

Generated: 2026-12-13T04:15:46.492682

## Summary

- Total promo redemption files: 18
- Total promo redemption records: 30,716
- Matched to core orders: 24,120 (78.5%)
- Unmatched: 6,596 (21.5%)

## File Statistics

| File | Records |
|------|---------|
| promo_redemptions_2025_01.csv | 975 |
| promo_redemptions_2025_02.csv | 464 |
| promo_redemptions_2025_03.csv | 1,194 |
| promo_redemptions_2025_04.csv | 432 |
| promo_redemptions_2025_05.csv | 1,029 |
| promo_redemptions_2025_06.csv | 981 |
| promo_redemptions_2025_07.csv | 1,062 |
| promo_redemptions_2025_08.csv | 2,574 |
| promo_redemptions_2025_09.csv | 2,098 |
| promo_redemptions_2025_10.csv | 2,061 |
| promo_redemptions_2025_11.csv | 1,538 |
| promo_redemptions_2025_12.csv | 1,682 |
| promo_redemptions_2026_01.csv | 2,866 |
| promo_redemptions_2026_02.csv | 1,290 |
| promo_redemptions_2026_03.csv | 2,019 |
| promo_redemptions_2026_04.csv | 2,137 |
| promo_redemptions_2026_05.csv | 3,534 |
| promo_redemptions_2026_06.csv | 2,780 |

## Matching Logic

Matched by customer_id + redeemed_at date proximity (±3 days).

## Match Quality

- Exact date match (diff=0): 22063
- 1 day diff: 886
- 2 day diff: 632
- 3 day diff: 539

## Unmatched Analysis

Unmatched records may be due to:
- Customer ID not in core.customers
- No order within ±3 days of redemption
- Redemption for order not in core.orders
- Data quality issues
