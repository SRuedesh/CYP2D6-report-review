import csv, os, re

d = r'C:\Users\sruedesh\work\tries\osp-qualification\literature'
csv_dir = os.path.join(d, 'extracted_tables')

# Group CSVs by (pdf_prefix, table_id)
pdf_prefixes = {}
for f in sorted(os.listdir(csv_dir)):
    if not f.endswith('.csv'):
        continue
    # Extract table_id from filename: PREFIX_TableX_title.csv
    m = re.match(r'^(.+?_)(Table\S+?)_', f, re.IGNORECASE)
    if m:
        prefix = m.group(1)
        tid = m.group(2)
        key = (prefix, tid)
        if key not in pdf_prefixes:
            pdf_prefixes[key] = []
        pdf_prefixes[key].append(f)
    else:
        print(f'Could not parse: {f}')

# Find groups with multiple files
multi = {k: v for k, v in pdf_prefixes.items() if len(v) > 1}
print(f'Total unique (prefix, table_id): {len(pdf_prefixes)}')
print(f'Multi-page tables: {len(multi)}')

for key, files in sorted(multi.items())[:3]:
    prefix, tid = key
    print(f'\n{prefix}{tid} ({len(files)} files):')
    total_rows = 0
    for f in files:
        path = os.path.join(csv_dir, f)
        with open(path) as fh:
            reader = csv.reader(fh)
            hdr = next(reader)
            rows = list(reader)
        total_rows += len(rows)
        print(f'  {f}: {len(rows)} data rows')
        if rows:
            print(f'    first=[{rows[0][4][:80]}]')
            print(f'    last=[{rows[-1][4][:80]}]')
    print(f'  TOTAL rows if merged: {total_rows}')