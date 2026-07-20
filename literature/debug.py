import pdfplumber, re

path = 'cpt3604-sup-0001-supinfo.pdf'
with pdfplumber.open(path) as pdf:
    for pi in range(min(10, len(pdf.pages))):
        text = pdf.pages[pi].extract_text()
        if not text: continue
        for li, line in enumerate(text.split('\n')):
            s = line.strip()
            refs = re.findall(r'(?:table|figure)\s+S?\d+(?:\.\d+)*', s, re.IGNORECASE)
            if len(refs) >= 1:
                caption_match = re.search(r'(Table\s+S?\d+(?:\.\d+)*\w*)', s, re.IGNORECASE)
                if caption_match:
                    print(f'P{pi+1} L{li+1}: [{s[:100]}]')
                    print(f'  refs: {refs}')
                    print(f'  caption_match: {caption_match.group(1)}')