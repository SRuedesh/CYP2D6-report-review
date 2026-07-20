import pdfplumber, re, os, csv
from collections import defaultdict

d = os.getcwd()
csv_dir = os.path.join(d, 'extracted_tables')

# 1. Find all table IDs in each PDF (all pages)
pdf_refs = {}
for pdf_name in sorted(f for f in os.listdir(d) if f.endswith('.pdf')):
    path = os.path.join(d, pdf_name)
    refs = set()
    with pdfplumber.open(path) as pdf:
        for page in pdf.pages:
            text = page.extract_text()
            if not text: continue
            for line in text.split('\n'):
                s = line.strip()
                for m in re.finditer(r'(Table\s+S?\d+(?:\.\d+)*\w*)', s, re.IGNORECASE):
                    refs.add(m.group(1).strip().upper())
    pdf_refs[pdf_name] = refs

# 2. Map extracted CSVs to source PDFs
csv_map = defaultdict(list)
for f in sorted(os.listdir(csv_dir)):
    if not f.endswith('.csv'): continue
    with open(os.path.join(csv_dir, f), 'r', encoding='utf-8') as fh:
        reader = csv.reader(fh)
        next(reader)
        rows = list(reader)
    table_id = rows[0][0] if rows else '?'
    matched = False
    for pdf_name in pdf_refs:
        safe = re.sub(r'[^a-zA-Z0-9]', '_', pdf_name)
        if f.lower().startswith(safe.lower()):
            csv_map[pdf_name].append((f, table_id, len(rows)))
            matched = True
            break
    if not matched:
        csv_map['unmatched'].append((f, table_id))

# 3. Coverage analysis
print('COVERAGE ANALYSIS')
print('=' * 90)

for pdf_name in sorted(pdf_refs):
    refs = pdf_refs[pdf_name]
    ext_files = csv_map.get(pdf_name, [])
    ext_ids = set(e[1].upper() for e in ext_files)
    missing = refs - ext_ids
    extra = ext_ids - refs
    status = 'OK' if not missing else ('EXTRA_ONLY' if not refs else 'PARTIAL')
    print(f'\n{status} | {pdf_name[:65]}')
    print(f'  Expected: {len(refs)} unique table IDs')
    print(f'  Extracted: {len(ext_ids)} in {len(ext_files)} CSVs')
    print(f'  Matched: {len(refs)-len(missing)}/{len(refs)}')
    if missing:
        print(f'  *** MISSING: {sorted(missing)}')
    if extra:
        print(f'  *** EXTRA (not in PDF): {sorted(extra)[:5]}')