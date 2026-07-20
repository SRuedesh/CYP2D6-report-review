import pdfplumber, re

# Check ALL pages of cpt3604-sup-0001-supinfo.pdf
path = 'cpt3604-sup-0001-supinfo.pdf'
with pdfplumber.open(path) as pdf:
    total_refs = 0
    standalone_count = 0
    midline_count = 0
    for pi in range(len(pdf.pages)):
        text = pdf.pages[pi].extract_text()
        if not text: continue
        for li, line in enumerate(text.split('\n')):
            s = line.strip()
            # Old regex: requires start of line
            old_match = re.match(r'^(?:Supplementary\s+)?Table\s*S?\d+(?:\.\d+)*[\w]*\s*(?::|\.\(|\()', s, re.IGNORECASE)
            # New approach: find any table ref
            new_match = re.search(r'(Table\s+S?\d+(?:\.\d+)*\w*)', s, re.IGNORECASE)
            
            if new_match:
                total_refs += 1
                before = s[:new_match.start()].strip()
                if before == '':
                    standalone_count += 1
                    midline_count += 0
                else:
                    midline_count += 1
                    standalone_count += 0
                
                is_old_match = bool(old_match)
                print(f'P{pi+1} L{li+1} old_match={is_old_match} standalone={before==""} [{s[:120]}]')
    print(f'\nTotal refs: {total_refs}, Standalone: {standalone_count}, Midline: {midline_count}')