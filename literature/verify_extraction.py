#!/usr/bin/env python3
"""Verify extraction quality and coverage."""
import csv, os, re

d = r'C:\Users\sruedesh\work\tries\osp-qualification\literature'
csv_dir = os.path.join(d, 'extracted_tables')

# Check all CSVs
files = sorted(f for f in os.listdir(csv_dir) if f.endswith('.csv'))
print(f'Total CSVs: {len(files)}')
total_bytes = sum(os.path.getsize(os.path.join(csv_dir, f)) for f in files)
print(f'Total bytes: {total_bytes:,}')

# Format check
format_ok = 0
format_bad = 0
for f in files:
    path = os.path.join(csv_dir, f)
    with open(path, 'r', encoding='utf-8') as fh:
        reader = csv.reader(fh)
        hdr = next(reader)
        if hdr == ['table_id', 'title', 'pdf_page', 'line_number', 'text']:
            format_ok += 1
        else:
            format_bad += 1

print(f'Format OK: {format_ok}')
print(f'Format BAD: {format_bad}')

# Count by PDF
pdf_files = [f for f in os.listdir(d) if f.endswith('.pdf')]
csv_map = {}
for f in files:
    for pdf_name in pdf_files:
        safe = re.sub(r'[^a-zA-Z0-9]', '_', pdf_name)
        if f.lower().startswith(safe.lower()):
            if pdf_name not in csv_map:
                csv_map[pdf_name] = []
            csv_map[pdf_name].append(f)
            break

for pdf_name in sorted(csv_map):
    count = len(csv_map[pdf_name])
    print(f'  {pdf_name[:60]}: {count} CSVs')

# Spot-check key tables
print('\nSPOT-CHECKS:')
for name in [
    'cpt3604_sup_0001_supinfopdf_TableS1_TableS1_Clinicalstudydatausedfordesipraminemodeldevelopment.csv',
    'psp412981_sup_0001_supinfo01pdf_TableS4_TableS4_Clinicalstudydatausedforquinidinemodeldevelopment.csv',
    'pharmaceutics_12_01200_s001pdf_TableS221_TableS221Metoprololstudytable.csv',
]:
    path = os.path.join(csv_dir, name)
    if not os.path.exists(path):
        print(f'  MISSING: {name[:60]}')
        continue
    with open(path) as fh:
        reader = csv.reader(fh)
        hdr = next(reader)
        rows = list(reader)
    print(f'  OK: {len(rows)} data rows, size={os.path.getsize(path):,} bytes')
    if rows:
        for r in rows[:2]:
            print(f'    P{r[2]}: {r[4][:100]}')