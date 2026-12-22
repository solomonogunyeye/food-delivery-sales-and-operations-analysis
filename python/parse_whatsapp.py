#!/usr/bin/env python3
"""
WhatsApp Order Parser for Phase 4 Remediation
Parses WhatsApp order book CSV files with pipe-separated items.
"""

import os
import re
import csv
import json
import pandas as pd
from pathlib import Path
from datetime import datetime
from collections import defaultdict

RAW_ROOT = Path("data/raw/whatsapp_orders")
STAGING_ROOT = Path("data/staging/whatsapp_parsed")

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
        dt_str = f"{date_str.strip()} {time_str.strip()}"
        for fmt in ['%d/%m/%Y %I:%M%p', '%d/%m/%Y %I:%M %p', '%d/%m/%Y %H:%M', '%d/%m/%Y %H:%M:%S']:
            try:
                return datetime.strptime(dt_str, fmt)
            except ValueError:
                continue
        return None
    except Exception:
        return None

def parse_items_column(items_str):
    """Parse pipe-separated items column."""
    if pd.isna(items_str) or not items_str.strip():
        return []
    items = []
    parts = items_str.split(';')
    for part in parts:
        part = part.strip()
        if not part:
            continue
        match = re.match(r'^(\d+)x\s+(.+)$', part)
        if match:
            qty = int(match.group(1))
            item_name = match.group(2).strip()
            items.append({'qty': qty, 'item_name': item_name})
        else:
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
            dt = parse_whatsapp_date(row.get('date', ''), row.get('time', ''))
            amount = parse_whatsapp_amount(row.get('amount', ''))
            delivery_fee = parse_whatsapp_amount(row.get('delivery', ''))
            items = parse_items_column(row.get('items', ''))
            order = {
                'source_file': f"orders/whatsapp_orders/{filepath.name}",
                'source_row': idx + 2,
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
    orders_df = pd.DataFrame(all_orders)
    items_df = pd.DataFrame(all_items)
    failed_df = pd.DataFrame(all_failed) if all_failed else pd.DataFrame()
    print(f"\nTotal: {len(orders_df)} orders, {len(items_df)} items, {len(failed_df)} failed")
    STAGING_ROOT.mkdir(parents=True, exist_ok=True)
    orders_output = STAGING_ROOT / 'whatsapp_parsed_orders.csv'
    orders_df.to_csv(orders_output, index=False, encoding='utf-8')
    print(f"Saved orders to {orders_output}")
    items_output = STAGING_ROOT / 'whatsapp_parsed_items.csv'
    items_df.to_csv(items_output, index=False, encoding='utf-8')
    print(f"Saved items to {items_output}")
    if len(failed_df) > 0:
        failed_output = STAGING_ROOT / 'whatsapp_parsing_failures.csv'
        failed_df.to_csv(failed_output, index=False, encoding='utf-8')
        print(f"Saved failures to {failed_output}")
    stats_df = pd.DataFrame(file_stats)
    stats_output = STAGING_ROOT / 'whatsapp_file_stats.csv'
    stats_df.to_csv(stats_output, index=False, encoding='utf-8')
    print(f"Saved stats to {stats_output}")

if __name__ == '__main__':
    main()
