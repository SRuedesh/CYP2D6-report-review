#!/usr/bin/env python3
"""Verify extraction quality."""
import csv, os, re

d = r'C:\Users\sruedesh\work\tries\osp-qualification\literature'
csv_dir = os.path.join(d, 'extracted_tables')
base_dir = os.path.join(d, 'literature')

# 1. Check format consistency
files = sorted(f for f in os.listdir(csv_dir) if f.endswith('.csv'))
print(f'Total CSV files: {len(files)}')
print(f'Total size: {sum(os.path.getsize(os.path.join(csv_dir, f)) for f in files):,} bytes')

# Check all headers
format_ok = 0
format_bad = 0
for f in files:
    with open(os.path.join(csv_dir, f)) as fh:
        reader = csv.reader(fh)
        hdr = next(reader)
        if hdr == ['table_id', 'title', 'pdf_page', 'line_number', 'text']:
            format_ok += 1
        else:
            format_bad += 1
            print(f'  BAD HEADER: {f}: {hdr}')

print(f'Format OK: {format_ok}')
print(f'Format BAD: {format_bad}')

# 2. Check Rüdesheim tables
print('\n=== RÜDESHEIM ===')
rudesheim = [f for f in files if f.startswith('R_')]
print(f'Files: {len(rudesheim)}')
for f in rudesheim:
    path = os.path.join(csv_dir, f)
    with open(path) as fh:
        reader = csv.reader(fh)
        hdr = next(reader)
        rows = list(reader)
    print(f'  {f}')
    print(f'    table_id: {rows[0][0]}')
    print(f'    rows: {len(rows)}')
    if rows:
        print(f'    first: [{rows[0][4][:80]}]')
        if len(rows) > 1:
            print(f'    second: [{rows[1][4][:80]}]')
    print()

# 3. Check Feick tables
print('=== FEICK (CPT) ===')
feick = [f for f in files if f.startswith('CPT_')]
print(f'Files: {len(feick)}')
for f in feick:
    path = os.path.join(csv_dir, f)
    with open(path) as fh:
        reader = csv.reader(fh)
        hdr = next(reader)
        rows = list(reader)
    print(f'  {f}')
    print(f'    table_id: {rows[0][0]}')
    print(f'    rows: {len(rows)}')
    if rows:
        print(f'    first: [{rows[0][4][:80]}]')
    print()

# 4. Check the two skipped PDFs
print('=== SKIPPED PDFS ===')
skip_pdfs = [
    'pharmaceutics-2148764-supplementary.pdf',
    'psp412981-sup-0001-supinfo01.pdf',
]
for pdf_name in skip_pdfs:
    path = os.path.join(base_dir, pdf_name)
    print(f'\n--- {pdf_name} ---')
    try:
        import pdfplumber
        with pdfplumber.open(path) as pdf:
            print(f'  Pages: {len(pdf.pages)}')
            # Check for table references
            table_refs = 0
            for pi in range(min(20, len(pdf.pages))):
                text = pdf.pages[pi].extract_text()
                if not text: continue
                for line in text.split('\n'):
                    s = line.strip()
                    if re.search(r'Table\s+S?\d+', s, re.IGNORECASE):
                        table_refs += 1
                        print(f'  P{pi+1}: [{s[:100]}]')
            print(f'  Total Table refs: {table_refs}')
    except Exception as e:
        print(f'  ERROR: {e}')