import pdfplumber, re, os, csv
from collections import defaultdict

d = os.getcwd()
csv_dir = os.path.join(d, 'extracted_tables')

target_pdfs = [
    'Rüdesheim et al. - 2025 - A Comprehensive CYP2D6 Drug-Drug-Gene Interaction Network for Application in Precision Dosing and Dr.pdf',
    'CPT Pharmacom Syst Pharma - 2023 - Feick - Physiologically-based pharmacokinetic modeling of quinidine to establish a.pdf',
]

for pdf_name in target_pdfs:
    sep = '=' * 80
    path = os.path.join(d, pdf_name)
    print('\n')
    print(sep)
    print(pdf_name[:70])
    print(sep)
    
    refs = set()
    with pdfplumber.open(path) as pdf:
        for page in pdf.pages:
            text = page.extract_text()
            if not text: continue
            for line in text.split('\n'):
                s = line.strip()
                for m in re.finditer(r'(Table\s+S?\d+(?:\.\d+)*\w*)', s, re.IGNORECASE):
                    refs.add(m.group(1).strip().upper())
    
    print('Expected table IDs: ' + str(sorted(refs)))
    
    safe = re.sub(r'[^a-zA-Z0-9]', '_', pdf_name)
    ext_files = [f for f in os.listdir(csv_dir) if f.lower().startswith(safe.lower())]
    ext_ids = set()
    for f in ext_files:
        with open(os.path.join(csv_dir, f), 'r', encoding='utf-8') as fh:
            reader = csv.reader(fh)
            next(reader)
            rows = list(reader)
        ext_ids.add(rows[0][0].upper() if rows else '?')
    
    print('Extracted table IDs: ' + str(sorted(ext_ids)) + ' (' + str(len(ext_files)) + ' files)')
    
    missing = refs - ext_ids
    extra = ext_ids - refs
    
    if missing:
        print('MISSING: ' + str(sorted(missing)))
        print('')
        print('  Mid-line caption check:')
        with pdfplumber.open(path) as pdf:
            for pi, page in enumerate(pdf.pages):
                text = page.extract_text()
                if not text: continue
                for li, line in enumerate(text.split('\n')):
                    s = line.strip()
                    for m in re.finditer(r'(Table\s+S?\d+(?:\.\d+)*\w*)', s, re.IGNORECASE):
                        tid = m.group(1).strip().upper()
                        if tid in missing:
                            before = s[:m.start()].strip()
                            standalone = before == ''
                            print('    P' + str(pi+1) + ' L' + str(li+1) + ' standalone=' + str(standalone) + ' before_len=' + str(len(before)) + ' [' + s[:100] + ']')
    
    if extra:
        print('EXTRA (false positives?): ' + str(sorted(extra)))
        for f in ext_files:
            with open(os.path.join(csv_dir, f), 'r', encoding='utf-8') as fh:
                reader = csv.reader(fh)
                next(reader)
                rows = list(reader)
            if rows:
                first = rows[0][4] if len(rows[0]) > 4 else ''
                if any(e.upper() in f for e in extra):
                    print('    ' + f[:60] + ': first_row=[' + first[:100] + ']')