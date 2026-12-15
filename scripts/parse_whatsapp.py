#!/usr/bin/env python3
"""
WhatsApp Order Parser for Phase 4 Remediation
Parses 18 WhatsApp order book CSV files with pipe-separated items.
"""

import os
import re
import csv
import json
import hashlib
import pandas as pd
from pathlib import Path
from datetime import datetime
from collections import defaultdict

RAW_ROOT = Path(r"C:\github\massive project\data\raw-redacted\FOODTECH_RAW_DATA\orders\whatsapp_orders")
STAGING_ROOT = Path(r"C:\github\massive project\data\staging\whatsapp_parsed")
REPORT_DIR = Path(r"C:\github\massive project\documentation")

STAGING_ROOT.mkdir(parents=True, exist_ok=True)
REPORT_DIR.mkdir(parents=True, exist_ok=True)

def parse_whatsapp_amount(val):
    """Parse monetary value from various formats."""
    if pd.isna(val) or val == '':
        return None
    val_str = str(val).strip()
    val_str = re.sub(r'[₦,NGN\s]', '', val_str, flags=re.IGNORECASE)
    val_str = val_str.replace('N', '').replace(' ', '')
    try:
        return float(val_str)
    except ValueError:
        return None

def parse_whatsapp_date(date_str, time_str):
    """Parse date and time strings to datetime."""
    if pd.isna(date_str) or pd.isna(time_str):
        return None
    try:
        # Date format: DD/MM/YYYY
        # Time format: HH:MMam/pm or HH:MM
        dt_str = f"{date_str.strip()} {time_str.strip()}"
        # Try different time formats
        for fmt in ['%d/%m/%Y %I:%M%p', '%d/%m/%Y %I:%M %p', '%d/%m/%Y %H:%M', '%d/%m/%Y %H:%M:%S']:
            try:
                return datetime.strptime(dt_str, fmt)
            except ValueError:
                continue
        return None
    except Exception:
        return None

def parse_items_column(items_str):
    """Parse pipe-separated items column: '1x Fried Rice & Chicken; 1x Jollof Rice'"""
    if pd.isna(items_str) or not items_str.strip():
        return []
    
    items = []
    # Split by semicolon first (item separator)
    parts = items_str.split(';')
    for part in parts:
        part = part.strip()
        if not part:
            continue
        # Pattern: "1x Fried Rice & Chicken" or "1x Item Name"
        match = re.match(r'^(\d+)x\s+(.+)$', part)
        if match:
            qty = int(match.group(1))
            item_name = match.group(2).strip()
            items.append({'qty': qty, 'item_name': item_name})
        else:
            # Try without quantity prefix
            items.append({'qty': 1, 'item_name': part})
    return items

def process_whatsapp_file(filepath):
    """Process a single WhatsApp CSV file."""
    filename = filepath.name
    print(f"Processing {filename}...")
    
    try:
        df = pd.read_csv(filepath, dtype=str, encoding='utf-8')
    except UnicodeDecodeError:
        df = pd.read_csv(filepath, dtype=str, encoding='latin-1')
    
    original_count = len(df)
    parsed_orders = []
    parsed_items = []
    failed_records = []
    
    for idx, row in df.iterrows():
        try:
            # Parse date/time
            dt = parse_whatsapp_date(row.get('date', ''), row.get('time', ''))
            
            # Parse amounts
            amount = parse_whatsapp_amount(row.get('amount', ''))
            delivery_fee = parse_whatsapp_amount(row.get('delivery', ''))
            
            # Parse items
            items = parse_items_column(row.get('items', ''))
            
            # Build order record
            order = {
                'source_file': f"orders/whatsapp_orders/{filepath.name}",
                'source_row': idx + 2,  # 1-indexed + header
                'order_date': dt.date() if dt else None,
                'order_time': dt.time() if dt else None,
                'order_datetime': dt,
                'customer_name': row.get('customer', '').strip() if pd.notna(row.get('customer')) else None,
                'phone': row.get('phone', '').strip() if pd.notna(row.get('phone')) else None,
                'area': row.get('area', '').strip() if pd.notna(row.get('area')) else None,
                'rider': row.get('rider', '').strip() if pd.notna(row.get('rider')) else None,
                'paid_status': row.get('paid?', '').strip().lower() if pd.notna(row.get('paid?')) else None,
                'remark': row.get('remark', '').strip() if pd.notna(row.get('remark')) else None,
                'total_amount': amount,
                'delivery_fee': delivery_fee,
                'items_json': json.dumps(items),
                'item_count': len(items),
                'total_qty': sum(item['qty'] for item in items),
            }
            parsed_orders.append(order)
            
            # Build item records
            for item_idx, item in enumerate(items):
                parsed_items.append({
                    'source_file': f"orders/whatsapp_orders/{filepath.name}",
                    'source_row': idx + 2,
                    'item_seq': item_idx + 1,
                    'item_name': item['item_name'],
                    'qty': item['qty'],
                })
                
        except Exception as e:
            failed_records.append({
                'source_file': filepath.name,
                'source_row': idx + 2,
                'error': str(e),
                'raw_data': row.to_dict()
            })
    
    return {
        'filename': filename,
        'original_count': original_count,
        'parsed_orders': parsed_orders,
        'parsed_items': parsed_items,
        'failed_records': failed_records,
        'success_count': len(parsed_orders),
        'failed_count': len(failed_records),
    }

def main():
    print("=" * 60)
    print("WHATSAPP ORDER PARSER - PHASE 4 REMEDIATION")
    print("=" * 60)
    
    # Find all WhatsApp files
    whatsapp_files = sorted(RAW_ROOT.glob('whatsapp_order_book_*.csv'))
    print(f"Found {len(whatsapp_files)} WhatsApp files")
    
    all_orders = []
    all_items = []
    all_failed = []
    file_stats = []
    
    for filepath in whatsapp_files:
        result = process_whatsapp_file(filepath)
        file_stats.append({
            'filename': result['filename'],
            'original_count': result['original_count'],
            'parsed_orders': result['success_count'],
            'failed_records': result['failed_count'],
            'parsed_items': len(result['parsed_items']),
        })
        all_orders.extend(result['parsed_orders'])
        all_items.extend(result['parsed_items'])
        all_failed.extend(result['failed_records'])
        print(f"  {result['filename']}: {result['success_count']} orders, {result['failed_count']} failed, {len(result['parsed_items'])} items")
    
    # Convert to DataFrames
    orders_df = pd.DataFrame(all_orders)
    items_df = pd.DataFrame(all_items)
    failed_df = pd.DataFrame(all_failed) if all_failed else pd.DataFrame()
    
    print(f"\nTotal: {len(orders_df)} orders, {len(items_df)} items, {len(failed_df)} failed")
    
    # Save parsed orders
    orders_output = STAGING_ROOT / 'whatsapp_parsed_orders.csv'
    orders_df.to_csv(orders_output, index=False, encoding='utf-8')
    print(f"Saved orders to {orders_output}")
    
    # Save parsed items
    items_output = STAGING_ROOT / 'whatsapp_parsed_items.csv'
    items_df.to_csv(items_output, index=False, encoding='utf-8')
    print(f"Saved items to {items_output}")
    
    # Save failed records
    if len(failed_df) > 0:
        failed_output = STAGING_ROOT / 'whatsapp_parsing_failures.csv'
        failed_df.to_csv(failed_output, index=False, encoding='utf-8')
        print(f"Saved failures to {failed_output}")
    
    # Save file stats
    stats_df = pd.DataFrame(file_stats)
    stats_output = STAGING_ROOT / 'whatsapp_file_stats.csv'
    stats_df.to_csv(stats_output, index=False, encoding='utf-8')
    print(f"Saved stats to {stats_output}")
    
    # Generate reconciliation report
    report = REPORT_DIR / 'whatsapp-ingestion-and-reconciliation-report.md'
    with open(report, 'w', encoding='utf-8') as f:
        f.write("# WhatsApp Ingestion and Reconciliation Report\n\n")
        f.write(f"Generated: {datetime.now().isoformat()}\n\n")
        f.write(f"## Summary\n\n")
        f.write(f"- Total WhatsApp files processed: {len(whatsapp_files)}\n")
        f.write(f"- Total source records: {sum(s['original_count'] for s in file_stats):,}\n")
        f.write(f"- Successfully parsed orders: {len(orders_df):,}\n")
        f.write(f"- Parsed order items: {len(items_df):,}\n")
        f.write(f"- Failed records: {len(failed_df):,}\n\n")
        
        f.write("## File Statistics\n\n")
        f.write("| File | Source Records | Parsed Orders | Failed | Items |\n")
        f.write("|------|----------------|---------------|--------|-------|\n")
        for s in file_stats:
            f.write(f"| {s['filename']} | {s['original_count']:,} | {s['parsed_orders']:,} | {s['failed_records']:,} | {s['parsed_items']:,} |\n")
        
        f.write("\n## Parsing Logic\n\n")
        f.write("- Date/time parsed from `date` (DD/MM/YYYY) and `time` (HH:MMam/pm) columns\n")
        f.write("- Amounts parsed from `amount` and `delivery` columns (NGN)\n")
        f.write("- Items parsed from `items` column: semicolon-separated, format `Nx Item Name`\n")
        f.write("- Phone numbers preserved (already redacted in source)\n")
        f.write("- Customer names preserved (already pseudonymized in source)\n")
        f.write("- Riders preserved (already pseudonymized in source)\n\n")
        
        f.write("## Failed Records\n\n")
        if len(failed_df) > 0:
            f.write(f"Total failed: {len(failed_df):,}\n\n")
            for _, row in failed_df.head(20).iterrows():
                f.write(f"- {row['source_file']} row {row['source_row']}: {row['error']}\n")
        else:
            f.write("No failed records.\n")
        
        f.write("\n## Data Quality Notes\n\n")
        f.write("- Some records have missing phone numbers (empty in source)\n")
        f.write("- Some records have missing customer names\n")
        f.write("- Items column uses semicolon as separator, format: `Nx Item Name; Nx Another Item`\n")
        f.write("- Amounts in various formats (e.g., 6550, 6,550, NGN 6,550.00)\n")
        f.write("- Dates in DD/MM/YYYY format, times in HH:MMam/pm format\n")
    
    print(f"\nReport saved to {report}")

if __name__ == '__main__':
    main()