import pdfplumber, re, os, csv
from collections import defaultdict

# Use current working directory
d = os.getcwd()
csv_dir = os.path.join(d, 'extracted_tables')

# 1. Find ALL table references in each PDF
pdf_refs = {}
for pdf_name in sorted(f for f in os.listdir(d) if f.endswith('.pdf')):
    path = os.path.join(d, pdf_name)
    refs = []
    with pdfplumber.open(path) as pdf:
        for pi, page in enumerate(pdf.pages):
            text = page.extract_text()
            if not text:
                continue
            for li, line in enumerate(text.split('\n')):
                s = line.strip()
                for m in re.finditer(r'(Table\s+S?\d+(?:\.\d+)*\w*)', s, re.IGNORECASE):
                    refs.append({
                        'page': pi+1, 'line': li+1,
                        'text': s, 'start': m.start(),
                        'table_id': m.group(1).strip().upper()
                    })
    pdf_refs[pdf_name] = refs

# 2. Map extracted CSVs to source PDFs
csv_map = defaultdict(list)
for f in sorted(os.listdir(csv_dir)):
    if not f.endswith('.csv'):
        continue
    with open(os.path.join(csv_dir, f), 'r', encoding='utf-8') as fh:
        reader = csv.reader(fh)
        next(reader)
        rows = list(reader)
    table_id = rows[0][0] if rows else '?'
    for pdf_name in pdf_refs:
        safe = re.sub(r'[^a-zA-Z0-9]', '_', pdf_name)
        if f.lower().startswith(safe.lower()):
            csv_map[pdf_name].append((f, table_id, len(rows)))
            break
    else:
        csv_map['unmatched'].append((f, table_id, len(rows)))

# 3. Coverage analysis
print('COVERAGE ANALYSIS')
print('=' * 90)

for pdf_name in sorted(pdf_refs):
    refs = pdf_refs[pdf_name]
    ext = csv_map.get(pdf_name, [])
    exp_ids = set(r['table_id'] for r in refs)
    ext_ids = set(e[1].upper() for e in ext)
    missing = exp_ids - ext_ids
    extra = ext_ids - exp_ids
    status = 'OK' if not missing and not extra else ('PARTIAL' if missing else 'EXTRA')
    print(f'\n{status} | {pdf_name[:70]}')
    print(f'  Expected: {len(exp_ids)} unique table IDs -> {sorted(exp_ids)[:10]}')
    print(f'  Extracted: {len(ext_ids)} table IDs in {len(ext)} CSVs -> {sorted(ext_ids)[:10]}')
    if missing:
        print(f'  *** MISSING: {sorted(missing)}')
    if extra:
        print(f'  *** EXTRA: {sorted(extra)}')

# 4. Rüdesheim detailed
print('\n\nRÜDESHEIM 2025 - DETAILED:')
rudesheim_name = [k for k in pdf_refs if 'Rüdesheim' in k][0]
print(f'PDF: {rudesheim_name}')
for r in pdf_refs[rudesheim_name]:
    line = r['text']
    before = line[:r['start']].strip()
    if 'TABLE 1' in r['table_id'] or 'TABLE 2' in r['table_id']:
        standalone = before == ''
        print(f'  {"STANDALONE" if standalone else "MID-LINE"} P{r["page"]} L{r["line"]}: [{line[:120]}]')
        print(f'    before="[{before}]" after="{line[r["start"]+len(r["table_id"]):][:50]}"')

# 5. Check for false positives in extraction
print('\n\nFALSE POSITIVE CHECK:')
for pdf_name in sorted(csv_map):
    ext = csv_map.get(pdf_name, [])
    for f, tid, nr in ext:
        with open(os.path.join(csv_dir, f), 'r', encoding='utf-8') as fh:
            reader = csv.reader(fh)
            next(reader)
            rows = list(reader)
        if rows:
            first_text = rows[0][4] if len(rows[0]) > 4 else ''
            if first_text.lower().startswith('figure') or first_text.lower().startswith('supplementary material'):
                print(f'  POSSIBLE FP: {f[:60]}')
                print(f'    Table ID: {tid}')
                print(f'    First: [{first_text[:100]}]')