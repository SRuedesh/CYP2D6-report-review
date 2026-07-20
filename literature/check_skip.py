#!/usr/bin/env python3
import pdfplumber, re, os

d = r'C:\Users\sruedesh\work\tries\osp-qualification\literature'

skip_pdfs = [
    'pharmaceutics-2148764-supplementary.pdf',
    'psp412981-sup-0001-supinfo01.pdf',
]

for pdf_name in skip_pdfs:
    path = os.path.join(d, pdf_name)
    print(f'\n=== {pdf_name} ===')
    with pdfplumber.open(path) as pdf:
        print(f'  Pages: {len(pdf.pages)}')
        # Check for "Table" (any case)
        table_count = 0
        for pi in range(min(10, len(pdf.pages))):
            text = pdf.pages[pi].extract_text()
            if not text:
                continue
            for line in text.split('\n'):
                s = line.strip()
                if re.search(r'Table', s, re.IGNORECASE):
                    table_count += 1
                    print(f'  P{pi+1}: [{s[:120]}]')
        print(f'  Lines with "Table": {table_count}')
        
        # Also check for "T1", "T2" etc
        for pi in range(min(10, len(pdf.pages))):
            text = pdf.pages[pi].extract_text()
            if not text:
                continue
            for line in text.split('\n'):
                s = line.strip()
                if re.search(r'\bT\d', s):
                    print(f'  P{pi+1} (T\d): [{s[:120]}]')
        
        # Check page 1 content
        text = pdf.pages[0].extract_text()
        if text:
            print(f'\n  First 500 chars of page 1:')
            print(f'  {text[:500]}')