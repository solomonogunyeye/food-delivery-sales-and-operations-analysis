# Data Profiling Report

Generated: 2026-12-12T03:37:46.966067

Total source files: 996

## File Counts by Extension

- .csv: 612
- .json: 18
- .jsonl: 18
- .log: 63
- .md: 31
- .txt: 252
- .xlsx: 2

## Files with Profiling Errors

- finance/expenses/expenses_2025_03.csv: Error tokenizing data. C error: Expected 8 fields in line 6, saw 9

- finance/expenses/expenses_2025_04.csv: Error tokenizing data. C error: Expected 8 fields in line 3, saw 9

- finance/expenses/expenses_2025_09.csv: Error tokenizing data. C error: Expected 8 fields in line 3, saw 9

- finance/expenses/expenses_2025_11.csv: Error tokenizing data. C error: Expected 8 fields in line 3, saw 9

- finance/expenses/expenses_2026_01.csv: Error tokenizing data. C error: Expected 8 fields in line 3, saw 9

- finance/expenses/expenses_2026_02.csv: Error tokenizing data. C error: Expected 8 fields in line 3, saw 9

- finance/expenses/expenses_2026_04.csv: Error tokenizing data. C error: Expected 8 fields in line 3, saw 9

- finance/expenses/expenses_2026_06.csv: Error tokenizing data. C error: Expected 8 fields in line 6, saw 9

- orders/website_orders/web_orders_2025_11.csv: Error tokenizing data. C error: Expected 13 fields in line 527, saw 15

- refunds/refund_requests/refund_requests_2025_02.csv: Error tokenizing data. C error: Expected 6 fields in line 3, saw 7

- refunds/refund_requests/refund_requests_2025_05.csv: Error tokenizing data. C error: Expected 6 fields in line 3, saw 7

- refunds/refund_requests/refund_requests_2025_06.csv: Error tokenizing data. C error: Expected 6 fields in line 5, saw 7

- refunds/refund_requests/refund_requests_2025_12.csv: Error tokenizing data. C error: Expected 6 fields in line 3, saw 7

- refunds/refund_requests/refund_requests_2026_01.csv: Error tokenizing data. C error: Expected 6 fields in line 3, saw 7


## Files with Potentially Sensitive Columns Detected

- customers/customer_exports/crm_export_2025_06.csv: name:display_name; phone:msisdn; email:email
- customers/customer_exports/crm_export_2025_12.csv: name:display_name; phone:msisdn; email:email
- customers/customer_exports/crm_export_2026_06.csv: name:display_name; phone:msisdn; email:email
- customers/customer_registration_logs/registrations_2025_01.csv: name:name; phone:phone; email:email
- customers/customer_registration_logs/registrations_2025_02.csv: name:name; phone:phone; email:email
- customers/customer_registration_logs/registrations_2025_03.csv: name:name; phone:phone; email:email
- customers/customer_registration_logs/registrations_2025_04.csv: name:name; phone:phone; email:email
- customers/customer_registration_logs/registrations_2025_05.csv: name:name; phone:phone; email:email
- customers/customer_registration_logs/registrations_2025_06.csv: name:name; phone:phone; email:email
- customers/customer_registration_logs/registrations_2025_07.csv: name:name; phone:phone; email:email
- customers/customer_registration_logs/registrations_2025_08.csv: name:name; phone:phone; email:email
- customers/customer_registration_logs/registrations_2025_09.csv: name:name; phone:phone; email:email
- customers/customer_registration_logs/registrations_2025_10.csv: name:name; phone:phone; email:email
- customers/customer_registration_logs/registrations_2025_11.csv: name:name; phone:phone; email:email
- customers/customer_registration_logs/registrations_2025_12.csv: name:name; phone:phone; email:email
- customers/customer_registration_logs/registrations_2026_01.csv: name:name; phone:phone; email:email
- customers/customer_registration_logs/registrations_2026_02.csv: name:name; phone:phone; email:email
- customers/customer_registration_logs/registrations_2026_03.csv: name:name; phone:phone; email:email
- customers/customer_registration_logs/registrations_2026_04.csv: name:name; phone:phone; email:email
- customers/customer_registration_logs/registrations_2026_05.csv: name:name; phone:phone; email:email
- customers/customer_registration_logs/registrations_2026_06.csv: name:name; phone:phone; email:email
- customer_service/reviews/social_mentions_2025_01.csv: coordinates:platform
- customer_service/reviews/social_mentions_2025_02.csv: coordinates:platform
- customer_service/reviews/social_mentions_2025_03.csv: coordinates:platform
- customer_service/reviews/social_mentions_2025_04.csv: coordinates:platform
- customer_service/reviews/social_mentions_2025_05.csv: coordinates:platform
- customer_service/reviews/social_mentions_2025_06.csv: coordinates:platform
- customer_service/reviews/social_mentions_2025_07.csv: coordinates:platform
- customer_service/reviews/social_mentions_2025_08.csv: coordinates:platform
- customer_service/reviews/social_mentions_2025_09.csv: coordinates:platform
- customer_service/reviews/social_mentions_2025_10.csv: coordinates:platform
- customer_service/reviews/social_mentions_2025_11.csv: coordinates:platform
- customer_service/reviews/social_mentions_2025_12.csv: coordinates:platform
- customer_service/reviews/social_mentions_2026_01.csv: coordinates:platform
- customer_service/reviews/social_mentions_2026_02.csv: coordinates:platform
- customer_service/reviews/social_mentions_2026_03.csv: coordinates:platform
- customer_service/reviews/social_mentions_2026_04.csv: coordinates:platform
- customer_service/reviews/social_mentions_2026_05.csv: coordinates:platform
- customer_service/reviews/social_mentions_2026_06.csv: coordinates:platform
- external/public_holidays/nigeria_public_holidays.csv: name:holiday_name
- finance/salary_payments/payroll_2025_01.csv: name:name
- finance/salary_payments/payroll_2025_02.csv: name:name
- finance/salary_payments/payroll_2025_03.csv: name:name
- finance/salary_payments/payroll_2025_04.csv: name:name
- finance/salary_payments/payroll_2025_05.csv: name:name
- finance/salary_payments/payroll_2025_06.csv: name:name
- finance/salary_payments/payroll_2025_07.csv: name:name
- finance/salary_payments/payroll_2025_08.csv: name:name
- finance/salary_payments/payroll_2025_09.csv: name:name
- finance/salary_payments/payroll_2025_10.csv: name:name
- finance/salary_payments/payroll_2025_11.csv: name:name
- finance/salary_payments/payroll_2025_12.csv: name:name
- finance/salary_payments/payroll_2026_01.csv: name:name
- finance/salary_payments/payroll_2026_02.csv: name:name
- finance/salary_payments/payroll_2026_03.csv: name:name
- finance/salary_payments/payroll_2026_04.csv: name:name
- finance/salary_payments/payroll_2026_05.csv: name:name
- finance/salary_payments/payroll_2026_06.csv: name:name
- kitchens/kitchen_logs/kitchen_register.csv: name:name; coordinates:latitude; coordinates:longitude
- logistics/gps_logs/gps_pings_2025_01.csv: coordinates:lat; coordinates:lng
- logistics/gps_logs/gps_pings_2025_02.csv: coordinates:lat; coordinates:lng
- logistics/gps_logs/gps_pings_2025_03.csv: coordinates:lat; coordinates:lng
- logistics/gps_logs/gps_pings_2025_04.csv: coordinates:lat; coordinates:lng
- logistics/gps_logs/gps_pings_2025_05.csv: coordinates:lat; coordinates:lng
- logistics/gps_logs/gps_pings_2025_06.csv: coordinates:lat; coordinates:lng
- logistics/gps_logs/gps_pings_2025_07.csv: coordinates:lat; coordinates:lng
- logistics/gps_logs/gps_pings_2025_08.csv: coordinates:lat; coordinates:lng
- logistics/gps_logs/gps_pings_2025_09.csv: coordinates:lat; coordinates:lng
- logistics/gps_logs/gps_pings_2025_10.csv: coordinates:lat; coordinates:lng
- logistics/gps_logs/gps_pings_2025_11.csv: coordinates:lat; coordinates:lng
- logistics/gps_logs/gps_pings_2025_12.csv: coordinates:lat; coordinates:lng
- logistics/gps_logs/gps_pings_2026_01.csv: coordinates:lat; coordinates:lng
- logistics/gps_logs/gps_pings_2026_02.csv: coordinates:lat; coordinates:lng
- logistics/gps_logs/gps_pings_2026_03.csv: coordinates:lat; coordinates:lng
- logistics/gps_logs/gps_pings_2026_04.csv: coordinates:lat; coordinates:lng
- logistics/gps_logs/gps_pings_2026_05.csv: coordinates:lat; coordinates:lng
- logistics/gps_logs/gps_pings_2026_06.csv: coordinates:lat; coordinates:lng
- marketing/advertising_exports/meta_ads_export_2025_01.csv: name:Campaign name
- marketing/advertising_exports/meta_ads_export_2025_02.csv: name:Campaign name
- marketing/advertising_exports/meta_ads_export_2025_03.csv: name:Campaign name
- marketing/advertising_exports/meta_ads_export_2025_04.csv: name:Campaign name
- marketing/advertising_exports/meta_ads_export_2025_05.csv: name:Campaign name
- marketing/advertising_exports/meta_ads_export_2025_06.csv: name:Campaign name
- marketing/advertising_exports/meta_ads_export_2025_07.csv: name:Campaign name
- marketing/advertising_exports/meta_ads_export_2025_08.csv: name:Campaign name
- marketing/advertising_exports/meta_ads_export_2025_09.csv: name:Campaign name
- marketing/advertising_exports/meta_ads_export_2025_10.csv: name:Campaign name
- marketing/advertising_exports/meta_ads_export_2025_11.csv: name:Campaign name
- marketing/advertising_exports/meta_ads_export_2025_12.csv: name:Campaign name
- marketing/advertising_exports/meta_ads_export_2026_01.csv: name:Campaign name
- marketing/advertising_exports/meta_ads_export_2026_02.csv: name:Campaign name
- marketing/advertising_exports/meta_ads_export_2026_03.csv: name:Campaign name
- marketing/advertising_exports/meta_ads_export_2026_04.csv: name:Campaign name
- marketing/advertising_exports/meta_ads_export_2026_05.csv: name:Campaign name
- marketing/advertising_exports/meta_ads_export_2026_06.csv: name:Campaign name
- marketing/campaigns/campaign_master.csv: name:campaign_name
- menu/menu_price_history.csv: name:item_name
- menu/recipe_sheet_kitchen_copy.csv: name:item_name
- metadata/delivery_zones.csv: coordinates:approx_lat
- orders/website_orders/web_orders_2025_01.csv: name:customer_name
- orders/website_orders/web_orders_2025_02.csv: name:customer_name
- orders/website_orders/web_orders_2025_03.csv: name:customer_name
- orders/website_orders/web_orders_2025_03_final.csv: name:customer_name
- orders/website_orders/web_orders_2025_04.csv: name:customer_name
- orders/website_orders/web_orders_2025_05.csv: name:customer_name
- orders/website_orders/web_orders_2025_06.csv: name:customer_name
- orders/website_orders/web_orders_2025_07.csv: name:customer_name
- orders/website_orders/web_orders_2025_08.csv: name:customer_name
- orders/website_orders/web_orders_2025_09.csv: name:customer_name
- orders/website_orders/web_orders_2025_09_final.csv: name:customer_name
- orders/website_orders/web_orders_2025_10.csv: name:customer_name
- orders/website_orders/web_orders_2025_12.csv: name:customer_name
- orders/website_orders/web_orders_2026_01.csv: name:customer_name
- orders/website_orders/web_orders_2026_02.csv: name:customer_name
- orders/website_orders/web_orders_2026_03.csv: name:customer_name
- orders/website_orders/web_orders_2026_03_final.csv: name:customer_name
- orders/website_orders/web_orders_2026_04.csv: name:customer_name
- orders/website_orders/web_orders_2026_05.csv: name:customer_name
- orders/website_orders/web_orders_2026_06.csv: name:customer_name
- orders/whatsapp_orders/whatsapp_order_book_2025_01.csv: phone:phone
- orders/whatsapp_orders/whatsapp_order_book_2025_02.csv: phone:phone
- orders/whatsapp_orders/whatsapp_order_book_2025_03.csv: phone:phone
- orders/whatsapp_orders/whatsapp_order_book_2025_04.csv: phone:phone
- orders/whatsapp_orders/whatsapp_order_book_2025_05.csv: phone:phone
- orders/whatsapp_orders/whatsapp_order_book_2025_06.csv: phone:phone
- orders/whatsapp_orders/whatsapp_order_book_2025_07.csv: phone:phone
- orders/whatsapp_orders/whatsapp_order_book_2025_08.csv: phone:phone
- orders/whatsapp_orders/whatsapp_order_book_2025_09.csv: phone:phone
- orders/whatsapp_orders/whatsapp_order_book_2025_10.csv: phone:phone
- orders/whatsapp_orders/whatsapp_order_book_2025_11.csv: phone:phone
- orders/whatsapp_orders/whatsapp_order_book_2025_12.csv: phone:phone
- orders/whatsapp_orders/whatsapp_order_book_2026_01.csv: phone:phone
- orders/whatsapp_orders/whatsapp_order_book_2026_02.csv: phone:phone
- orders/whatsapp_orders/whatsapp_order_book_2026_03.csv: phone:phone
- orders/whatsapp_orders/whatsapp_order_book_2026_04.csv: phone:phone
- orders/whatsapp_orders/whatsapp_order_book_2026_05.csv: phone:phone
- orders/whatsapp_orders/whatsapp_order_book_2026_06.csv: phone:phone
- order_items/order_item_exports/order_items_2025_01.csv: name:item_name
- order_items/order_item_exports/order_items_2025_02.csv: name:item_name
- order_items/order_item_exports/order_items_2025_03.csv: name:item_name
- order_items/order_item_exports/order_items_2025_04.csv: name:item_name
- order_items/order_item_exports/order_items_2025_05.csv: name:item_name
- order_items/order_item_exports/order_items_2025_06.csv: name:item_name
- order_items/order_item_exports/order_items_2025_07.csv: name:item_name
- order_items/order_item_exports/order_items_2025_08.csv: name:item_name
- order_items/order_item_exports/order_items_2025_09.csv: name:item_name
- order_items/order_item_exports/order_items_2025_10.csv: name:item_name
- order_items/order_item_exports/order_items_2025_11.csv: name:item_name
- order_items/order_item_exports/order_items_2025_12.csv: name:item_name
- order_items/order_item_exports/order_items_2026_01.csv: name:item_name
- order_items/order_item_exports/order_items_2026_02.csv: name:item_name
- order_items/order_item_exports/order_items_2026_03.csv: name:item_name
- order_items/order_item_exports/order_items_2026_04.csv: name:item_name
- order_items/order_item_exports/order_items_2026_05.csv: name:item_name
- order_items/order_item_exports/order_items_2026_06.csv: name:item_name
- payments/paystack_records/paystack_transactions_2025_01.csv: email:customer_email
- payments/paystack_records/paystack_transactions_2025_02.csv: email:customer_email
- payments/paystack_records/paystack_transactions_2025_03.csv: email:customer_email
- payments/paystack_records/paystack_transactions_2025_04.csv: email:customer_email
- payments/paystack_records/paystack_transactions_2025_05.csv: email:customer_email
- payments/paystack_records/paystack_transactions_2025_06.csv: email:customer_email
- payments/paystack_records/paystack_transactions_2025_07.csv: email:customer_email
- payments/paystack_records/paystack_transactions_2025_08.csv: email:customer_email
- payments/paystack_records/paystack_transactions_2025_09.csv: email:customer_email
- payments/paystack_records/paystack_transactions_2025_10.csv: email:customer_email
- payments/paystack_records/paystack_transactions_2025_11.csv: email:customer_email
- payments/paystack_records/paystack_transactions_2025_12.csv: email:customer_email
- payments/paystack_records/paystack_transactions_2026_01.csv: email:customer_email
- payments/paystack_records/paystack_transactions_2026_02.csv: email:customer_email
- payments/paystack_records/paystack_transactions_2026_03.csv: email:customer_email
- payments/paystack_records/paystack_transactions_2026_04.csv: email:customer_email
- payments/paystack_records/paystack_transactions_2026_05.csv: email:customer_email
- payments/paystack_records/paystack_transactions_2026_06.csv: email:customer_email
- procurement/purchase_records/supplier_directory.csv: name:supplier_name
- riders/rider_profiles.csv: name:rider_name; phone:phone
- staff/employee_records/employee_master.csv: name:full_name; phone:phone

## CSV File Details

### customers/customer_exports/crm_export_2025_06.csv
- Rows: 2336
- Columns: 8
- Column names: cust_id, display_name, msisdn, email, primary_area, first_seen, orders_to_date, notes

### customers/customer_exports/crm_export_2025_12.csv
- Rows: 4915
- Columns: 8
- Column names: cust_id, display_name, msisdn, email, primary_area, first_seen, orders_to_date, notes

### customers/customer_exports/crm_export_2026_06.csv
- Rows: 7948
- Columns: 8
- Column names: cust_id, display_name, msisdn, email, primary_area, first_seen, orders_to_date, notes

### customers/customer_registration_logs/registrations_2025_01.csv
- Rows: 443
- Columns: 7
- Column names: customer_id, signup_time, name, phone, email, area, source_channel

### customers/customer_registration_logs/registrations_2025_02.csv
- Rows: 329
- Columns: 7
- Column names: customer_id, signup_time, name, phone, email, area, source_channel

### customers/customer_registration_logs/registrations_2025_03.csv
- Rows: 376
- Columns: 7
- Column names: customer_id, signup_time, name, phone, email, area, source_channel

### customers/customer_registration_logs/registrations_2025_04.csv
- Rows: 365
- Columns: 7
- Column names: customer_id, signup_time, name, phone, email, area, source_channel

### customers/customer_registration_logs/registrations_2025_05.csv
- Rows: 428
- Columns: 7
- Column names: customer_id, signup_time, name, phone, email, area, source_channel

### customers/customer_registration_logs/registrations_2025_06.csv
- Rows: 417
- Columns: 7
- Column names: customer_id, signup_time, name, phone, email, area, source_channel

### customers/customer_registration_logs/registrations_2025_07.csv
- Rows: 386
- Columns: 7
- Column names: customer_id, signup_time, name, phone, email, area, source_channel

### customers/customer_registration_logs/registrations_2025_08.csv
- Rows: 459
- Columns: 7
- Column names: customer_id, signup_time, name, phone, email, area, source_channel

### customers/customer_registration_logs/registrations_2025_09.csv
- Rows: 451
- Columns: 7
- Column names: customer_id, signup_time, name, phone, email, area, source_channel

### customers/customer_registration_logs/registrations_2025_10.csv
- Rows: 485
- Columns: 7
- Column names: customer_id, signup_time, name, phone, email, area, source_channel

### customers/customer_registration_logs/registrations_2025_11.csv
- Rows: 411
- Columns: 7
- Column names: customer_id, signup_time, name, phone, email, area, source_channel

### customers/customer_registration_logs/registrations_2025_12.csv
- Rows: 412
- Columns: 7
- Column names: customer_id, signup_time, name, phone, email, area, source_channel

### customers/customer_registration_logs/registrations_2026_01.csv
- Rows: 502
- Columns: 7
- Column names: customer_id, signup_time, name, phone, email, area, source_channel

### customers/customer_registration_logs/registrations_2026_02.csv
- Rows: 411
- Columns: 7
- Column names: customer_id, signup_time, name, phone, email, area, source_channel

### customers/customer_registration_logs/registrations_2026_03.csv
- Rows: 485
- Columns: 7
- Column names: customer_id, signup_time, name, phone, email, area, source_channel

### customers/customer_registration_logs/registrations_2026_04.csv
- Rows: 485
- Columns: 7
- Column names: customer_id, signup_time, name, phone, email, area, source_channel

### customers/customer_registration_logs/registrations_2026_05.csv
- Rows: 599
- Columns: 7
- Column names: customer_id, signup_time, name, phone, email, area, source_channel

