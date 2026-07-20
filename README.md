# CYP2D6 Report Review

Review infrastructure for CYP2D6 drug-drug-gene interaction qualification reports.

## Contents

- **REVIEW_INSTRUCTIONS.md** — Review methodology, checklist, and issue-routing conventions
- **literature/** — Source manuscripts and supplements used as evidence during review

## Structure

- `reviews/` — Per-model review markdown files, pipeline scripts, and cross-repository comparison data (git-ignored)
- `review-source-text/` — Extracted text from source PDFs for evidence lookup (git-ignored)
- `tmp/` — Temporary working files (git-ignored)

## Running the pipeline

Review records are generated with `reviews/run-review-pipeline.ps1`. See `REVIEW_INSTRUCTIONS.md` for details.