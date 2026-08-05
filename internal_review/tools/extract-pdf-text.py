from pathlib import Path
import sys

from pypdf import PdfReader


def main() -> None:
    if len(sys.argv) != 3:
        raise SystemExit("Usage: extract-pdf-text.py INPUT_PDF OUTPUT_TEXT")

    input_path = Path(sys.argv[1])
    output_path = Path(sys.argv[2])
    reader = PdfReader(input_path)
    pages = []
    for number, page in enumerate(reader.pages, start=1):
        pages.append(f"--- Page {number} ---\n{page.extract_text() or ''}")

    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_text("\n\n".join(pages) + "\n", encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
