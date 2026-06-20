# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

This repo turns a single Korean-language Excel workbook of training material — "Cursor AI를 이용한 코드 개발" (Code development using Cursor AI) — into two browsable deliverables: per-sheet Markdown files and a self-contained HTML slide deck. There is no application here; it is a content-conversion pipeline plus its output.

The source of truth is `docs/26-1부-커서AI를이용한코드개발.xlsx`. Each worksheet becomes one page/slide. Content is authored in the spreadsheet, then regenerated — do not hand-edit generated output expecting it to survive a re-run (see below for which files are generated).

## Pipeline

Run from the repo root, in this order (the second script depends on the first's output):

```powershell
.venv\Scripts\python.exe extract_all_images.py      # 1. images + image_mapping.json
.venv\Scripts\python.exe convert_sheets_to_md.py     # 2. per-sheet Markdown
```

1. **`extract_all_images.py`** — opens the xlsx, pulls every embedded image into `docs/images/` (filename `{sheet}_img_{n}.{fmt}`), and records each image's anchor cell (0-based row/col) in `image_mapping.json`, keyed by sheet name.
2. **`convert_sheets_to_md.py`** — opens the xlsx with `data_only=True` and, using `image_mapping.json`, writes `docs/{sheetName}.md`. One Markdown table per sheet; columns are labeled with Excel column letters (A, B, C…) and the used cell range is auto-detected.

Both scripts **hardcode** the xlsx path and the `docs/` output dir in their `__main__` block — change them there, not via arguments.

### Conversion rules to know before editing `convert_sheets_to_md.py`
- A cell whose value equals `SheetName!A1` (or starts with `SheetName!`) is rewritten as a cross-link `[Sheet](Sheet.md)`. This is how inter-sheet navigation in the Markdown is produced.
- Excel hyperlinks become `[text](target)`; pipes are escaped; newlines become `<br>`.
- Images anchored to a cell are emitted inline as `![Image](images/{filename})`.
- Consecutive fully-empty rows collapse to a single spacer row.

## Generated vs. source files

- **Source (edit these):** the `.xlsx`, the two `.py` scripts, `docs/slides.html`.
- **Generated (do not hand-edit; will be overwritten):** `docs/*.md`, `docs/images/*`, `image_mapping.json`.
- **`docs/slides_data.js`** holds `SLIDES_DATA` (a JSON array of sheets → sections → rows of cells) consumed by `docs/slides.html`. No generator script for it exists in the repo; treat it as a data artifact and regenerate by whatever tool produced it rather than editing `slides.html` to compensate.

## Slide viewer

`docs/slides.html` is a standalone, dependency-free (CDN fonts only) deck that `<script src="slides_data.js">`s the data and renders it client-side. Open it directly in a browser — no build or server step.

## Notes

- All content is Korean; sheet names, filenames, and cell text contain Hangul. Keep `encoding="utf-8"` and `ensure_ascii=False` when touching file I/O, and preserve non-ASCII filenames.
- This directory is not a git repository.
- `requirements.txt` is UTF-16 encoded; the deps are openpyxl, pandas, numpy, pillow, tabulate, python-dateutil, six, et_xmlfile, tzdata.
