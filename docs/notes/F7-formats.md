# F7 — General scope and template catalog

F7 closing note (2026-12-28). Officially defines Blood Frame as a **general**
design editor — web/apps, presentations, posters, social media and print — and
organizes the templates by format. **It does not change the document schema**
(still version 4) or the fixtures.

## Decisions

- **Official scope:** like Figma in that respect, Blood Frame is not limited to
  web pages. Page size, page count, nodes and outputs already covered posters and
  presentations; F7 makes it explicit in the product (templates and metadata) and
  in the documentation.
- **No format field in `doc.json`:** the document's size and pages
  already express the medium (an A4 at 150 ppi is 1240×1754 px; a presentation is
  a document with 1920×1080 pages). No version bump was needed.
- **`template list` adds `kind` and `pages`:** additively, with `kind` ∈
  `base | web | presentation | print`, so an agent can pick a template
  without opening the file. `name`, `description`, `width` and `height` are kept.
  Plain text shows category and page count.
- **New templates:** `deck` (3-page presentation), `social` (square
  social media piece) and `a4` (vertical A4 poster at 150 ppi), in addition to the
  four that already existed.

## Catalog

| `name` | `kind` | Size | Pages | Use |
|---|---|---|---|---|
| `blank` | `base` | 1440×900 | 1 | Minimal document, free starting point |
| `landing` | `web` | 1440×900 | 1 | Web/app page |
| `slide` | `presentation` | 1920×1080 | 1 | Single slide |
| `deck` | `presentation` | 1920×1080 | 3 | Multi-page presentation (cover, body, closing) |
| `poster` | `print` | 1080×1350 | 1 | Vertical poster with gradient and animation |
| `social` | `print` | 1080×1080 | 1 | Square social media piece |
| `a4` | `print` | 1240×1754 | 1 | Vertical A4 poster (≈150 ppi) |

## Formats and recommended outputs

| Format | How it's done | Useful outputs |
|---|---|---|
| Web/app | Document with free-width pages | `--html`, `render`/`observe` PNG |
| Presentation | Multiple pages, typically 1920×1080 | per-page `--svg` and `--pdf`, `--film`, `--video` |
| Poster/social | Vertical or square page (e.g. 1080×1350, 1080×1080) | PNG, `--svg`, `--pdf`, `--film`/`--video` if animated |
| Print | Page in px equivalent to paper (A4 150 ppi = 1240×1754) | `--pdf` (one page per sheet), `--svg` |

`export --pdf` prints each page at the exact page size
(`blood-browser pdf --viewport WxH --paper WxHpx`). `export --film` builds one
clip per page; `export --video` renders that film with `bloodmotion`.
`export --svg` produces one SVG per page and copies `assets/`.

## What was touched

- `src/templates.blood`: `TemplateInfo` adds `kind` and `pages`; new
  `deck`, `social` and `a4`; `list` and `build` updated.
- `src/cli.blood`: `template list --json` emits `kind` and `pages`; text mode
  shows `[kind]` and the page count.
- `tests/integration.sh`: catalog assertions updated and new **F7** section
  (deck: 3 pages, 27 nodes, 3-clip SVG/PDF/film; social and a4: clean lint,
  inspect with no alerts, SVG with correct measurements and `%PDF-` PDF).
- Docs: `CONTEXT.md`, `README.md`, `docs/ARCHITECTURE.md`,
  `docs/PLAN.md` and `AGENTS.md`.

## Verification and measurements

- `blood check`: ok. `blood test`: 25/25 (no model changes).
- `tests/integration.sh`: F1–F7 fully green.
- CLI binary: **1,917,104 B ≈ 1.92 MB** (F6: 1,865,520 B; **+51,584 B
  ≈ +51.6 KB**, almost all template data).
- `init --template`: deck ≈ 1.2 ms, social ≈ 1.4 ms, a4 ≈ 1.4 ms.
- `render`: deck ≈ 172 ms (3 pages), social ≈ 80 ms, a4 ≈ 87 ms.
- `inspect`: deck ≈ 29 ms, social ≈ 28 ms, a4 ≈ 32 ms.
- `export --pdf`: deck ≈ 114 ms (3 PDFs), social ≈ 58 ms, a4 ≈ 63 ms.
- `export --svg`: deck ≈ 38 ms, social ≈ 33 ms, a4 ≈ 36 ms.
- `export --film`: deck ≈ 39 ms, social ≈ 33 ms, a4 ≈ 36 ms.
- Sizes: deck SVG 2,166 B (p1), PDF 12,026 B (p1), film 9,945 B; social SVG
  2,826 B, PDF 12,414 B, film 3,450 B; a4 SVG 3,142 B, PDF 12,892 B, film
  3,841 B.

Measurements on this machine with Blood 0.0.25, Blood Browser 0.1.10 and
bloodmotion 0.2.1.

## How to reproduce

```bash
export TMPDIR="$HOME/.cache/bloodframe-tmp"
B="$TMPDIR/bloodframe-f7"
blood build -o "$B"
"$B" template list --json
for t in deck social a4; do
  "$B" init "$TMPDIR/$t" --template "$t" --json
  (cd "$TMPDIR/$t" && "$B" lint --json && "$B" render --json && \
    "$B" inspect --json && "$B" export --svg svg --json && \
    "$B" export --pdf pdf --json && "$B" export --film film --json)
done
```
