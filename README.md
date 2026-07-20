# CYP2D6 Report Review

Review infrastructure for CYP2D6 drug-drug-gene interaction qualification reports.

## Contents

- **REVIEW_INSTRUCTIONS.md** — Review methodology, checklist, and issue-routing conventions
- **literature/** — Source manuscripts and supplements used as evidence during review
- **reviews/** — Pipeline scripts and review tools (past run outputs are git-ignored)
- **review-source-text/** — Extracted text from source PDFs for evidence lookup

## Structure

- `reviews/` contains the review pipeline (`run-review-pipeline.ps1`), comparison scripts, and extraction tools. Per-model review outputs (`*_review.md`, `review_round*.md`) and past CSV outputs are git-ignored.
- `review-source-text/` contains page-marked text extracts from source PDFs used during evidence lookup.
- `tmp/` contains temporary working files (git-ignored).

## Running the pipeline

Review records are generated with `reviews/run-review-pipeline.ps1`. See `REVIEW_INSTRUCTIONS.md` for details.