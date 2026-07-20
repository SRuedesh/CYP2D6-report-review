import csv, os, re

d = r'C:\Users\sruedesh\work\tries\osp-qualification\literature'
csv_dir = os.path.join(d, 'extracted_tables')

files = sorted(f for f in os.listdir(csv_dir) if f.endswith('.csv'))
print(f'Total CSVs: {len(files)}')

# Count per PDF using the same naming convention as extract_tables.py
def safe_filename(name):
    safe = re.sub(r'[\x00-\x1f\x7f]', '', name)
    safe = safe.replace('\u2020', 'dagger')
    safe = safe.replace('\u2021', 'ddagger')
    safe = safe.replace('\u2013', '-')
    safe = safe.replace('\u2014', '--')
    safe = safe.replace('\u2018', "'")
    safe = safe.replace('\u2019', "'")
    safe = safe.replace('\u201c', '"')
    safe = safe.replace('\u201d', '"')
    safe = safe.replace(' ', '_')
    safe = re.sub(r'[^a-zA-Z0-9_\-.]', '_', safe)
    safe = re.sub(r'[-_]+', '_', safe)
    safe = re.sub(r'\.$', '', safe)
    return safe

pdf_files = [f for f in os.listdir(d) if f.endswith('.pdf')]
csv_map = {}
for f in files:
    matched = False
    for pdf_name in pdf_files:
        safe = safe_filename(pdf_name)
        # CSV format: safepdfname_TableX_TableX.csv or safepdfname_TableX_TableX_2.csv
        if f.startswith(safe + '_'):
            if pdf_name not in csv_map:
                csv_map[pdf_name] = []
            csv_map[pdf_name].append(f)
            matched = True
            break
    if not matched:
        if 'unmatched' not in csv_map:
            csv_map['unmatched'] = []
        csv_map['unmatched'].append(f)

print('\nPer-PDF breakdown:')
for pdf_name in sorted(csv_map):
    count = len(csv_map[pdf_name])
    total_size = sum(os.path.getsize(os.path.join(csv_dir, f)) for f in csv_map[pdf_name])
    print(f'  {pdf_name[:60]}: {count} CSVs, {total_size:,} bytes')

# Check Rüdesheim specifically
print('\n\nRÜDESHEIM CHECK:')
rudesheim_files = [f for f in csv_map.get('Rüdesheim et al. - 2025 - A Comprehensive CYP2D6 Drug-Drug-Gene Interaction Network for Application in Precision Dosing and Dr.pdf', [])]
print(f'  Found: {len(rudesheim_files)} CSVs')
for f in rudesheim_files:
    path = os.path.join(csv_dir, f)
    with open(path) as fh:
        reader = csv.reader(fh)
        hdr = next(reader)
        rows = list(reader)
    tid = rows[0][0] if rows else '?'
    print(f'  {tid}: {len(rows)} rows')
    if rows:
        first = rows[0][4] if len(rows[0]) > 4 else ''
        print(f'    first=[{first[:80]}]')
        if len(rows) > 1:
            print(f'    last=[{rows[-1][4][:80]}]')

# Check Feick (CPT) paper
print('\n\nFEICK (CPT) CHECK:')
feick_files = [f for f in csv_map.get('CPT Pharmacom Syst Pharma - 2023 - Feick - Physiologically-based pharmacokinetic modeling of quinidine to establish a.pdf', [])]
print(f'  Found: {len(feick_files)} CSVs')
for f in feick_files:
    path = os.path.join(csv_dir, f)
    with open(path) as fh:
        reader = csv.reader(fh)
        hdr = next(reader)
        rows = list(reader)
    tid = rows[0][0] if rows else '?'
    print(f'  {tid}: {len(rows)} rows')