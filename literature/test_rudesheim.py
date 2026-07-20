import pdfplumber, re, os

d = r'C:\Users\sruedesh\work\tries\osp-qualification\literature'

# Test Rüdesheim caption detection
path = os.path.join(d, 'Rüdesheim et al. - 2025 - A Comprehensive CYP2D6 Drug-Drug-Gene Interaction Network for Application in Precision Dosing and Dr.pdf')

# Test various regex patterns against the actual text
PATTERNS = {
    'OLD_standalone': r'^(?:Supplementary\s+)?Table\s*S?\d+(?:\.\d+)*[\w]*\s*(?::|\.\s|\()',
    'MIDLINE_simpler': r'Table\s+S?\d+(?:\.\d+)*[\w]*\s*[:\.]',
}

with pdfplumber.open(path) as pdf:
    for pi in range(min(10, len(pdf.pages))):
        text = pdf.pages[pi].extract_text()
        if not text: continue
        for li, line in enumerate(text.split('\n')):
            s = line.strip()
            if 'Table 1' in s or 'Table 2' in s:
                print(f'P{pi+1} L{li+1}: [{s[:100]}]')
                for pname, pattern in PATTERNS.items():
                    m = re.search(pattern, s, re.IGNORECASE)
                    if m:
                        print(f'  {pname}: MATCH [{m.group(0)}]')
                    else:
                        print(f'  {pname}: NO MATCH')
                print()