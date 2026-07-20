#!/usr/bin/env python3
"""Final verification of extraction output."""
import csv, os, re
from collections import Counter

d = r'C:\Users\sruedesh\work\tries\osp-qualification\literature'
csv_dir = os.path.join(d, 'extracted_tables')

files = sorted(f for f in os.listdir(csv_dir) if f.endswith('.csv'))
print(f'Total CSV files: {len(files)}')
total_bytes = sum(os.path.getsize(os.path.join(csv_dir, f)) for f in files)
print(f'Total size: {total_bytes:,} bytes')

# Check format consistency
format_ok = 0
format_bad = 0
all_headers = set()
for f in files:
    with open(os.path.join(csv_dir, f)) as fh:
        reader = csv.reader(fh)
        hdr = next(reader)
        all_headers.add(tuple(hdr))
        if hdr == ['table_id', 'title', 'pdf_page', 'line_number', 'text']:
            format_ok += 1
        else:
            format_bad += 1
            print(f'  BAD HEADER: {f}: {hdr}')

print(f'\nFormat OK: {format_ok}')
print(f'Format BAD: {format_bad}')
print(f'Headers seen: {all_headers}')

# Check all unique table IDs
table_ids = []
for f in files:
    with open(os.path.join(csv_dir, f)) as fh:
        reader = csv.reader(fh)
        hdr = next(reader)
        rows = list(reader)
    tid = rows[0][0] if rows else '?'
    table_ids.append(tid)

tid_counts = Counter(table_ids)
print(f'\nTotal data rows across all CSVs: {sum(len(rows) for f in files for rows in [list(csv.reader(open(os.path.join(csv_dir, f))))])}')

# Count duplicates
duplicates = {k: v for k, v in tid_counts.items() if v > 1}
print(f'Unique table IDs: {len(tid_counts)}')
print(f'Duplicate table IDs: {len(duplicates)}')
if duplicates:
    print('Top duplicates:')
    for tid, count in sorted(duplicates.items(), key=lambda x: -x[1])[:5]:
        print(f'  {tid}: {count} files')

# Per-PDF breakdown
def make_pdf_prefix(f):
    parts = f.split('_')
    for i, p in enumerate(parts):
        if re.match(r'Table', p, re.IGNORECASE):
            return '_'.join(parts[:i])
    return f

pdf_map = {}
for f in files:
    prefix = make_pdf_prefix(f)
    if prefix not in pdf_map:
        pdf_map[prefix] = []
    pdf_map[prefix].append(f)

print(f'\nPer-PDF breakdown:')
for prefix in sorted(pdf_map):
    count = len(pdf_map[prefix])
    size = sum(os.path.getsize(os.path.join(csv_dir, f)) for f in pdf_map[prefix])
    print(f'  {prefix[:60]:60s}: {count:3d} files, {size:>8,} bytes')

# Spot-check key tables
print(f'\n=== SPOT-CHECKS ===')

checks = [
    ('R_Dr_Table1_Table_1_of_geometric_mean_fold_errors_GMFEs_for_Table_2_Summary_of_geometric_mean_fold_errors_GMFEs_for.csv', 'Rüdesheim Table 1 (GMFE data)'),
    ('R_Dr_Table2_Table_2_32_distinct_drug_combinations_involving_23_different_compound.csv', 'Rüdesheim Table 2'),
    ('CPT_a_TableS1_Table_S1.csv', 'Feick Table S1'),
    ('CPT_a_TableS10_Table_S10_results_of_the_local_Population_predictions_of_victim_plasma_concentration-.csv', 'Feick Table S10'),
]

for fname, desc in checks:
    path = os.path.join(csv_dir, fname)
    if not os.path.exists(path):
        print(f'  MISSING: {fname}')
        continue
    with open(path) as fh:
        reader = csv.reader(fh)
        hdr = next(reader)
        rows = list(reader)
    print(f'  {desc}:')
    print(f'    {len(rows)} data rows, {os.path.getsize(path):,} bytes')
    if rows:
        print(f'    table_id={rows[0][0]}')
        print(f'    first=[{rows[0][4][:80]}]')
        if len(rows) > 1:
            print(f'    second=[{rows[1][4][:80]}]')
    print()