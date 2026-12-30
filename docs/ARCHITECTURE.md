# Architecture — Blood Frame (F1 to F7 implemented)

> Updated on 2026-12-28 when closing F7. Describes the **v4 schema** and the commands
> as implemented in `src/`.

## Principles

1. **Headless first:** everything is driven through the CLI (`--json`) or MCP over stdio; the local viewer (`serve`) adds minimal visual editing on the same `doc.json`, with no desktop app.
2. **Lightweight:** no Chromium/Electron; render with Blood Browser as a subprocess (or opt-in `blood-browser serve` via `BLOODFRAME_RENDERER`); no resident processes of its own except `serve` while it is in use. CLI binary ≈ 2.11 MB (2,209,136 bytes); idle `serve` ≈ 3.3 MB RSS; common commands (`validate`, `lint`, `diff`, `token list`, `template list`) ≈ 1 ms; `init --template` ≈ 1–1.4 ms; terrenos fixture `render` ≈ 128 ms; `inspect` ≈ 24 ms; fixture `export --svg/--pdf/--film` ≈ 28/64/28 ms; 2 s poster video at 10 fps `draft` ≈ 0.46 s; new templates: `render` deck/social/a4 ≈ 172/80/87 ms and `export --pdf` ≈ 114/58/63 ms. The shared renderer speeds up lightweight documents (demo: render 39 vs 57 ms, inspect 11.7 vs 24 ms) but not heavy ones (terrenos: 192 vs 159 ms) because of base64 asset inlining.
3. **The document is the contract:** versioned `doc.json`, with stable IDs, diffable and editable by agents. **F6 bumps the format to v4** (f64 measures, gradients, `path` node, `animations`); `parse` reads v1–v4 and saves normalized as v4.
4. **Interchangeable renderer:** the CLI only calls `bloodframe.backend` (`screenshot`, `eval_json`, `inspect_script`). Changing engines means replacing that module.
5. **Deterministic:** same document → same canonical JSON (fixed order, 2 spaces, UTF-8, trailing `\n`), same IDs, same order and same hash. `inspect.json`, `lint`, `diff`, `--json`/MCP responses and the render (HTML and PNG) are also deterministic.
6. **Every output for agents has a `--json` mode** and exit codes 0 (ok), 1 (command error or failed verification), 2 (usage).
7. **General scope:** the same document and engine work for web pages and apps, multi-page presentations, posters, social media pieces and print. The document defines size and page count; templates cover the common formats (see "F7").

## Project structure on disk

```
project/
  doc.json        document (v4 schema); source of truth
  assets/         images (`src` of nodes) and fonts (`src` of fonts), relative to this folder
  .bloodframe/
    history/undo/000001.json   undo stack (previous canonical texts)
    history/redo/000001.json   redo stack
    tmp/batch.json             temporary batch file for MCP (deleted when done)
    tmp/export.html            temporary file to measure pages with Blood Browser (deleted when done)
    tmp/video/                 temporary film for export --video (deleted when done)
  out/
    render/index.html   generated standalone HTML/CSS
    render/index.png    capture of all pages (viewport)
    render/<page_id>.png per-page capture (page selector)
    inspect.json        analysis of boxes/styles/alerts
    snapshots/<name>/   doc.json, index.html, index.png, <page>.png, inspect.json, snapshot.json
    verify/             temporary output of `verify` (regenerated and compared)
  <export>/           export output: --html (index.html + assets/); --pdf (<page>.pdf);
                      --svg (<page>.svg + assets/); --film (index.html + assets/);
                      --video (<file>.mp4)
  golden/             (fixtures) reference output: index.html, inspect.json, PNG
```

## Document schema (version 4)

```json
{
  "version": 3,
  "name": "Blood Frame Demo",
  "tokens": {
    "color.bg": "#f4efe3",
    "color.ink": "#14231b"
  },
  "fonts": [
    { "family": "Fraunces", "src": "fonts/fraunces.woff2", "weight": "100 900" },
    { "family": "Fraunces", "src": "fonts/fraunces-italic.woff2", "weight": "100 900", "style": "italic" },
    { "family": "Inter", "src": "fonts/inter.woff2", "weight": "100 900" }
  ],
  "styles": {
    "card": {
      "fill": "$color.bg",
      "radius": 22,
      "stroke": "$color.line",
      "stroke_w": 1,
      "shadow": "0 18px 40px rgba(20,35,27,0.15)"
    },
    "h1": { "font": "Fraunces", "size": 96, "weight": 700, "line_height": 96, "color": "$color.ink" },
    "kicker": { "font": "Inter", "size": 13, "weight": 600, "color": "$color.ink", "letter_spacing": 140 }
  },
  "animations": [
    { "node": "t_title", "property": "opacity", "keys": [0, 1], "start": 0.1, "duration": 0.6, "ease": "out" }
  ],
  "pages": [
    {
      "id": "p_1",
      "name": "Page 1",
      "children": [
        {
          "id": "f_home",
          "type": "frame",
          "name": "Home",
          "w": 960,
          "h": 540,
          "fill": "$color.bg",
          "layout": {
            "mode": "stack",
            "dir": "col",
            "gap": 20,
            "pad": 48,
            "align": "start",
            "justify": "center",
            "wrap": false
          },
          "children": [
            {
              "id": "t_title",
              "type": "text",
              "text": "Headless design in Blood",
              "w": 700,
              "pos": { "x": 88, "y": 80 },
              "style": "$h1",
              "color": "$color.ink"
            },
            {
              "id": "i_logo",
              "type": "image",
              "w": 96,
              "h": 96,
              "src": "logo.png",
              "fit": "contain"
            },
            { "id": "dot", "type": "ellipse", "w": 24, "h": 24, "fill": "$color.accent" },
            { "id": "wa", "type": "icon", "w": 24, "h": 24, "src": "icons/wa.svg", "fill": "$color.ink" },
            { "id": "curve", "type": "path", "w": 200, "h": 80, "d": "M 0 80 C 40 0, 160 0, 200 80 Z", "fill": "$color.accent" },
            { "id": "card", "type": "rect", "w": 200.5, "h": 120, "radius": 12.5, "fill": "linear-gradient(135deg, #ff7a18 0%, #af002d 100%)" }
          ]
        }
      ]
    }
  ]
}
```

- **Root:** `version` (`4` is required on validation; `parse` accepts `1`–`4` and normalizes them to 4; other versions are preserved and `validate` fails with `unsupported version`), `name`, `tokens`, `fonts`, `styles`, `animations`, `pages` (at least one).
- **Page:** `id`, `name` (optional), `children` (top-level nodes).
- **Tokens:** name `a-zA-Z0-9_-.`; non-empty value without `;`, `{`, `}` or line breaks (can be a CSS color, font or gradient). Referenced with `$name` in `fill`, `stroke`, `font` and `color`; the compiler emits them as CSS variables `--name` in `:root`.
- **Fonts (`fonts`):** list of `@font-face`:
  - `family`: non-empty and without quotes, `;`, `{`, `}`, `<`, `>` or line breaks.
  - `src`: relative to `assets/`, without leading `/`, without `..` or `://`, without quotes/spaces/braces.
  - `weight`: `"400"` by default, or an ascending range `"100 900"` (1..1000).
  - `style`: `normal` (default) or `italic`.
  - Emitted as `@font-face` with `font-display: block` and `format(...)` based on extension (`woff2`, `woff`, `ttf`, `otf`); sorted by `family|style|weight|src`.
- **Styles (`styles`):** map `name → object` with a valid, unique style name (`valid_id`) and a subset of node fields in fixed order: `w, h, fill, radius, grow, stroke, stroke_w, shadow, italic, min_w, max_w, min_h, max_h, font, size, weight, color, line_height, letter_spacing, align, layout`. Token refs are validated (`fill`, `stroke`, `font`, `color`), as are `layout`, `shadow` and `letter_spacing` (-200..1000). Emitted sorted by name.
  - **Resolution (`merge_style` / `apply_style` / `resolve_tree`):** a node with `style: "$name"` (`"name"` without `$` is also accepted, and `to_json` always emits `"$name"`) inherits from the style the fields it left at default: `w=0`, `h=0`, `fill=""`, `radius=0`, `grow=false`, `stroke=""`, `stroke_w=0`, `shadow=""`, `min/max=0`, `layout.mode="none"` and, for text, `font=""`, `size=0`, `weight=0`, `color=""`, `line_height=0`, `letter_spacing=0`, `italic=false`, `align="left"`. The node overrides with any non-default value. Text/layout validation runs on the effective node; HTML and lint resolve styles recursively per subtree.
- **Nodes:** v1 fields (`id`, `type`, `name`, `w`, `h`, `fill`, `radius`, `grow`, `layout`, `children`; by type: `text`, `font`, `size`, `weight`, `color`, `line_height`, `align` for text; `src`, `fit` for image) plus v2:
  - `stroke` (color or `$token`) and `stroke_w` (1..64; if missing, the border is drawn 1 px).
  - `shadow`: CSS `box-shadow` value (without `;`, `{`, `}` or line breaks).
  - `italic`: boolean (text).
  - `min_w`, `max_w`, `min_h`, `max_h`: size constraints (`min ≤ max` when max is defined).
  - `pos`: `{ "x": i64, "y": i64 }` (absolute positioning relative to the parent frame, allows negatives); omitted if absent.
  - `style`: `"$name"` reference to a style in `styles`.
  v3:
  - `letter_spacing` (text only): `i64` integer in thousandths of em (-200..1000; `-30` = `-0.03em`, `140` = `0.14em`). Compiled to `letter-spacing: N em` (decimal trimmed with `fmt_em`); also valid in styles.
  - `icon`: node of type `icon` with mandatory `src`, relative to `assets/`, without `..` or leading `/`, ending in `.svg`; the color comes from `fill` (token or color) and the SVG is painted as a CSS mask (`mask`/`-webkit-mask` center/contain) in HTML; in exported SVG the file content is embedded with the node's `fill`.
  - `ellipse`: node of type `ellipse` (circle/ellipse); uses `fill` and border like `rect`, but is compiled with `border-radius: 50%`.
- **And v4:** `path` (see "Types") and root-level `animations` (see "Animations").
- **Types:** `frame`, `group`, `rect`, `ellipse`, `text`, `image`, `icon` and `path`. Only `frame` and `group` accept `children`; `fill` is valid on `frame`, `group`, `rect`, `ellipse`, `icon` and `path`.
  - **`path`:** mandatory `d` (SVG data, max 4000 bytes; coordinates in a `0 0 w h` `viewBox`), `w`/`h` > 0. `fill` and `stroke`/`stroke_w` paint the stroke. In HTML it is emitted as `<svg class="n path" viewBox="..."><path .../></svg>`; in exported SVG, `<path transform="translate(x y)">`.
- **IDs:** start with a lowercase letter and continue with `a-z`, `0-9` or `_`; unique across the whole document (pages included).
- **Measures:** `f64` numbers in pixels, allow decimals (`12.5`, `1080.25`); `w: 0` or `h: 0` means automatic; `pos` allows negatives. Canonical JSON drops `.0` (`96`, not `96.0`) and keeps real decimals. `letter_spacing` is still an integer in thousandths of em. `fill` accepts `linear-gradient(...)`, `radial-gradient(...)` or `conic-gradient(...)` (also via token).
- **Layout:** `mode` ∈ `"none" | "stack" | "grid"`; `dir` ∈ `"col" | "row"`; `gap`, `pad`, `pad_x`, `pad_y` in px (0..2000; `pad_x/pad_y` override `pad` per axis); `cols` (1..24) mandatory in `grid` and forbidden when the mode is not grid; `align` ∈ `start | center | end | stretch`; `justify` ∈ `start | center | end | between`; `wrap` boolean. `stack` compiles to flexbox; `grid` to `display: grid; grid-template-columns: repeat(cols, 1fr)`; `grow` adds `flex: 1 1 0%`.
- **Images:** `src` relative to `assets/`, without absolute paths or `..`; `fit` ∈ `cover | contain | fill`.
- **Text:** `size` > 0 and `color` mandatory (also if they come from a style); `align` ∈ `left | center | right`. The compiler sets `font-optical-sizing: none` on all texts to use the font's default axes (see F4 decisions).
- **Animations (`animations`):** list of tracks `{ "node": ID, "property": "opacity|x|y|scale|rotate", "keys": [n0, n1, ...], "start": s, "duration": d, "ease": "linear|in|out|in_out" }`.
  - `keys` has ≥ 2 finite evenly spaced numbers; `opacity` in 0..1. `start >= 0`, `duration > 0`, end ≤ 3600 s; `ease` defaults to `"out"`, `start` to `0`, `duration` to `1`. There cannot be two tracks for the same `node`+`property`. Times are relative to the node's page clip. `diff` reports `animation_added/removed/changed`. `export --film/--video` extends clip duration to `max(duration, ceil(end))` if needed.
- **Canonical JSON:** keys in fixed order:
  - root: `version, name, tokens, fonts, styles, animations, pages`; `tokens` sorted by name; `fonts` by `family|style|weight|src`; `styles` by name; default values omitted.
  - nodes: `id, type, name, w, h, text, font, fill, radius, grow, stroke, stroke_w, shadow, italic, min_w, max_w, min_h, max_h, pos, style, d, size, weight, color, line_height, letter_spacing, align, src, fit, layout, children`.
  - layout: `mode, dir, gap, pad, pad_x, pad_y, cols, align, justify, wrap`.
  - font: `family, src, weight` (if ≠ `"400"`), `style` (if ≠ `"normal"`).
  - animation: `node, property, keys, start` (if ≠ 0), `duration` (if ≠ 1), `ease` (if ≠ `"out"`).
  - 2-space indentation, UTF-8, trailing `\n`. Input key order does not matter when parsing. `node update` with no changes does not alter the hash.

## Modules (Blood 0.0.25)

| File | Responsibility |
|---|---|
| `src/model.blood` | Types, parsing (v1–v4→v4), validation, canonical emission, tree queries and editing (copy-on-write), `blank` document, tokens, fonts (`check_font`), styles (`find_style`, `has_style`, `merge_style`, `apply_style`, `resolve_tree`), `validate_tree`, `path` and `animations` validation, `fmt_num`, `ceil_f64`, `animations_end`. |
| `src/html.blood` | Document → standalone HTML/CSS compiler: `data-id`/`data-type`/`data-src`, `:root` tokens, `@font-face`, style resolution, inline styles with decimals (border, shadow, min/max, absolute position, grid, asymmetric padding, italic, `font-optical-sizing: none`, `letter-spacing`, `ellipse` with `border-radius: 50%`, `icon` with mask, `path` as inline SVG, gradients as `background`), parameterizable assets prefix (`compile_with_prefix`; `compile` uses `../../assets/`), `fmt_em` and `compile_film` (HyperFrames-style composition + deterministic JS timeline `window.__timelines.main.totalTime(t)`). |
| `src/backend.blood` | Renderer interface: `screenshot`, `eval_json`, `inspect_script`, `svg_script` (measures boxes, lines, characters, clips, styles, `backgroundImage` and paths for export) and `pdf` (`blood-browser pdf`). Uses `blood-browser` as a subprocess (120 s timeout) or, if `BLOODFRAME_RENDERER` is set, the `blood-browser serve` HTTP service with assets inlined as data URIs. |
| `src/pool.blood` | Minimal HTTP/1.1 client (`std.sys.Net`) for JSON POST to `blood-browser serve`: `/v1/screenshot` (binary PNG) and `/v1/evaluate` (JSON); parses `BLOODFRAME_RENDERER` (only `http://127.0.0.1:<port>` or `localhost`). |
| `src/svg.blood` | Native SVG exporter: parses the `svg_script` measurement and emits `<svg>` with `@font-face`, background, nodes in DOM order, per-line texts (`<tspan>` with baseline), `letter-spacing`, `<image>` images, inline icons, clips from ancestor frames, shadows (`feDropShadow`), rects/ellipses with inset border; `page_dims` exposes dimensions for PDF and film. |
| `src/templates.blood` | Template catalog with category (`kind`) and page count: `blank` (base), `landing` (web), `slide` and `deck` (presentation; deck has 3 pages), `poster`, `social` and `a4` (poster/social/A4 print at 150 ppi). All six pieces share Blood Frame's visual campaign (ink, cream, blood, Inter Display, italic serif and mono, grid, crop marks). `list` returns metadata and `build` assembles the `Doc`. |
| `src/cli.blood` | Commands, option parsing, atomic reading/writing of `doc.json`, history, JSON output and error codes. |
| `src/batch.blood` | Transactional batch: applies ops on a copy and validates at the end; if anything fails it saves nothing. |
| `src/history.blood` | Undo/redo stacks in `.bloodframe/history/{undo,redo}/NNNNNN.json`; each mutation pushes the previous document and `push_undo` clears redo. |
| `src/lint.blood` | Static lint (no Blood Browser): `empty_text`, `image_missing`, `icon_missing` (icon without `src` or without `assets/<src>`), `font_missing` (literal font not declared in `fonts`, only if the doc declares fonts) and WCAG contrast (`contrast`) with background inheritance, tokens and resolved styles. |
| `src/png.blood` | 8-bit PNG decoder/encoder (RGB/RGBA/gray, non-interlaced, filters 0–4; `paeth` with `i64` arithmetic) and `diff_files` with optional difference image. |
| `src/diff.blood` | Semantic document diff: version, nodes/pages/tokens, fonts (`font_added/removed/changed`), styles (`style_added/removed/changed`, `style_node_changed`), `d` and `letter_spacing` in changed fields, and animations (`animation_added/removed/changed`). |
| `src/mcp.blood` | MCP server over stdio (line-delimited JSON-RPC 2.0); translates `tools/call` to the CLI using `self_path` and returns the JSON text. |
| `src/serve.blood` | Local HTTP viewer/editor (`std.sys.Net`): compiles the HTML on each request, injects the editing panel, serves assets/render, exposes `/__state`, `/__doc` and accepts `POST /__edit` (transactional batch with undo), `/__undo` and `/__redo`. |
| `src/model_tests.blood`, `batch_tests.blood`, `png_tests.blood`, `diff_tests.blood` | Unit tests (`blood test`: 27 tests). |
| `tests/integration.sh` | Real integration: build, demo fixture (F1–F3), terrenos fixture with golden (F4), export/templates/MCP (F5), F6 (poster v4, animation, video, MCP `export_video`, shared renderer) and F7 (catalog with categories, 3-page presentation, social piece and A4 poster). |

## Implemented commands

```
bloodframe init [dir] [--name NAME] [--template NAME]
bloodframe template list
bloodframe doc validate
bloodframe node add <parent_id> '<json>'
bloodframe node update <id> '<json>'
bloodframe node remove <id>
bloodframe token set <name> <value>
bloodframe token remove <name>
bloodframe token list
bloodframe batch <file.json|->
bloodframe undo | bloodframe redo
bloodframe render [--page ID] [--viewport WxH] [--out DIR] [--node ID | --region X,Y,W,H] [--scale N]
bloodframe inspect [--page ID] [--viewport WxH] [--out DIR]
bloodframe observe [--page ID] [--viewport WxH] [--out DIR]
bloodframe diff <a> <b> [--diff output.png]
bloodframe lint
bloodframe snapshot <name> [--page ID] [--viewport WxH]
bloodframe verify <name> [--tolerance N]
bloodframe export --html <dir> [--page ID]
bloodframe export --pdf <dir> [--page ID]
bloodframe export --svg <dir> [--page ID]
bloodframe export --film <dir> [--page ID] [--duration SECONDS]
bloodframe export --video <file.mp4> [--page ID] [--duration SECONDS] [--fps N] [--quality Q]
bloodframe mcp
bloodframe serve [--port N]
bloodframe version
bloodframe help
```

General rules:

- `--json` is global and can go anywhere; success `{"ok":true,...}`, error `{"ok":false,"error":{"kind":"...","message":"..."}}`. Codes: 0 ok, 1 command error / verify mismatch, 2 usage.
- **Shared renderer:** with `BLOODFRAME_RENDERER=http://127.0.0.1:<port>` (a `blood-browser serve` already running), `render`/`inspect`/`observe`/`snapshot`/`verify` and `export` measurements use HTTP and inlined assets. Without the variable, subprocess per command. Only applies to screenshot/evaluate; `export --pdf` still calls `blood-browser pdf`.
- **Mutations and history:** `node add/update/remove`, `token set/remove` and each successful `batch` push an undo entry (one batch = one step). An `update` with no changes does not alter the file.
- `node add`: assigns an automatic ID if the payload has no `id`; the parent can be a page or a `frame`/`group`. Accepts all v2 fields (`style`, `pos`, `shadow`, `layout.grid`, etc.).
- `node update`: merges the JSON onto the existing node; `layout` replaces the whole object. Cannot change `id` to an existing one.
- `node remove`: removes the node and its subtree; fails if the ID does not exist.
- `init [dir] [--name NAME] [--template NAME]`: creates canonical v4 `doc.json`, `assets/` and `out/`; fails if a document already exists. Without `--template` it uses `blank`; `--template landing|slide|deck|poster|social|a4` builds the template, validates it before writing and adds `"template"` to the JSON. `template list` returns `{ok,command:"template",templates:[{name,kind,description,width,height,pages}]}` in stable order (`blank`, `landing`, `slide`, `deck`, `poster`, `social`, `a4`); `kind` ∈ `base|web|presentation|print`.
- **`fonts` and `styles`:** edited in `doc.json` (no dedicated commands in F4); then validated with `doc validate`. Nodes reference them with `style: "$name"` and `font: "Family"`.
- `render`: compiles `<out>/render/index.html` and captures `index.png` + `<page_id>.png` (`full` mode, the usual one). `--page` limits pages, `--viewport WxH` overrides the viewport (default width of the widest page × 900), `--out` changes the output folder.
  - `--node ID`: captures only that node (`[data-id="ID"]` selector) into `<out>/render/<ID>.png` (`node` mode); the ID must exist (and belong to `--page` if given). Does not capture `index.png` or pages.
  - `--region X,Y,W,H`: captures the base (`index.png`, or `<page>.png` with `--page`), crops the rectangle and saves it to `<out>/render/region.png` (`region` mode); fails if the region extends beyond the image. The intermediate base is deleted.
  - `--scale N`: device scale (0.1..8, allows decimals) passed to Blood Browser; in `--node` and `--region` it is used when capturing and `--region` is measured on the already scaled image.
  - `--node` and `--region` cannot be combined; the JSON adds `mode` (`full|node|region`), `node`, `region` and `scale`.
- `inspect`: compiles the HTML, evaluates the script in Blood Browser and writes `<out>/inspect.json`; reports pages, nodes and alerts.
- `observe`: does render + inspect in a single pass (same HTML, same captures as `render` and `inspect.json` as `inspect`); the JSON carries `html`, `screenshots`, `inspect`, `pages`, `nodes`, `alerts` and `viewport`.

### F2: tokens, batch, history, lint, diff, snapshots and export

- `token set <name> <value>`: creates or updates; output includes sorted tokens. `token remove <name>`: fails if the token is referenced; `token list`: sorted list with `count`. If the token does not exist, the error is `invalid`.
- `batch <file.json|->`: the file (or stdin with `-`) is `{"ops":[...]}`. Supported ops:
  - `{"op":"add","parent":"id","node":{...}}`
  - `{"op":"update","id":"...","patch":{...}}`
  - `{"op":"remove","id":"..."}`
  - `{"op":"move","id":"...","parent":"id","index":N}`: removes the node with its subtree and inserts it under `parent` (page, frame or group) at `index` (optional, 0 by default; clamped to `0..length` after removal). Fails if the node is moved inside its own subtree or if the parent does not accept children.
  - `{"op":"duplicate","id":"..."}`: copies the node and its subtree with new IDs (`<id>_1`, `<id>_2`, ...) and inserts it as a sibling right after the original. Requires no schema changes.
  - `{"op":"token_set","name":"...","value":"..."}`
  - `{"op":"token_remove","name":"..."}`
  If any op fails, nothing is saved and the error is `{"kind":"batch","message":"...","index":N,"op":"..."}` with 1-based `index`. Success: `{"ok":true,"command":"batch","ops":N,"nodes":..,"tokens":..,"file":"doc.json"}`.
- `undo` / `redo`: restore the previous/next document from the stacks; output includes `nodes`, `undo` and `redo` (depths). If there is nothing to undo/redo: `empty` error (exit 1).
- `lint`: runs on `doc.json` without a browser. Reports `empty_text` (empty or whitespace-only text), `image_missing` (no `src` or missing `assets/<src>`), `font_missing` (literal font not in `fonts`, only if the document declares fonts) and `contrast` (WCAG: minimum 4.5:1; 3.0:1 for large text ≥24 px or ≥19 px with weight ≥700; resolves `$tokens`, styles and inherits container `fill`, white background by default). Output `{"ok":true,"command":"lint","clean":bool,"count":N,"issues":[{"kind","id","page","message"}]}`; the command exits 0 even with issues (the agent decides by `clean`/`count`). Overflows are still detected with `inspect` (they need real layout).
- `diff <a> <b> [--diff output.png]`: if either ends in `.png`, it compares pixels of two equally sized PNGs and returns `kind:"png"`, `width`, `height`, `pixels`, `total`, `has_diff`, `bounds` (or `null`) and `diff` (path or `null`); `--diff` writes an image marking differences in red. Otherwise it compares two `doc.json` semantically and returns `kind:"doc"`, `changed`, `count`, `changes` (`version_changed`, `node_added/node_removed/node_changed`, `page_*`, `token_*`, `font_added/font_removed/font_changed`, `style_added/style_removed/style_changed` with IDs/names and affected fields; in styles `style_node_changed` if the content changes).
- `snapshot <name>`: valid name `[A-Za-z0-9._-]+`; deletes the previous snapshot of that name and writes to `out/snapshots/<name>/`: `doc.json`, `index.html` (`../../../assets/` prefix), `index.png`, `<page>.png`, `inspect.json` and `snapshot.json` (`name`, `page`, `viewport_w`, `viewport_h`). Snapshot/verify `inspect.json` normalizes the assets prefix to `assets/` so it is comparable across folders.
- `verify <name> [--tolerance N]`: renders the current state into `out/verify/` with the snapshot's page/viewport and compares: (1) semantic doc diff, (2) exact `inspect.json`, (3) each PNG by differing pixels with threshold `tolerance` (default 0). Returns `match`, `doc_changes`, `inspect_match`, `images:[{file,pixels,ok}]`, `differing_pixels`, `tolerance`, `mismatches`; exits 0 if everything matches and 1 if not.
- `export --html <dir> [--page ID]`: compiles the HTML with `assets/` prefix, writes it to `<dir>/index.html`, recursively copies `assets/` to `<dir>/assets/` and returns `dir`, `html`, `assets`, `page`. Self-contained to open with a static server or `file://`.
- **F5 adds three other `export` destinations** (mutually exclusive with each other and with `--html`; see "F5"): `--pdf <dir>`, `--svg <dir>` and `--film <dir>`. **F6 adds `--video <file.mp4>`** (see "F6").

### F3: MCP, viewer and export

- **MCP over stdio (`bloodframe mcp`):** JSON-RPC 2.0, one message per line (no Content-Length). Methods: `initialize` (returns protocolVersion, `capabilities.tools`, `serverInfo:{name:"bloodframe",version:"0.2.0"}`), `ping`, `tools/list`, `tools/call`; ignores `notifications/*`. JSON-RPC errors: -32700 invalid JSON, -32600 missing `method`, -32601 unknown method, -32602 invalid params; `tools/call` returns `{"content":[{"type":"text","text":"<json or error>"}],"isError":bool}` instead of a protocol error. `isError:true` carries the CLI error JSON. There are **24 tools**: `get_document` (reads `doc.json` directly), `validate`, `add_node`, `update_node`, `remove_node`, `token_set`, `token_remove`, `list_tokens`, `batch` (accepts `ops` or `file`; with `ops` it writes a temporary `.bloodframe/tmp/batch.json` and deletes it), `undo`, `redo`, `render` (accepts `node`, `region` and `scale`), `inspect`, `observe`, `diff`, `lint`, `snapshot`, `verify`, `export_html`, `export_pdf`, `export_svg`, `export_film` (accepts `duration`), `export_video` (F6: `file`, `page`, `duration`, `fps`, `quality`) and `list_templates` (F5). Each tool reuses the CLI by executing its own binary (`self_path`) with `--json` and a 180 s timeout; the MCP process does not duplicate logic.
- **Viewer (`bloodframe serve [--port N]`):** default port 4173 (1..65535 validated); validates `doc.json` before starting and listens on `127.0.0.1`. Minimal HTTP/1.1, one connection at a time (blocking accept), `Connection: close` and `Cache-Control: no-store`.
  - `GET /` (or `/index.html`): compiles `doc.json` on each request with `/assets/` prefix and injects at the end the panel/editor (CSS + HTML + JS) and 600 ms polling to `/__state` that runs `location.reload()` when the revision changes. Clicking a `[data-id]` node highlights it and opens the side panel; changes are sent as a one-op `update` (or `token_set`) batch to `/__edit`, with numbers/checkbox/select/textarea depending on node type (text, image/icon, path, frame/group/rect/ellipse) and auto-layout fields. **Direct drag:** pointer events on `[data-id]` nodes (not pages or panel), 4 px threshold, `transform: translate` while dragging and on release an `update` with `{"pos":{"x":x,"y":y}}` computed from `offsetLeft/offsetTop` (the node ends up absolutely positioned in its container); the click after a drag is suppressed. **Layers:** `#bf-layers` tree with indented pages and nodes, click to select, and Up/Down/Duplicate/Delete buttons that send `move`, `duplicate` or `remove` to `/__edit` (enabled based on position and selection) and reload the document. Selection is saved in `sessionStorage` to survive reload; there are buttons and `Ctrl+Z`/`Ctrl+Shift+Z` shortcuts.
  - `GET /__state`: `{"rev":"<16-digit hex fnv1a-64>","undo":N,"redo":M}` computed over the text of `doc.json` and the history stacks.
  - `GET /__doc`: raw text of `doc.json` (the editor uses it to populate the panel).
  - `POST /__edit`: body `{"ops":[...]}` (`batch` format); applies with `batch.apply_text`, validates, pushes undo and saves `doc.json` atomically; responds `{"ok":true,"ops":N}` or JSON error 400/500.
  - `POST /__undo` and `POST /__redo`: use `history.undo/redo` and save the restored document; 200 with depths or 409 if there are no steps.
  - POST body capped at 1 MiB via `Content-Length`; one connection at a time; the client may send headers and body in separate packets.
  - `GET /assets/<rel>`: serves `assets/<rel>`; `GET /render/<rel>`: serves `out/render/<rel>`.
  - `Content-Type` by extension (html, css, js, json, png, jpeg, gif, webp, svg, ico, woff/woff2/ttf, txt; otherwise `application/octet-stream`).
  - Rejects `..`, `\` and absolute relative paths (`403 Forbidden`) before touching disk; 404 for the rest; 405 for methods other than GET/POST; POST only on `/__edit`, `/__undo`, `/__redo`.
  - With `--json` it prints `{"ok":true,"command":"serve","port":N,"url":"http://127.0.0.1:N/"}` before listening.

### F4: v2 schema, fonts, styles, grid and terrenos fixture

- **v2 document (historical; F5 migrated it to v3):** when F4 closed, `parse` accepted v1 and saved as v2 and `validate` required v2. Tests cover canonical round-trip, style resolution and font/style/grid validations (today on v3).
- **Compiler:** `@font-face` for each declared font (with `font-display: block` so the capture waits for loading); styles resolved recursively before emitting; grid (`display: grid` + `grid-template-columns: repeat(cols, 1fr)`), `border`, `box-shadow`, `min/max-width/height`, `position: absolute; left; top` for `pos`, `font-style: italic`, `padding: py px` when there is `pad_x`/`pad_y`, and `font-optical-sizing: none` on text.
- **Lint and diff:** `font_missing` (lint), style resolution before analyzing; diff with version, fonts and styles.
- **Fixture `fixtures/terrenos/`:** real crop of the terrenos design (header + hero + ribbon, 1440×950 page, **57 nodes** —56 when closing F4, 57 since F5—, 11 tokens, 3 real variable fonts, 6 styles, 2 SVG icons under Apache 2.0; today in v4) with `assets/{fotos,fonts,icons}` and `golden/{index.html, inspect.json, p_desktop.png}`. Integration verifies: validate (57 nodes), lint = 24 expected `contrast`, inspect with the only expected alert `overflow_x` on `cinta` (clipped ticker), exact HTML/inspect/PNG comparison with the golden, `snapshot`/`verify` and determinism of `doc.json`.
- **Comparison with Lunacy and deviations:** full document in `docs/notes/F4-fixture.md` (with a banner of F5 changes). Measured: H1 643 px vs 642 in the preview, brand 134 vs 134, card 271 vs 270 (with automatic `opsz` the H1 gave 536). Deviations noted in F4: no WhatsApp icon, no `letter-spacing`, rounded decimal measures, arrows as `↗` text; F5 resolved the WhatsApp icon, the arrows (now SVG icons) and `letter-spacing`.

### F5: v3 schema, SVG/PDF/film export, templates and icons

- **v3 document:** `letter_spacing` (text and styles, thousandths of em, -200..1000), node types `ellipse` (border-radius 50%) and `icon` (SVG in `assets/`, tinted with `fill`). `parse` reads v1, v2 and v3 and normalizes to 3; `validate` requires 3. Lint adds `icon_missing`; diff adds `letter_spacing`.
- **HTML:** `ellipse` emits `border-radius: 50%`; `icon` emits `mask`/`-webkit-mask` with `url("<assets><src>") center / contain no-repeat`, `background-color` of `fill` and `data-src`; texts emit `letter-spacing: <em>em` with `fmt_em`.
- **`export --svg <dir> [--page ID]`:** exports each page to `<dir>/<page_id>.svg` and copies `assets/` to `<dir>/assets/`. Measures the page with `svg_script` on a temporary HTML `.bloodframe/tmp/export.html` (`../../assets/` prefix, deleted when done) and `src/svg.blood` emits native SVG: `@font-face`, `#dfe1e6` background, nodes in DOM order, `<text><tspan>` per line with baseline, `letter-spacing` in px, `<image>`, inline icons (asset SVG content + node `fill`), `clipPath` per ancestor frame, shadows with `feDropShadow` and rects/ellipses with inset border. JSON: `{ok,command,target:"svg",dir,page,files:[...]}`.
- **`export --pdf <dir> [--page ID]`:** compiles each page to a temporary HTML, measures it with `svg_script` and calls `blood-browser pdf --viewport WxH --paper "Wpx Hpx" --margin 0 --print-background`; writes `<dir>/<page_id>.pdf` (without copying assets). JSON: `{ok,command,target:"pdf",dir,page,files:[...]}`.
- **`export --film <dir> [--page ID] [--duration SECONDS]`:** `--duration` is an integer > 0 per page (default 2). Writes `<dir>/index.html` with a `#root data-composition-id="main" data-start="0" data-width data-height data-duration` composition and one `.clip` per page (`data-start = index × duration`, `data-track-index="0"`), and copies `assets/`. JSON: `{ok,command,target:"film",dir,html,assets,page,duration,files:[html]}`. The resulting HTML can be passed to `bloodmotion` (`bloodmotion check` accepts the `slide`/`landing` films with the `sweep_static` warning; the terrenos fixture one inherits its contrast/overflow issues).
- **Templates (`template list` + `init --template NAME`):** `blank` (minimal document), `landing` (1440×900, tokens/styles, hero, 3-card grid, `ellipse`, `letter_spacing`) and `slide` (1920×1080, `ellipse`, 220 kicker and -30 title in `letter_spacing`, bar). `init --template` validates the document before writing and adds `"template"` to the JSON.
- **MCP:** adds `export_pdf`, `export_svg`, `export_film` (accepts `duration`) and `list_templates` → **23 tools**.
- **Terrenos fixture v3:** migrated to version 3 with real Material Icons icons (`assets/icons/wa.svg` in `cta_icon` and `ne.svg` in `link_arrow`/`card_arrow`); 57 nodes, 24 `contrast` (down 2 after replacing the text arrows), 3 inline icons in the exported SVG and 1 image. Regenerated golden (HTML/inspect/PNG) and deterministic.

### F6: v4 schema, fidelity, animation, video and shared renderer

- **v4 document:** f64 measures (compact canonical JSON), `fill` with CSS gradients, `path` node (`d` SVG + fill/stroke), `animations` (tracks per node/property with keys, start, duration, ease). `parse` reads v1–v4 and normalizes to 4; `validate` requires 4.
- **HTML:** decimals (`fmt_num`), gradients as `background: ...` (also via token), inline `path` as `<svg><path>`, and `compile_film` with a deterministic JS timeline (`window.__timelines.main.totalTime(t)`) that combines translates/scale/rotate/opacity per node and subtracts the clip's `data-start`; no GSAP.
- **SVG/PDF/film:** SVG converts measured gradients (`backgroundImage`) to `<linearGradient>`/`<radialGradient>` with stops and paths with `translate`; PDF unchanged; film includes the timeline and lengthens duration to the end of animations. `--svg/--film` copy assets, `--pdf` does not.
- **`export --video <file.mp4> [--page] [--duration N] [--fps N] [--quality Q]`:** compiles the film into `.bloodframe/tmp/video`, copies assets, runs `bloodmotion render <dir> -o <abs> --fps N --quality Q` (600 s timeout), deletes the temporary folder and returns `{target:"video",file,page,duration,fps,quality,width,height}`. `--fps` 1..120 (30), `--quality` `draft|looks|standard|high|delivery` (`standard`). If `bloodmotion` is missing, `export` error.
- **`poster` template:** 1080×1350, 8 nodes (ellipse with gradient, `path`, decimal texts, pill frame), 5 animation tracks; clean lint and `bloodmotion check` with no warnings.
- **Shared renderer (`src/pool.blood`):** `BLOODFRAME_RENDERER` + inlining of `url("...")`/`src="..."` as data URIs and POST to `/v1/screenshot` or `/v1/evaluate`. Verified identical to the subprocess; recommended for lightweight documents / chained commands, not for heavy assets.

### F7: general scope and template catalog

- **Official scope:** Blood Frame is a general design editor (like Figma in that sense), not just for web pages: the same document works for **web/apps**, **presentations**, **posters**, **social media pieces** and **print**. The schema does not change (still v4): page size, page count and nodes already suffice; templates and documentation make the support explicit.
- **Catalog (`template list`):** each template reports `name`, `kind`, `description`, `width`, `height` and `pages`.

  | `name` | `kind` | Size | Pages | Use and recommended outputs |
  |---|---|---|---|---|
  | `blank` | `base` | 1440×900 | 1 | Free starting point. |
  | `landing` | `web` | 1440×900 | 1 | Web/app page: HTML, PNG, SVG, PDF. |
  | `slide` | `presentation` | 1920×1080 | 1 | Single slide: SVG/PDF/film. |
  | `deck` | `presentation` | 1920×1080 | 3 | Multi-page presentation (cover, body, closing): SVG/PDF per page, film or video. |
  | `poster` | `print` | 1080×1350 | 1 | Animated vertical poster: PNG, SVG, PDF, film or video. |
  | `social` | `print` | 1080×1080 | 1 | Square piece for social media: PNG, SVG, PDF. |
  | `a4` | `print` | 1240×1754 | 1 | Vertical A4 print poster (≈150 ppi): PDF and SVG. |

- **Formats and outputs:** the page defines the size in px (an A4 at 150 ppi is 1240×1754); `export --pdf` prints each page at that size (`--paper Wpx Hpx`), `export --svg` produces one SVG per page, `export --film` builds one clip per page and `export --video` renders the film with `bloodmotion`. `animations` apply per page/clip.
- **New templates:** `deck` (3 pages with shared tokens and styles, 3-card grid on page 2), `social` (decorative gradient, title, body and call to action) and `a4` (large title, `path` curve, closing block). All three validate and have clean `lint` and `inspect` with no alerts.
- **No schema changes:** `VERSION` stays at 4 and fixtures do not change. `template list` adds fields (`kind`, `pages`) additively; `init --template` accepts the new names.

## `inspect.json` format

```json
{
  "version": 1,
  "pages": [
    {
      "id": "p_1",
      "box": { "x": 0, "y": 0, "w": 960, "h": 780 },
      "nodes": [
        {
          "id": "f_home",
          "type": "frame",
          "parent": null,
          "box": { "x": 0, "y": 0, "w": 960, "h": 540 },
          "style": {
            "display": "flex", "backgroundColor": "rgb(...)", "color": "rgb(...)",
            "fontFamily": "...", "fontSize": "16px", "fontWeight": "400",
            "lineHeight": "normal", "textAlign": "left", "borderRadius": "0px",
            "gap": "normal", "paddingTop": "0px", "paddingRight": "0px",
            "paddingBottom": "0px", "paddingLeft": "0px",
            "alignItems": "flex-start", "justifyContent": "flex-start",
            "flexDirection": "column", "objectFit": "fill"
          },
          "overflow": { "x": false, "y": false },
          "alerts": []
        }
      ]
    }
  ],
  "alerts": [
    { "id": "f_tight", "page": "p_1", "kind": "overflow_x", "message": "..." }
  ]
}
```

- Boxes are integers and relative to the page (page `box` in page coordinates; nodes relative to their page).
- **Per-node alerts:** `overflow_x`/`overflow_y` (only on `frame`, comparing `scrollWidth/Height` with `clientWidth/Height`, 1 px tolerance), derived `overflow` when there is overflow on any axis, `empty_text` on empty or whitespace-only texts, `image_missing` if the image did not load (`!complete` or `naturalWidth == 0`).
- The top `alerts` list contains global alerts (`overflow_x`, `overflow_y`, `empty_text`, `image_missing`) with `id`, `page`, `kind` and `message`.

## Decisions closed in F2/F3

- `lint` is static (no Blood Browser) to be fast and deterministic; real overflow remains in `inspect`.
- History in numbered files inside `.bloodframe/history/{undo,redo}` (no database); a `batch` is a single undo step.
- `snapshot` stores everything needed to compare without the backend (doc, HTML, PNG, inspect, metadata); `verify` re-renders into `out/verify/` and requires identical doc + inspect + PNG (with optional pixel tolerance). Assets prefixes in `inspect` messages are normalized so snapshot and verify are comparable.
- MCP reuses the CLI (no duplicated logic) and speaks line-delimited JSON-RPC; `batch` with `ops` goes through `.bloodframe/tmp/batch.json`.
- Viewer with polling to `/__state` (every 600 ms) instead of SSE: less code and more robust for a single-threaded server; the HTML is recompiled on each request, so there is no cache to invalidate.
- `export --html` produces a self-contained folder with `assets/` prefix, suitable for static hosting or `file://`.
- `observe` is its own command (does not chain processes): compiles once and reuses the same HTML for captures and inspection. `--region` crops the PNG locally with `bloodframe.png` instead of depending on extra browser options.

## Decisions closed in F4

- **Format version 1 → 2.** The bump adds `fonts`, `styles` and the new node fields; it is a forward-incompatible change. So as not to break existing documents, `parse` reads v1 and normalizes it to v2 (saving writes v2). `validate` requires `version == 2`; any other version fails with `unsupported version N (expected 2)`.
- **Style semantics:** a style is a subset of node fields; the node inherits the fields it left at their default value and overrides with any other. No cascade or parent→child inheritance (only style→node); background inheritance for contrast in lint follows the tree as in F2.
- **`font-optical-sizing: none` on texts:** designs are compared against Lunacy previews, which use the variable's default axes (Fraunces opsz 9) and not CSS web's `auto`. It also prevents the render from changing with font size. Measured: reproduces the preview's H1 within ±1 px.
- **Font validation:** `family`, `src` relative to `assets/` without escape, and valid `weight`/`style` are required before emitting `@font-face`, to avoid CSS injection. The compiler adds default values when emitting and sorts `fonts` by `family|style|weight|src`.
- **Golden per fixture:** the golden is stored as files (`index.html`, `inspect.json`, `p_desktop.png`) in `fixtures/terrenos/golden/`, not as an opaque hash; this way git diff is readable (HTML/JSON) and the PNG is compared byte to byte (or with `diff --json` = 0 pixels). Render and inspect are byte-for-byte deterministic on this machine.
- **Fixture lint:** the `contrast` issues (3.92:1, brand color `terra` on `bone`) are a real finding of the design's palette; integration explicitly tolerates them (exact count and kind; 26 when closing F4, 24 since F5 icons) so any new issue fails.
- **PNG bug fixed:** `paeth` used `u64` and overflowed with a negative predictor when comparing third-party PNGs (e.g. the Lunacy preview); now it uses `i64` with a regression test.

## Decisions closed in F5

- **Format version 2 → 3.** Adds `icon`/`ellipse` nodes, `letter_spacing` and new validations; forward-incompatible. `parse` accepts v1, v2 and v3 and normalizes to v3; `validate` requires `version == 3` (error `unsupported version N (expected 3)`). `fixtures/demo/doc.json` and `fixtures/terrenos/doc.json` ended up in v3.
- **Icons as CSS mask:** in HTML the SVG is used as a `mask` with `background-color` equal to `fill`, so any monochrome SVG is tinted with tokens without duplicating files or rasterizing; in exported SVG the file content and the node `fill` are injected. Fixture icons are Google Material Icons strokes (Apache 2.0) with `NOTICE.md` and `LICENSE-Apache-2.0.txt` in `fixtures/terrenos/assets/icons/`.
- **`letter_spacing` in thousandths of em:** signed integer to avoid decimals in JSON (-200..1000); HTML emits `em` and SVG emits px calculated by the browser. Inherited from styles like the other text fields.
- **Native SVG without an extra engine:** the SVG is not rasterized or requested from a library: it is measured with Blood Browser (boxes, lines, characters, clips, styles) and `src/svg.blood` reconstructs the vector tree with per-line texts, images and inline icons. PDF does use `blood-browser pdf`. Film is static HTML compatible with `bloodmotion`.
- **Export with temporaries under `.bloodframe/tmp/`:** the measurement HTML is written there with `../../assets/` prefix and deleted when done; `--svg`/`--film` outputs copy `assets/`, `--pdf` does not (the PDF is already self-contained).
- **Templates validated before writing:** `init --template` builds the `Doc`, validates it and only then writes, so a broken template never leaves an invalid `doc.json`.

## Decisions closed in F7

- **General scope:** it is officially decided that Blood Frame covers web, presentations, posters/social media and print; no format field is added to the document because size and pages already express it.
- **Template metadata:** `template list` adds `kind` (`base`, `web`, `presentation`, `print`) and `pages` so an agent can choose a template without opening the document; old fields are kept.
- **New templates for real formats:** `deck` (1920×1080 × 3), `social` (1080×1080) and `a4` (1240×1754, A4 at 150 ppi), in addition to the existing ones.

## Pending / ideas (post F7)

- Define the definitive name and whether the repo will have a GitHub remote.
- Strict backward compatibility only once the user closes everything planned (today v1–v4 is read and v4 is saved).
- Bézier/boolean node editing, conic gradients in SVG and a shared renderer without base64 for heavy assets if real use asks for it.
