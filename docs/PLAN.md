# Work plan — Blood Frame

> Status as of 2026-12-28: **F0 executed** (`docs/notes/F0-spike.md`), **F1**, **F2**, **F3 complete (MCP + viewer + export + observe + partial render)**, **F4 (v2 schema + terrenos fixture + fidelity)**, **F5 (v3 schema + SVG/PDF/film export + templates + icons)**, **F6 (v4 schema + decimals/gradients/curves + timeline + video + shared renderer)** and **F7 (general scope + template catalog by format)** implemented.

## F0 — Validation spike (first of all)

Goal: find out whether Blood + Blood Browser work for rendering and with how much fidelity, weight and speed.

1. Ask the user for permission to install Blood and Blood Browser (nothing installed yet).
2. Install: Blood (`https://blood-lang.org/install.sh`) and Blood Browser (`npx -y @context-dot-dev/blood-browser` or its `install.sh`). Record versions.
3. Test with a real design: use a real HTML page from the project or a minimal test page with stack, grid, shadows, gradients, `border-radius`, own fonts (`@font-face`), webp images and long text.
4. Measure: `blood-browser screenshot` at 1440 and 390; startup and capture time; RAM peak; disk size; `blood-browser eval` with `getBoundingClientRect` and `scrollHeight`; compare the capture with the existing one made with Brave (`/tmp/opencode/review2/pub_1440.png` may serve as a reference if it is still on the machine).
5. Also test a "hello world" in Blood with `blood new`, `blood check`, `blood run` to confirm it compiles on this machine (Linux x86-64, check requirements: glibc, Clang 16+).
6. Deliverable: note `docs/notes/F0-spike.md` with versions, measurements, captures and recommendation: subprocess vs. embedded, acceptable fidelity or not.

**Exit criterion:** readable capture, faithful to the test design (deviations noted) and low consumption (ideally < 100 MB RAM and < 100 ms per capture on a light page).

**Status: DONE (2026-12-28).** Blood 0.0.25 and Blood Browser 0.1.10 installed. Mini page: ~45 ms and ~29 MB. Terrenos viewport 1440: 0.35 s and 64 MB; full-page: 1.9 s and 99.5 MB. Fidelity: 0.42% differing pixels at 1440 and 0.12% at 390, no layout failures. Recommendation: Blood Browser as a subprocess. Detail in `docs/notes/F0-spike.md`.

## F1 — Document + render + inspect

- v1 schema of the document (frame, rect, text, image, group; stack layout; tokens; assets).
- CLI `init`, `doc validate`, `node add/update/remove`, `render`.
- Document → HTML/CSS compiler.
- Basic `inspect`: boxes, overflows, computed styles, missing images.
- Minimum test: a 2-frame example document renders and the inspect JSON matches the expected boxes.

**Status: DONE (2026-12-28).** Implemented in `src/{model,html,backend,cli}.blood`, fixture in `fixtures/demo/` (1 page, 2 frames, 8 nodes, 0 alerts), unit tests and `tests/integration.sh`. Schema and format detail in `docs/ARCHITECTURE.md`.

## F2 — Batch editing, diff and snapshots

- Transactional `batch` with rollback; history/undo.
- Semantic and pixel `diff`; `snapshot`/`verify`.
- Basic `lint` (overflows, overlaps, contrast, fonts).
- Canonical JSON format and determinism tests (same hash).

**Status: DONE (2026-12-28).** Implemented in `src/{batch,history,lint,png,diff}.blood` + CLI and tests (`batch_tests`, `png_tests`, `diff_tests`, `model_tests`). `batch` is transactional with error `{kind:"batch",index,op}` (1-based index); `undo`/`redo` in `.bloodframe/history`; `diff` of docs and PNG (with `--diff`); `snapshot`/`verify` in `out/snapshots/<name>/` and `out/verify/` with pixel tolerance; static `lint` detects WCAG contrast, empty text and missing image (overflows remain in `inspect`); self-contained `export --html`; canonical JSON determinism verified in integration. Tests: 17 unit tests and full `tests/integration.sh`.

## F3 — Agents and viewer

- MCP server (stdio) with the tools in `docs/ARCHITECTURE.md`.
- `render` by node/region/scale; `observe` (render + inspect together).
- Local `serve` viewer with auto-reload; static `export --html`.

**Status: DONE (2026-12-28).** Implemented: `src/mcp.blood` (JSON-RPC 2.0 over stdio, 19 tools reusing the CLI), `src/serve.blood` (local HTTP viewer with `/`, `/__state`, `/assets/*`, `/render/*`, auto-reload by polling every 600 ms, path guard), `export --html`, `observe` (render + inspect in one pass) and `render --node/--region/--scale` with their MCP equivalents. Integration covers MCP handshake, tools/call, JSON-RPC errors, observe, node/region/scale, serve with assets/render/auto-reload and `..` blocking.

## F4 — Fidelity and real case

- Grid and constraints; reusable styles and complete tokens.
- Own fonts (Fraunces/Inter) and fallback.
- Assemble part of a real design as a fixture and compare against reference previews.
- Golden tests per fixture.

**Status: DONE (2026-12-28).** **v2** schema (parse reads v1 and normalizes to 2): `fonts` (@font-face with weight/range and style), `styles` with resolution (`merge_style`/`resolve_tree`), `grid` layout + `cols`, `pad_x/pad_y`, and node fields `stroke/stroke_w`, `shadow`, `italic`, `min/max`, `pos` and `style`. Compiler with `@font-face`, grid, border, shadow, min/max, absolute positioning, italic and `font-optical-sizing: none`. Lint adds `font_missing`; diff adds version, fonts and styles; `paeth` fixed to i64. Fixture `fixtures/terrenos/` (header + hero + ribbon, 1440×950, 56 nodes, 3 real variable fonts, 6 styles, assets) with **golden** (`index.html`, `inspect.json`, `p_desktop.png`, byte-for-byte deterministic); lint = 26 `contrast` 3.92:1 real palette findings (tolerated in integration), inspect = 1 expected `overflow_x` alert on `cinta`. Fidelity against the Lunacy preview and deviations (no WhatsApp icon, no letter-spacing, rounded decimals, arrows as text) in `docs/notes/F4-fixture.md`. Tests: 21 unit tests; full `tests/integration.sh` green (F1–F4). Measured: binary ≈ 1.45 MiB, `validate` ≈ 1.3 ms, `lint` ≈ 1.4 ms, `inspect` ≈ 29 ms / 31 MB, `render` ≈ 155 ms / 40 MB, idle `serve` ≈ 3.3 MB RSS.

## F5 — Extras

- SVG and PDF export; icons/SVG; more node types; templates; integration with the user's workflow (for example, feeding `bloodmotion` with the generated HTML).

**Status: DONE (2026-12-28).** **v3** schema (parse reads v1/v2/v3 and normalizes to 3, validate requires 3): `icon` (SVG in `assets/`, tinted with `fill` via CSS mask) and `ellipse` nodes, `letter_spacing` (text/styles, thousandths of em, -200..1000), `icon_missing` lint, `letter_spacing` diff. `export` adds `--svg` (native per-page SVG, inline icons, clips and shadows), `--pdf` (Blood Browser PDF) and `--film` (HyperFrames-style composition with one clip per page and `--duration`); keeps `--html`. `blank`/`landing`/`slide` templates with `template list` and `init --template`. MCP with 23 tools (adds `export_pdf`, `export_svg`, `export_film`, `list_templates`). Terrenos fixture migrated to v3 with Material Icons icons (Apache 2.0, `NOTICE.md` + license): 57 nodes, 24 `contrast`, regenerated golden. Tests: 23 unit tests; full `tests/integration.sh` green (F1–F5). Measured: binary 1,678,568 B (≈ 1.68 MB), `validate`/`lint`/`template list` ≈ 1 ms, `init --template` ≈ 4 ms, fixture `export --svg/--pdf/--film` ≈ 34/68/40 ms with peak ≈ 31–33 MB; SVG 22 KB, PDF 218 KB, film HTML 24 KB. Detail in `docs/notes/F5-export.md`.


## F6 — Fidelity, animation and video

- Decimal measures (f64) in nodes, texts and layout; CSS gradients in `fill`; `path` node for SVG curves with fill/border.
- Animation timeline in the document (`animations`: opacity/x/y/scale/rotate, keys, start, duration, ease) and deterministic animated film without GSAP.
- `export --film` with animations and extended duration if needed; `export --video <mp4>` integrated with `bloodmotion` (`--fps`, `--quality`).
- Optional shared renderer: `BLOODFRAME_RENDERER=http://127.0.0.1:PORT` reuses `blood-browser serve` with inlined assets; measured against subprocess mode.
- `poster` template (1080×1350) with gradient, curve, decimals and timeline; MCP `export_video` (24 tools).

**Status: DONE (2026-12-28).** **v4** schema (parse v1–v4→4, validate requires 4). New `src/pool.blood`; `html`/`svg`/`backend`/`cli`/`mcp`/`diff`/`templates` expanded. Poster template validated and clean `bloodmotion check`; MP4 video verified with distinct frames; shared renderer with byte-for-byte identical PNG and inspect. Tests: 25 unit tests; F1–F6 integration green. Binary 1,865,520 B (≈ 1.87 MB); demo with shared renderer 39 ms in `render`/11.7 ms in `inspect` (subprocess 57/24 ms), terrenos loses due to heavy assets (192 vs 159 ms in `render`). Detail in `docs/notes/F6-fidelity-animation.md`.


## F7 — General scope and template catalog

- Official scope: web/apps, presentations, posters, social media and print with the same document (no schema changes).
- `template list` with `kind` (`base`, `web`, `presentation`, `print`) and `pages`; stable order.
- New templates: `deck` (3-page 1920×1080 presentation), `social` (1080×1080) and `a4` (1240×1754, 150 ppi).
- Documentation of the scope and recommended outputs per format.

**Status: DONE (2026-12-28).** Schema still **v4**; fixtures unchanged. `src/templates.blood` and `src/cli.blood` updated; 7 templates validate with clean `lint` and `inspect` with no alerts. F7 integration: deck exports SVG/PDF/3-clip film, social and a4 export SVG/PDF at correct dimensions. Tests: 25 unit tests; F1–F7 integration green. Binary 1,917,104 B (≈ 1.92 MB; +51.6 KB vs F6). Detail in `docs/notes/F7-formats.md`.

**Update 2026-12-30 — template redesign:** the six templates (`landing`, `slide`, `deck`, `poster`, `social`, `a4`) debut their own Blood Frame editorial visual system (ink/cream/blood, Inter Display, italic C059 and Fira Code, grid and crop marks). No schema, name, order, `kind`, size or page changes; only content, `list()` descriptions and integration asserts change (slide 29 nodes, poster 67 nodes, deck 108 nodes). `docs/preview.png` and `docs/demo.gif` regenerated with the 6 templates and no terrenos captures. The whole repository and documentation were translated to English, `kind` values became `presentation`/`print`, and template copy is now English. Tests: 27 unit tests and F1–F7 integration green. Binary 2,209,136 B (≈ 2.11 MB; +251.8 KB vs 0.2.0).

## Risks and mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| Blood is pre-alpha and changes without compatibility | High | Pin the version in `package.blood`/`package.lock`; small changes; frequent `blood check`/`blood test`. |
| Blood Browser fidelity "not the same as Chrome" | High | Measure in F0; if not enough: embed engine packages, contribute to the project or use another backend behind the interface. |
| Mature font/JSON/HTTP libraries are missing in Blood | Medium | `http`, `image`, `svg`, `diff`, `mcp` (early) already exist; whatever is missing, a small own package or FFI. |
| Coupling to the renderer | Medium | `RenderBackend` interface; the generated HTML/CSS is a deliverable by itself. |
| Development time learning Blood | Medium | `blood guide`, `blood map`, official skill; start with a scoped F1. |
| Weight ("lightweight" goal) | Medium | Measure in every phase: binary size, peak RAM, time per command. At F7 close: binary ≈ 1.92 MB (1,917,104 B), idle `serve` ≈ 3.3 MB RSS, `validate`/`lint` ≈ 1 ms, terrenos `inspect` ≈ 24 ms, terrenos `render` ≈ 128 ms, terrenos `export --svg/--pdf/--film` ≈ 28/64/28 ms, `init --template` ≈ 1–1.4 ms; 2 s/10 fps video ≈ 0.46 s; `render` deck/social/a4 ≈ 172/80/87 ms. `BLOODFRAME_RENDERER` mode is convenient with light docs (demo) and not with heavy assets (terrenos). |
| Windows without full support | Low | Development and use on Linux (this machine); review later. |
