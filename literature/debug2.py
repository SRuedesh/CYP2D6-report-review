import pdfplumber, re

# Check ALL pages of cpt3604-sup-0001-supinfo.pdf for table references
path = 'cpt3604-sup-0001-supinfo.pdf'
with pdfplumber.open(path) as pdf:
    total_refs = 0
    for pi in range(len(pdf.pages)):
        text = pdf.pages[pi].extract_text()
        if not text: continue
        for li, line in enumerate(text.split('\n')):
            s = line.strip()
            refs = re.findall(r'(?:table|figure)\s+S?\d+(?:\.\d+)*', s, re.IGNORECASE)
            if len(refs) >= 1:
                total_refs += 1
                caption_match = re.search(r'(Table\s+S?\d+(?:\.\d+)*\w*)', s, re.IGNORECASE)
                if caption_match:
                    tid = caption_match.group(1)
                    before = s[:caption_match.start()].strip()
                    standalone = before == ''
                    print(f'P{pi+1} L{li+1} standalone={standalone} [{tid}] [{s[:120]}]')
    print(f'\nTotal table refs: {total_refs}')