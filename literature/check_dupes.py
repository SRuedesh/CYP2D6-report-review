#!/usr/bin/env python3
import os, csv
from collections import Counter

d = r'C:\Users\sruedesh\work\tries\osp-qualification\literature'
csv_dir = os.path.join(d, 'extracted_tables')

files = sorted(f for f in os.listdir(csv_dir) if f.endswith('.csv'))
print(f'Total CSVs: {len(files)}')

# Check duplication
table_ids = []
for f in files:
    path = os.path.join(csv_dir, f)
    with open(path) as fh:
        reader = csv.reader(fh)
        hdr = next(reader)
        rows = list(reader)
    tid = rows[0][0] if rows else '?'
    table_ids.append(tid)

# Count duplicates
tid_counts = Counter(table_ids)
duplicates = {k: v for k, v in tid_counts.items() if v > 1}
print(f'Total unique table IDs: {len(tid_counts)}')
print(f'Duplicate table IDs: {len(duplicates)}')
for tid, count in sorted(duplicates.items())[:10]:
    print(f'  {tid}: {count} files')