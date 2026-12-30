# F5 — Schema v3, SVG/PDF/film export, templates and icons

F5 closing note (2026-12-28). Documents what was added over F4, the decisions
made, the output formats, the changes to the "terrenos" fixture and the measurements.

## What was done

- **Document schema v3** (see `docs/ARCHITECTURE.md`): `icon` and
  `ellipse` nodes, `letter_spacing` on text and styles. `parse` accepts v1, v2 and v3 and
  normalizes to 3; `validate` requires `version == 3`.
- **HTML compiler** (`src/html.blood`): `ellipse` with `border-radius: 50%`;
  `icon` with `mask`/`-webkit-mask` (`url("<assets><src>") center / contain no-repeat`)
  and `background-color` from `fill`, plus `data-src`; `letter-spacing` in `em` with
  `fmt_em`; `compile_film` for the film.
- **Backend** (`src/backend.blood`): `svg_script()` measures boxes, lines, characters
  (by code point), baseline, clips and styles; `pdf()` calls `blood-browser pdf`.
- **Native SVG** (`src/svg.blood`, new): emits SVG per page without an extra engine
  (text per line with `<tspan>`, `letter-spacing` in px, `<image>`, inline icons,
  `clipPath` from ancestor frames, `feDropShadow`, inset borders, `#dfe1e6` background).
- **Templates** (`src/templates.blood`, new): `blank`, `landing` and `slide`.
- **CLI**: `export` with `--html|--pdf|--svg|--film` (mutually exclusive),
  `--page` and `--duration`; `template list`; `init --template NAME`.
- **MCP**: 19 → **23 tools** (adds `export_pdf`, `export_svg`,
  `export_film` with `duration`, and `list_templates`).
- **Lint and diff**: lint adds `icon_missing` (icon without `src` or with a
  nonexistent `assets/<src>`); diff includes `letter_spacing` in `changed_fields` and
  `style_node_changed`.
- **Terrenos fixture v3** with Material Icons icons (Apache 2.0), 57 nodes, 24
  `contrast` and regenerated golden. `fixtures/demo/doc.json` also moved to v3.

## Schema v3, one line per feature

- `letter_spacing`: `i64` integer in thousandths of an em (-200..1000; `-30` = `-0.03em`,
  `140` = `0.14em`). Valid on text nodes and styles; `merge_style` inherits it.
  HTML emits `letter-spacing: <em>em`; exported SVG emits the px the browser calculated
  when measuring (e.g. slide: 220/22 px → `letter-spacing="4.84"` and
  -30/84 px → `letter-spacing="-2.52"`).
- `ellipse`: same model as `rect` (`fill`, border, shadow, `pos`, `style`), without
  `children`; HTML uses `border-radius: 50%`; SVG exports `<ellipse>`.
- `icon`: `src` is required, relative to `assets/`, no leading `/` or `..`, and
  with a `.svg` extension; `fill` (color or `$token`) tints the icon. In HTML it is a
  CSS mask (lightweight, no rasterization); in exported SVG the file content is injected
  with the node's `fill`.

## Export

The four targets are mutually exclusive; `--page ID` limits output to one page.

| Target | Files written | JSON |
|---|---|---|
| `--html <dir>` (F2) | `index.html` + `assets/` | keeps the previous keys |
| `--svg <dir>` | `<page_id>.svg` per page + `assets/` | `{ok,command:"export",target:"svg",dir,page,files:[...]}` |
| `--pdf <dir>` | `<page_id>.pdf` per page (no assets) | `{...,target:"pdf",dir,page,files:[...]}` |
| `--film <dir>` | `index.html` + `assets/` | `{...,target:"film",dir,html,assets,page,duration,files:[html]}` |

Implementation details:

- **Measurement:** SVG and PDF write a temporary HTML to `.bloodframe/tmp/export.html`
  (prefix `../../assets/`), measure it with Blood Browser (`svg_script`) and delete it
  when done. `--pdf` compiles one page per PDF and calls
  `blood-browser pdf --viewport WxH --paper "Wpx Hpx" --margin 0 --print-background -o`.
- **SVG:** names `<page_id>.svg`; includes defs with `@font-face`, text per line
  with baseline, image with `preserveAspectRatio`, inline icons with their `viewBox`,
  clips from ancestor frames, `feDropShadow` for shadows and inset border.
- **Film:** `--duration` is an integer > 0 per page (2 seconds by default). Generates
  `#root data-composition-id="main" data-start="0" data-width data-height data-duration`
  with one `.clip` per page (`data-start = index × duration`,
  `data-track-index="0"`) and copies `assets/`.
  `bloodmotion check` accepts the `landing` and `slide` films (with warning
  `sweep_static: Nothing on screen moved under seek`, expected because they are static);
  the terrenos fixture film inherits the document's own issues (contrast and
  ticker overflow).

## Templates

`template list` returns `{ok,command:"template",templates:[{name,description,width,height}]}`
in stable order:

1. `blank` — minimal document (1440×900), same as `init` without a template.
2. `landing` — 1440×900, 21 nodes: tokens, styles, hero and 3-card grid,
   `ellipse` and `letter_spacing`.
3. `slide` — 1920×1080, 6 nodes: `ellipse`, kicker with `letter_spacing: 220`, title
   with `letter_spacing: -30` and a bar.

`init <dir> --template NAME` validates the document before writing; if the template
does not exist it fails with a usage error. The `init` JSON adds `"template":"<name>"`.
Both templates lint clean and export SVG/PDF without errors.

## Icons and license

`fixtures/terrenos/assets/icons/` contains:

- `ne.svg` (northeast) and `wa.svg` (WhatsApp): strokes from Google Material Icons
  (https://github.com/google/material-design-icons), Apache License 2.0, with no
  `fill` of their own so they can be tinted with tokens.
- `NOTICE.md` with attribution and `LICENSE-Apache-2.0.txt` (official text downloaded
  from apache.org).

They are used in `cta_icon` (WhatsApp, `$color.bone`, 24×24) and in `link_arrow` and
`card_arrow` (northeast, `$color.terra`), replacing the `↗` text arrows from F4.

## Terrenos fixture v3

- `doc.json` migrated to `version: 3` and canonicalized with `node update brand_dot '{}'`
  (stable hash `231c4eeb…`; `fonts` sorted by `family|style|weight|src`, i.e.
  Fraunces italic before Fraunces normal).
- **57 nodes** (was 56; +3 icons, -2 arrow texts).
- Lint: **24 `contrast`** (down by 2 after removing the two arrow texts); inspect:
  1 expected `overflow_x` alert on `cinta`.
- Regenerated golden: `golden/index.html`, `golden/inspect.json`,
  `golden/p_desktop.png`; exact comparison in the integration test.
- Fixture export: 22,412 B SVG with 43 `<text>`, 46 `<tspan>`, 1 `<image>`,
  3 inline icons, ticker clip and shadow filter; 1440×950 single-page PDF
  (218,202 B); 23,752 B HTML film.

## Tests and verification

```bash
export TMPDIR="$HOME/.cache/bloodframe-tmp"
blood check
blood test                                   # 23/23
blood build -o "$TMPDIR/bloodframe-f5"
bash tests/integration.sh                    # F1–F5 green
```

F5 integration covers: `template list`; fixture SVG export (measurements, text per
line, image, inline icons, clip, shadow and content); PDF export (`%PDF-` header,
> 10 KB, expected file); film export (composition, one clip, duration 3);
`init --template slide`/`landing` (validate, clean lint, SVG with `<ellipse>` and
letter-spacing, PDF, film accepted by `bloodmotion check`); MCP with the 4 new
tools and 23 total. New unit tests in `src/model_tests.blood` for v3 parsing,
canonical round-trip, mask/letter-spacing in HTML and icon and range validations.

## Measurements (Blood 0.0.25, this machine)

- CLI binary: **1,678,568 B ≈ 1.68 MB** (F4: 1,521,896 B ≈ 1.45 MiB).
- `validate`: ≈ 1 ms; `lint`: ≈ 1 ms; `template list`: ≈ 1 ms; `init --template`: ≈ 4 ms.
- Fixture `export --svg`: ≈ 34 ms, peak ≈ 31 MB.
- Fixture `export --pdf`: ≈ 68 ms, peak ≈ 31 MB.
- Fixture `export --film`: ≈ 40 ms, peak ≈ 32 MB.
- `slide` `export --svg`: ≈ 40 ms / peak ≈ 40 MB; `slide` `--pdf`: ≈ 140 ms / peak ≈ 40 MB.
- Sizes: terrenos SVG 22,412 B; terrenos PDF 218,202 B; terrenos film 23,752 B;
  slide SVG 2,073 B; slide PDF 11,575 B.
- (F4 reference: `render` ≈ 155 ms / 40 MB; `inspect` ≈ 29 ms / 31 MB; idle `serve` ≈ 3.3 MB RSS.)

## Decisions and deviations

- **Format 2 → 3:** not forward-compatible; `parse` normalizes v1/v2 to v3 and
  `validate` requires 3 (`unsupported version N (expected 3)`). Warn anyone with v2
  documents: on save they become v3.
- **SVG without an extra library:** vector output is reconstructed from Blood Browser
  measurements, so no weight or new engine is added; PDF does delegate to
  `blood-browser pdf`.
- **Static film:** clips do not animate; they serve as a base for `bloodmotion`
  (hence the `sweep_static` warning). A real timeline remains pending.
- **Monochrome SVG icons:** a single node `fill` is assumed (strokes with no color
  of their own); multicolor icons would need another node type or an SVG as an image.

## How to reproduce by hand

```bash
export TMPDIR="$HOME/.cache/bloodframe-tmp"
B="$TMPDIR/bloodframe-f5"
cd fixtures/terrenos
"$B" export --svg "$TMPDIR/ter-svg" --json
"$B" export --pdf "$TMPDIR/ter-pdf" --json
"$B" export --film "$TMPDIR/ter-film" --page p_desktop --duration 4 --json
"$B" template list --json
"$B" init "$TMPDIR/slide" --template slide --json
cd "$TMPDIR/slide" && "$B" export --svg "$TMPDIR/slide-svg" --json
```
