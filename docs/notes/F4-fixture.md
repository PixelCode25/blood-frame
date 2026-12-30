# F4 — "terrenos" fixture and fidelity

> **F5 update (2026-12-28):** the fixture migrated to **schema v3** and now has
> **57 nodes** (plus 3 `icon` nodes: `cta_icon`, `link_arrow`, `card_arrow`; the last
> two replace the text arrows and bring lint down from 26 to **24 `contrast`**).
> `assets/icons/{ne,wa}.svg` were added (Material Icons, Apache 2.0 with
> `NOTICE.md` and `LICENSE-Apache-2.0.txt`), the **golden** was regenerated
> (`index.html`, `inspect.json`, `p_desktop.png`) and `doc.json` was canonicalized with
> `font` sorted by `family|style|weight|src`. The deviations below ("no WhatsApp
> icon", "no letter-spacing", "arrows as text") remain as historical F4 context; the
> closing note is in `docs/notes/F5-export.md`.

F4 closing note (2026-12-28). Documents the real fixture built from part of the
terrenos design, the comparison against the Lunacy previews, known deviations, the
golden and the weight/time/RAM measurements.

## What was done

- **Document schema v2** (see `docs/ARCHITECTURE.md`): `fonts` (@font-face),
  `styles` (named styles), `grid` layout with `cols`, `pad_x`/`pad_y`,
  `stroke`/`stroke_w`, `shadow`, `italic`, `min/max`, `pos {x,y}` and `style: "$name"`.
  `parse` accepts v1 documents and normalizes them to v2; `validate` requires `version == 2`.
- **HTML compiler** (`src/html.blood`): emits `@font-face`, resolves styles
  (`resolve_tree`), generates grid, borders, shadows, min/max, absolute positioning,
  asymmetric padding and italics; sets `font-optical-sizing: none` on text.
- **Lint** (`src/lint.blood`): applies styles before analyzing and adds the
  `font_missing` issue (literal font not declared in `fonts`, only if the doc declares fonts).
- **Diff** (`src/diff.blood`): detects version changes, fonts
  (`font_added/removed/changed`), styles (`style_added/removed/changed` with
  `style_node_changed`) and the new fields in nodes/layout.
- **Bug fixed** in `src/png.blood`: the `paeth` predictor did `a + b - c` in
  `u64` and overflowed when `p` is negative (triggered by the preview PNG). It now
  uses `i64`; regression test in `src/png_tests.blood`.

## Fixture `fixtures/terrenos/`

Page `p_desktop` of **1440×950** (header 92 + hero 794 + ticker 64), **56 nodes**,
11 palette tokens, 3 `@font-face` and 6 styles (`card`, `eyebrow`, `h1`,
`stat_value`, `stat_label`, `cinta_item`).

- `doc.json` — canonical v2 document. It is a faithful cut of the **header + hero + ticker**
  from `diseno/fuente/SPEC.md`; coordinates were derived from real font measurements
  (Inter and Fraunces variable, latin subset) and the spec.
- `assets/fotos/t1_04.jpg` — hero photo (the same one as in the design).
- `assets/fonts/{fraunces.woff2, fraunces-italic.woff2, inter.woff2}` — real
  variable fonts used by the page (`weight: "100 900"`; Fraunces normal and italic).
- `golden/{index.html, inspect.json, p_desktop.png}` — deterministic reference output
  of the fixture (compiled HTML, inspect and capture). Rendering and inspect are
  byte-for-byte identical across runs; `tests/integration.sh` compares them
  (PNG by bytes and, if not, by `diff --json` with 0 pixels).
- `out/` — temporary render output (ignored by git).

Page structure: buttons and the card are modeled as `frame` with text children
(positioned with `pos`), so lint inherits the right background; the page uses
absolute positioning inside fixed frames. The ticker materializes 11 items (the six
promo labels — area, construction included, square meters, street-to-street, fully
walled, payment terms — repeated) up to `x ≈ 1739`; the frame clips it with
`overflow: hidden`.

### Deviations from the original design (noted)

| Topic | Design | Blood Frame | Reason |
|---|---|---|---|
| Decimal measurements | 12.5, 11.5, radius 1.5 | 13, 12, radius 2 | `size`/`radius` are `u64` in the schema |
| WhatsApp icon on the CTA | 182 px button with icon | 156 px button, text only | Schema v2 has no SVG/icon nodes (F5) |
| NE arrows | SVG | text `↗` (U+2197) | No icon nodes; approximated with an Inter glyph |
| `letter-spacing` | -0.03em on H1, .14em on eyebrow/ticker | not supported | Field not included in v2 |
| Fraunces `opsz` | Lunacy preview (default axes, opsz 9) | `font-optical-sizing: none` → opsz 9 | See below |
| Ticker `line-height` | 46 px track (desktop 64) | text with `line_height: 20` at y=22 | Mockup simplification |
| Ticker animation | infinite CSS scroll | fixed items | Blood Frame renders a static state |
| Photo | `aspect-ratio 552/660` | 552×660 image `fit: cover` | Equivalent at this size |

**`opsz` and why `font-optical-sizing: none`:** Fraunces is a variable font with an
optical axis. The real site's CSS uses `font-optical-sizing: auto`, so at 96 px the H1
measures 541 px; but the **Lunacy preview** (the design reference) draws it with the
default axes (opsz 9): 642 px. Blood Frame prioritizes the preview and sets
`font-optical-sizing: none` on all text, so rendering does not depend on font size and
stays deterministic. Measured in Blood Browser: `none` = exactly opsz 9
(651 px advance / 643 px ink at 96 px).

## Comparison against the Lunacy preview

Ink-width measurement with `magick -trim` on `preview-desktop.png` cropped to
1440×950 (`preview_top.png`) and `out/render/p_desktop.png`:

| Element | Preview | Blood Frame (opsz auto) | Blood Frame (final, `none`) |
|---|---|---|---|
| H1 line 1 (96 px, Fraunces 700) | 642 px | 536 px | **643 px** |
| H1 line 2 (96 px) | 568 px | 479 px | **569 px** |
| Brand word (30 px, Fraunces 700) | 134 px | 132 px | **134 px** |
| Card title (26 px) | 270 px | 266 px | **271 px** |

Everything else matches in position and size within ±1–2 px: header (brand at 88,37;
Inter 15/500 nav at x 668/798/952; CTA 1196,22,156×48), hero (eyebrow, H1 at
y 80/176/272, 548×120 paragraph, 183×56 button at y 554, link + arrow, hairline and
stats at y 660/682/720, photo 800,36 552×660, card 736,574 352×142) and ticker (64 px).
Remaining visual differences: missing WhatsApp icon and unsupported `letter-spacing`
(see deviations); slightly different shadow and radii; the photo is resampled with the
built-in engine.

Pixel difference reported by `bloodframe diff` (exact, no tolerance) between
preview and render: 303,463 of 1,368,000 pixels (concentrated in the photo and text
antialiasing). Normalized RMSE from `magick compare`: 8.67% overall;
11.4% in the text area, 4.6% in the photo, 13.6% in the card and 11.9% in the ticker.
There are no layout differences.

## Lint and inspect of the fixture

- `lint`: **26 issues, all `contrast` and all 3.92:1**, 0 of other types.
  They are a real finding of the design palette, not a bug: `terra` (#C6532B) on
  `bone` (#F4EFE3) gives 3.92:1 (below WCAG AA 4.5:1 for small text). It affects
  `link_text`, `link_arrow`, `card_label`, `card_arrow` and the 22 ticker nodes
  (11 items + 11 "•" separators). The rest of the text (ink on bone, bone on
  forest, mute on bone) passes.
- `inspect`: 1 expected alert, `overflow_x` on `cinta` (content 1739 > 1440),
  clipped by `overflow: hidden`; the rest of the boxes match the design.
  The integration test accepts exactly that alert.

> Note: the 26 `contrast` issues are tolerated in the integration test by counting 26 and
> checking that all of them are `contrast`; any new issue or an issue of another type breaks
> the test. The fixture documents a real design with a brand color that does not meet
> WCAG AA for small text.

## Tests

- `src/model_tests.blood`: 21 unit tests (v1→v2, v2 round-trip with fonts,
  styles, grid, pos and resolved styles, font/style/grid validations,
  HTML output with `@font-face`, grid, border, shadow, `position`, asymmetric padding
  and `font-optical-sizing: none`; canonical rewrite of style `"$name"`).
- `tests/integration.sh`: new **F4** section — `validate`, `lint` (26
  contrast), `inspect` (1 `overflow_x` alert), comparison with the golden
  (HTML, inspect, PNG), `snapshot`/`verify` and determinism of `doc.json` v2.
  The rest of the integration suite (F1–F3) stays green with `fixtures/demo` migrated to v2.

## Measurements (2026-12-28, this machine)

| What | Value |
|---|---|
| CLI binary | 1,521,896 bytes (≈ 1.45 MiB; F3 ≈ 1.35 MB) |
| Terrenos fixture | 2.4 MB total (assets 372 KB, golden 648 KB, `doc.json` 24 KB) |
| `doc validate` | ≈ 1.3 ms, child peak RSS ≈ 12 MB |
| `lint` | ≈ 1.4 ms, peak ≈ 12 MB |
| `inspect` (terrenos) | ≈ 29 ms, peak ≈ 31 MB |
| `render` (terrenos, 1440×900 → PNG 1440×950) | ≈ 155 ms, peak ≈ 40 MB |
| `serve` idle | VmRSS ≈ 3.3 MB |
| `blood test` | 21/21 |
| `tests/integration.sh` | fully green (F1–F4) |

Binary growth since F3: +175 KB (0.42%) for schema v2,
compiler, styles and font/style diff. Still well below 2 MB.

## How to reproduce

```bash
cd fixtures/terrenos
../../$BIN doc validate --json
../../$BIN lint --json          # 26 contrast
../../$BIN inspect --json       # 1 overflow_x alert on cinta
../../$BIN render --json
cmp out/render/index.html golden/index.html
cmp out/inspect.json golden/inspect.json
cmp out/render/p_desktop.png golden/p_desktop.png
```

(With `$BIN` pointing to the binary built with `blood build -o`.)
