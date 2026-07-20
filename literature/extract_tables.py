#!/usr/bin/env python3
"""Extract all captioned tables from the literature PDFs. Lossless text extraction."""
import pdfplumber, os, re, csv

TABLE_REF = re.compile(r'(Table\s*S?\d+(?:\.\d+)*\s*\w*)', re.IGNORECASE)
TOC_ENTRY = re.compile(r'^S\d+\.\d+\s+[A-Z]', re.IGNORECASE)

def is_table_caption_line(line):
    s = line.strip()
    if TOC_ENTRY.match(s): return False
    matches = list(TABLE_REF.finditer(s))
    if not matches: return False
    table_ids = re.findall(r'\bTable\s*S?\d+(?:\.\d+)*', s, re.IGNORECASE)
    if len(table_ids) > 1:
        if not s.lstrip().lower().startswith("table"): return False
    for m in matches:
        before = s[:m.start()].rstrip()
        if re.match(r'(?:^|[^\s])(?:in|at|on|by|for|to|of|and|with|from)\s*$', before): return False
        if re.match(r'^S\d+\.\d+\s+$', before): return False
    return True

def extract_table_ids_from_line(line):
    s = line.strip()
    matches = list(TABLE_REF.finditer(s))
    if not matches: return []
    results = []
    for m in matches:
        raw_caption = m.group(1).strip()
        id_match = re.match(r'(Table\s*S?\d+(?:\.\d+)*)', raw_caption, re.IGNORECASE)
        table_id = id_match.group(1).strip() if id_match else raw_caption
        if results: break
        after_caption = s[m.end():].strip()
        if after_caption.startswith(":"): title = table_id + " " + after_caption
        elif after_caption.startswith("."): title = table_id + " " + after_caption[1:].strip()
        elif after_caption:
            if after_caption and not after_caption[0].isupper(): title = table_id + " " + after_caption
            else: title = table_id
        else: title = table_id
        results.append((table_id, title))
    return results

def extract_tables_from_pdf(pdf_path, pdf_name):
    results = []
    try:
        with pdfplumber.open(pdf_path) as pdf:
            total_pages = min(len(pdf.pages), 200)
            for page_idx in range(total_pages):
                text = pdf.pages[page_idx].extract_text()
                if not text: continue
                lines = text.split(chr(10))
                for i, line in enumerate(lines):
                    stripped = line.strip()
                    if not is_table_caption_line(stripped): continue
                    table_ids = extract_table_ids_from_line(stripped)
                    for table_id, title in table_ids:
                        MAX_LINES = 300
                        data_lines = []
                        prev_line = None
                        consecutive_dupes = 0
                        j = i + 1
                        while j < len(lines) and len(data_lines) < MAX_LINES:
                            dline = lines[j].strip()
                            if not dline:
                                if len(data_lines) >= 2:
                                    k = j + 1
                                    while k < len(lines) and not lines[k].strip(): k += 1
                                    if k < len(lines):
                                        next_l = lines[k].strip()
                                        if is_table_caption_line(next_l): break
                                        if next_l.lower().startswith("figure"): break
                                        break
                                j += 1
                                continue
                            if is_table_caption_line(dline): break
                            if TOC_ENTRY.match(dline): break
                            if dline.lower().startswith("figure"): break
                            if dline.lower() in ["references", "reference"]: break
                            if len(data_lines) >= 3:
                                if re.match(r"^S\d+\s+[A-Z]\w+\s", dline) and len(dline) > 20: break
                            if len(data_lines) >= 3 and len(dline) > 50:
                                abbs = re.findall(r"[A-Z][A-Z\-]{1,2}\s*:\s", dline)
                                if len(abbs) >= 2: break
                            if dline == prev_line and dline:
                                consecutive_dupes += 1
                                if consecutive_dupes >= 3: break
                            else:
                                consecutive_dupes = 0
                            if dline.lower() in ["intravenous", "oral", "subcutaneous"]:
                                if data_lines and data_lines[-1].lower() == dline.lower():
                                    j += 1
                                    continue
                            data_lines.append(dline)
                            prev_line = dline
                            j += 1
                        if data_lines:
                            results.append((pdf_name, table_id, title, page_idx, data_lines))
    except Exception as e:
        print(f"  WARNING: Error processing PDF: {e}")
    return results

def deduplicate_tables(tables):
    per_page = {}
    for pdf_name, table_id, title, page_idx, data_lines in tables:
        key = (pdf_name.lower(), table_id.lower(), page_idx)
        if key not in per_page or len(data_lines) > len(per_page[key][4]):
            per_page[key] = (pdf_name, table_id, title, page_idx, data_lines)
    by_table = {}
    for key in per_page:
        subkey = (key[0], key[1])
        if subkey not in by_table: by_table[subkey] = {}
        by_table[subkey][key[2]] = per_page[key]
    merged = []
    for (pdf_lower, table_lower), page_map in by_table.items():
        for pg in sorted(page_map.keys()):
            merged.append(page_map[pg])
    return merged

def find_header_line(data_lines):
    col_keywords = ["dose", "route", "dataset", "reference", "parameter", "value",
        "source", "literature", "description", "phenotype", "molecule",
        "age", "weight", "height", "bmi", "fem", "population",
        "mw", "pka", "solubility", "lipophilicity", "partition",
        "permeability", "km", "kcat", "cl", "efc",
        "predicted", "observed", "ratio", "model", "mechanism",
        "expression", "localization", "relative", "half",
        "concentration", "mrdd", "gmfe", "unit",
        "protein", "relevant", "highest", "mean", "gsd",
        "properties", "direction", "datasource", "publication"]
    best_kw_idx = None
    best_kw_count = 0
    for idx, line in enumerate(data_lines):
        line_lower = line.lower()
        match_count = sum(1 for kw in col_keywords if kw in line_lower)
        if match_count > best_kw_count:
            best_kw_count = match_count
            best_kw_idx = idx
    if best_kw_idx is not None and best_kw_count >= 2: return best_kw_idx
    if not data_lines: return None
    best_idx = None
    best_score = -1
    for idx, line in enumerate(data_lines):
        parts = [p for p in line.split(" ") if p.strip()]
        count = len(parts)
        if count < 3: continue
        score = 0
        label_words = {"reference", "concentration", "protein", "expression",
            "properties", "localization", "relative", "mean", "gsd",
            "half", "direction", "datasource", "highest"}
        line_lower = line.lower()
        for w in label_words:
            if w in line_lower: score += 5
        if re.search(r"\d|[%\[\(\/\^]", line): score += 3
        if re.search(r"[a-z]+\[", line_lower): score += 3
        all_upper_parts = [p for p in parts if p.isupper() and len(p) <= 5]
        if count >= 4 and len(all_upper_parts) >= count * 0.7: score -= 10
        if count > 10 and score < 5: score -= 2
        if score > best_score:
            best_score = score
            best_idx = idx
    if best_idx is not None and best_score >= 3: return best_idx
    return 1 if len(data_lines) > 1 else None

def parse_table(table_id, title, data_lines):
    if not data_lines or len(data_lines) < 2: return [], []
    header_idx = find_header_line(data_lines)
    if header_idx is None: return [], []
    header_line = data_lines[header_idx]
    data_after = [l for l in data_lines[header_idx + 1:] if l.strip()]
    if not data_after: return [], []
    headers = [h.strip() for h in header_line.split(" ") if h.strip()]
    if len(headers) < 2: headers = [header_line.strip()]
    num_cols = len(headers)
    data_rows = []
    for dl in data_after:
        parts = [p.strip() for p in dl.split(" ") if p.strip()]
        if not parts: continue
        while len(parts) < num_cols: parts.append("")
        parts = parts[:num_cols]
        data_rows.append(parts)
    return headers, data_rows

def write_lossless_table(csv_path, table_id, title, page_idx, data_lines):
    with open(csv_path, "w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow(["table_id", "title", "pdf_page", "line_number", "text"])
        for line_number, line in enumerate(data_lines, start=1):
            writer.writerow([table_id, title, page_idx + 1, line_number, line])

def make_csv_basename(pdf_name, table_id, title, page_idx):
    pdf_stem = re.sub(r"\.pdf$", "", pdf_name, flags=re.IGNORECASE)
    pdf_stem = re.sub(r"[^a-zA-Z0-9]+", "_", pdf_stem)
    pdf_stem = pdf_stem.strip("_")
    if not pdf_stem: pdf_stem = "unknown"
    parts = pdf_stem.split("_")
    if len(parts) > 2: pdf_short = parts[0] + "_" + parts[-1]
    else: pdf_short = pdf_stem
    clean_id = re.sub(r"[^\w]", "", table_id).strip()
    if not clean_id: clean_id = "Table"
    title_short = re.sub(r"[^\w\s-]", "", title)
    title_short = re.sub(r"\s+", "_", title_short).strip("_")
    if not title_short: title_short = "T"
    csv_base = f"{pdf_short}_{clean_id}_{title_short}"
    max_base = 140
    if len(csv_base) > max_base:
        available = max_base - len(f"{pdf_short}_{clean_id}_")
        if available < 3: csv_base = f"{pdf_short}_{clean_id}_T{page_idx}"
        else: csv_base = f"{pdf_short}_{clean_id}_{title_short[:available].rstrip(chr(95))}"
    return csv_base

def dedup_csv_name(output_dir, basename):
    counter = 1
    while True:
        name = f"{basename}.csv" if counter == 1 else f"{basename}_{counter}.csv"
        if not os.path.exists(os.path.join(output_dir, name)): return name
        counter += 1

def main():
    base_dir = os.path.dirname(os.path.abspath(__file__))
    output_dir = os.path.join(base_dir, "extracted_tables")
    os.makedirs(output_dir, exist_ok=True)
    for f in os.listdir(output_dir):
        if f.endswith(".csv"): os.remove(os.path.join(output_dir, f))
    pdf_files = sorted([f for f in os.listdir(base_dir) if f.endswith(".pdf")])
    csv_count = 0
    total_tables = 0
    pdf_idx = 0
    for pdf_name in pdf_files:
        pdf_path = os.path.join(base_dir, pdf_name)
        pdf_idx += 1
        print("\n" + "=" * 70)
        print(f"Processing [{pdf_idx}/{len(pdf_files)}]: {pdf_name[:80]}...")
        tables = extract_tables_from_pdf(pdf_path, pdf_name)
        tables = deduplicate_tables(tables)
        total_tables += len(tables)
        print(f"  Tables found (after dedup): {len(tables)}")
        if not tables:
            print(f"  -> Skipped")
            continue
        for _, table_id, title, page_idx, data_lines in tables:
            if not data_lines: continue
            csv_base = make_csv_basename(pdf_name, table_id, title, page_idx)
            csv_name = dedup_csv_name(output_dir, csv_base)
            csv_path = os.path.join(output_dir, csv_name)
            write_lossless_table(csv_path, table_id, title, page_idx, data_lines)
            csv_count += 1
            print(f"  -> {csv_name}")
            print(f"     lossless text rows: {len(data_lines)}")
    print("\n" + "=" * 70)
    print(f"Total tables (after dedup): {total_tables}")
    print(f"CSV files: {csv_count}")
    print(f"Output: {output_dir}")
    created = sorted(os.listdir(output_dir))
    print(f"\nFiles ({len(created)}):")
    total_bytes = 0
    for f in created:
        size = os.path.getsize(os.path.join(output_dir, f))
        total_bytes += size
        print(f"  {f} ({size:,} bytes)")
    print(f"Total: {total_bytes:,} bytes")

if __name__ == "__main__":
    main()