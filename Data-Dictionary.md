# Data dictionary

Field-level notes for each source. This describes what each system *intends* a
column to mean. It does not promise the values are correct, complete or
consistent with other sources.

Amounts are Nigerian Naira unless a column says otherwise. Different sources
format money differently (`5500`, `5,500`, `NGN 5,500.00`, `N5,500.00`) and
different sources format dates differently; nothing has been normalised.

---

## orders/website_orders/web_orders_YYYY_MM.csv
Export from the order platform admin.

Schema **before** 8 Nov 2025:
`order_id, created_at, customer_id, customer_name, delivery_area, subtotal,
discount, delivery_fee, total, payment_method, payment_status,
delivery_status, channel`

Schema **from** 8 Nov 2025:
`order_id, created_at, customer_ref, customer_name, delivery_area, subtotal,
discount, delivery_fee, service_fee, order_total, payment_method,
payment_status, fulfillment_status, channel, kitchen_id`

- `order_id` - `ORD-000000` before the migration, `ORD-YYYY-000000` after. The
  numeric part is one continuous sequence.
- `delivery_area` - free text as captured at checkout; the same area appears
  under several spellings.
- `subtotal` excludes delivery and service fee; `discount` is order-level.
- status vocabulary changed at the migration (lower case -> upper case, and
  `cancelled` split into cause-specific values).
- Two months of this export also exist as `..._final.csv` copies.

## orders/mobile_orders/app_orders_YYYY_MM.jsonl
One JSON object per line from the app backend. Keys: `id`, `created`,
`customer`, `total`, `status`, `channel`, `area`, `payment{method,state}`,
`items[{sku,qty}]`, sometimes `discount`. Some objects omit `area`, some have
`customer: null`, and a small number of lines repeat.

## orders/whatsapp_orders/whatsapp_order_book_YYYY_MM.csv
Typed by support at the end of a shift. `date, time, customer, phone, items,
amount, delivery, paid?, area, rider, remark`. No order reference at all.
`customer` is whatever name the phone showed. `paid?` is free text.

## orders/failed_checkout_logs/checkout_failures_YYYY_MM.log
`timestamp ERROR checkout_service session= customer= amount= channel= reason=`.
Only written when the error handler ran.

## orders/abandoned_carts/abandoned_carts_YYYY_MM.csv
`session_id, ts, customer_id, area, cart_value, items, last_step`. `items` is
`SKU:qty` pipe-separated. `customer_id` is blank for logged-out sessions.

## order_items/order_item_exports/order_items_YYYY_MM.csv
`order_id, line_no, menu_id, item_name, qty, unit_price, line_discount,
line_total`. `unit_price` is the price in force on the order date.

## order_items/kitchen_order_sheets/kitchen_sheet_YYYY_MM.txt
Sample of kitchen tickets. Order number appears as `#NNNN`.

## menu/menu_price_history.csv
`menu_id, item_name, category, effective_from, price_ngn` - one row per item
per price revision.

## menu/recipe_sheet_kitchen_copy.csv
`menu_id, item_name, ingredient_id, ingredient, qty_per_portion, unit`.

## payments/paystack_records/paystack_transactions_YYYY_MM.csv
`reference, paid_at, channel, amount, currency, status, customer_email, fees,
order_ref, gateway_response`. `order_ref` is blank when checkout did not pass
it, and occasionally written without hyphens.

## payments/flutterwave_records/flw_transactions_YYYY_MM.json
JSON lines: `id, tx_ref, flw_ref, amount, currency, status, created_at,
app_fee, customer{email,phone_number}`, plus `processor_response` on failures.
`tx_ref` embeds the order number but not the order id format.

## payments/bank_records/account_statement_YYYY_MM.txt
Credit alerts copied out by finance. Blocks of `CREDIT ALERT / Acct / Amt /
Desc / Date / Bal`. `Desc` carries the sender's name as their bank holds it.

## payments/pos_records/moniepoint_pos_YYYY_MM.csv
`TransactionDate, TerminalID, RRN, Amount, Status, Remarks`. Dates are
MM/DD/YYYY. `Remarks` is usually empty.

## payments/transfer_records/cash_collection_YYYY_MM.csv
`date, rider, order, amount_collected, amount_expected, remitted_on, note`.

## payments/payment_gateway_logs/gateway_events_YYYY_MM.log
One line per payment attempt as seen by the platform, with `attempt=` number.

## refunds/
- `refund_records/refund_ledger_YYYY_MM.csv`: `refund_id, order_ref,
  customer_id, amount, reason, requested_on, processed_on, method, status,
  approved_by`. `status` is one of processed / pending / failed / duplicate.
- `refund_requests/refund_requests_YYYY_MM.csv`: what support logged when the
  customer asked, before finance touched it.

## deliveries/
- `dispatch_logs/dispatch_YYYY_MM.csv`: `dispatch_id, order_no, rider_id,
  kitchen, assigned_at, picked_at, delivered_at, distance_km, status`. Times
  are clock times only, entered by the dispatcher.
- `delivery_records/delivery_records_YYYY_MM.csv`: `delivery_id, order_id,
  rider_id, origin, destination, dist_km, est_min, actual_min, traffic,
  outcome, failure_reason` from the rider app.
- `rider_logs/rider_updates_YYYY_MM.txt`: the rider WhatsApp group.

## logistics/
- `gps_logs/gps_pings_YYYY_MM.csv`: `rider_id, ts, lat, lng, speed_kph,
  accuracy_m, order_no`. Pings stop when a rider's data is off.
- `route_logs/route_log_YYYY_MM.csv`: `order_no, rider, origin_area,
  dest_area, route_hint, dist_km, travel_min, stops, deviation_km`.
- `fuel_records/fuel_claims_YYYY_MM.csv`: `date, rider_id, litres,
  unit_price, amount, station, receipt_no`.
- `maintenance/maintenance_log_YYYY_MM.csv`: `date, asset, asset_ref,
  work_done, cost, vendor, downtime_days`.

## riders/
- `rider_profiles.csv`: `rider_id, rider_name, phone, vehicle, shift,
  date_joined, date_left, status, base_kitchen`.
- `rider_payments/rider_payout_YYYY_MM.csv`: weekly. `rider_id, week_ending,
  deliveries, base_pay, per_delivery, distance_bonus, peak_bonus,
  fuel_allowance, deductions, net_payout`.
- `rider_attendance/attendance_YYYY_MM.csv`: `date, rider_id, status, shift,
  note`.
- `rider_incidents/incidents_YYYY_MM.txt`: free text.

## kitchens/
- `preparation_logs/prep_log_YYYY_MM.csv`: `order_no, kitchen, accepted,
  prep_start, prep_done, items, handler` (clock times).
- `kitchen_logs/kitchen_group_chat_YYYY_MM.txt`: the kitchen WhatsApp group.
- `kitchen_logs/kitchen_register.csv`: kitchen ids, coordinates, open dates.
- `kitchen_incidents/incidents_YYYY_MM.md`: written up after the fact.

## inventory/
- `stock_movements/stock_movements_YYYY_MM.csv`: `date, kitchen,
  ingredient_id, ingredient, movement_type, qty, unit, ref`. Consumption is
  posted as a single negative month-end line per ingredient per kitchen;
  receipts are posted per goods-received note.
- `waste_records/waste_YYYY_MM.csv`: `date, kitchen, ingredient_id, qty, unit,
  reason, recorded_by`.
- `stock_counts/stock_count_YYYY_MM.csv`: `count_date, kitchen,
  ingredient_id, system_qty, counted_qty, unit, counted_by`. Counts are
  partial - only part of the range is counted each week.

## procurement/
- `purchase_records/purchase_orders_YYYY_MM.csv`: `po_no, po_date,
  supplier_id, ingredient_id, qty_ordered, unit, unit_price, total,
  expected_date, received_date, qty_received, status`.
- `purchase_records/supplier_directory.csv`: `supplier_id, supplier_name,
  categories, lead_time_days, payment_terms`.
- `supplier_invoices/invoices_YYYY_MM.txt`: typed-out invoices, formatting
  varies by supplier.
- `supplier_messages/supplier_whatsapp_YYYY_MM.txt`: supplier chat.

## staff/
- `employee_records/employee_master.csv`: `emp_id, full_name, role,
  department, monthly_salary_ngn, date_hired, date_exited, shift, location,
  phone`.
- `attendance/attendance_YYYY_MM.csv`: `date, emp_id, status, clock_in,
  clock_out, note`.
- `payroll` under `finance/salary_payments/payroll_YYYY_MM.csv`: `pay_period,
  emp_id, name, role, gross, overtime, deductions, net, paid_on`.
- `staff_incidents/hr_notes_YYYY_MM.txt`: joiners, leavers, queries, leave.

## marketing/
- `campaigns/campaign_master.csv`: `campaign_id, campaign_name, channel,
  start_date, end_date, budget_ngn, spend_ngn, promo_code, discount_pct,
  free_delivery`. `spend_ngn` is sometimes blank.
- `advertising_exports/meta_ads_export_YYYY_MM.csv`: platform column names
  (`Amount spent (NGN)`, `Link clicks`, `Results`, ...).
- `advertising_exports/google_ads_YYYY_MM.csv`: daily rows.
- `promotion_records/promo_redemptions_YYYY_MM.csv`: `redeemed_at,
  promo_code, campaign_id, customer_id, order_ref, discount_value` -
  `order_ref` was never wired up.
- `influencer_records/influencer_invoices_YYYY_MM.txt`.

## customer_service/
- `support_tickets/tickets_YYYY_MM.csv`: `case_id, opened_at, channel,
  customer_ref, order_ref, category, first_response_at, resolved_at,
  resolution, refund_ref, agent_id, csat`. `customer_ref` is sometimes a phone
  number and sometimes a customer id. CSAT is only collected sometimes.
- `whatsapp/`, `instagram_dms/`, `facebook_messages/`: conversation exports,
  `[DD/MM/YYYY, h:mmam] speaker: text`.
- `reviews/reviews_YYYY_MM.csv` and `reviews/social_mentions_YYYY_MM.csv`.
  The sentiment column on social mentions was filled in by an intern, not by
  a model, and is often blank.

## technology/
- `server_logs/app_server_YYYY_MM.log`, `website_logs/access_YYYY_MM.log`,
  `payment_errors/payment_errors_YYYY_MM.log` - system generated, server time
  (UTC+1).
- `outage_records/tech_channel_YYYY_MM.txt` - the internal #tech-ops chat.
- `outage_records/migration_notes.md` - what changed in November 2025.

## finance/
- `expenses/expenses_YYYY_MM.csv`: `date, category, description, amount,
  payment_mode, vendor, approved_by, invoice_ref`. Date and amount formats
  vary within the file because several people maintained it.
- `invoices/supplier_payables_YYYY_MM.csv`: ageing sheet.
- `bills/utility_bills_YYYY_MM.txt`.
- `financial_exports/management_report_YYYY_MM.md`: **a human note containing
  estimates**, not a system output.
- `financial_exports/daily_cash_summary_YYYY.xlsx`: finance's own workbook.
  Some days are missing; some cells are blank; some remarks contradict the
  transaction records.

## customers/
- `customer_registration_logs/registrations_YYYY_MM.csv`: `customer_id,
  signup_time, name, phone, email, area, source_channel`.
- `customer_exports/crm_export_YYYY_MM.csv` (June and December only):
  `cust_id, display_name, msisdn, email, primary_area, first_seen,
  orders_to_date, notes`. Phone formatting is inconsistent, names are
  abbreviated differently, and duplicates were never merged.
- `customer_support_identity_records/identity_notes_YYYY_MM.txt`: support's
  own notes about who is who.

## external/
- `weather/ibadan_daily_weather.csv`: `date, rain_flag, rain_intensity,
  temp_max_c, source` - noted by whoever opened the kitchen, not a weather
  station.
- `fuel_prices/pms_price_oyo.csv`: monthly average pump price actually paid.
- `public_holidays/nigeria_public_holidays.csv`.
- `local_events/university_calendar_notes.txt`.

---

# Known data-quality characteristics

These are described so the analyst knows what kinds of problems to expect. No
specific record is flagged, and no problem has been quantified.

**Identity.** The same customer can appear as a customer id, a phone number, a
WhatsApp display name, an Instagram handle, an email or an abbreviated name,
and the same person may hold more than one customer id. Phone numbers are
written with and without the international prefix.

**References.** Order references appear as `ORD-000000`, `ORD-YYYY-000000`,
`ORD000000`, a bare number, `#number`, and `FLW-number`. Some payment rows have
no order reference at all. The promo redemption export never captured one.

**Time.** Sources record time at different precision and from different
clocks: full system timestamps, clock times only, and human descriptions.
Dispatch times are typed by hand. Customers report times from memory.
Occasional durations are negative.

**Completeness.** Missing values are not uniform. Some fields were never
mandatory, some were dropped at the migration, some are missing because a
person was busy, and some are missing because a device was off.

**Duplication.** Repeated exports, repeated API lines, duplicate customer
records, duplicate payment attempts and, occasionally, a genuine second order
that looks like a duplicate.

**Disagreement.** The order platform, the dispatch sheet, the rider app, the
rider's own message, the customer's message and the support ticket can all give
different times, different statuses and sometimes different riders for the same
delivery. None of them is marked as authoritative.

**Human records.** Kitchen sheets, the WhatsApp order book, the cash sheet, the
finance workbook and the management notes are typed by people and contain
typing errors, estimates and gaps. Management notes in particular are
recollections, not extracts.

