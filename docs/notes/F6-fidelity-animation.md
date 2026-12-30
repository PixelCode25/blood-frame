# F6 — Fidelity, real animation, video and shared renderer

F6 closing note (2026-12-28). Closes the technical items left open at the end of
F5: decimal measurements, gradients, curves, film animations, video integration,
reuse of the Blood Browser process and a poster template. Bumps the document format
to **version 4**.

## What was done

- **Schema v4** (see `docs/ARCHITECTURE.md`):
  - **f64** measurements (decimal px): `w`, `h`, `radius`, `size`,
    `line_height`, `stroke_w`, `min_w/max_w/min_h/max_h`, `pos{x,y}` and
    `gap/pad/pad_x/pad_y`. Canonical JSON trims `.0` (`1080`, not
    `1080.0`) and keeps real decimals (`112.5`, `12.5`, `-180.5`).
  - `fill` accepts CSS gradients (`linear-gradient(...)`,
    `radial-gradient(...)`, `conic-gradient(...)`) in addition to colors and tokens;
    they can be stored in tokens (`grad.warm`).
  - New **`path`** node with `d` (SVG data, coordinates in the `viewBox`
    `0 0 w h`), `fill` and optional border (`stroke`/`stroke_w`). Used for Bézier
    curves and vector shapes.
  - **Animations** at root level: `animations` with tracks
    `{node, property, keys, start, duration, ease}`. Properties: `opacity`,
    `x`, `y`, `scale`, `rotate`; `keys` are evenly spaced values; `ease` ∈
    `linear|in|out|in_out`; times in seconds relative to the page clip.
  - The previous format (v1–v3) is still read and normalized to v4 on
    save; `validate` requires v4. Strict backward compatibility is left
    for when everything planned is done.
- **HTML compiler**: emits decimals with `fmt_num`, gradients as
  `background`, `path` nodes as `<svg><path>` and, with `compile_film`, a
  deterministic script that applies the timeline in `window.__timelines.main`
  (`totalTime(t)`), with no GSAP or external dependencies.
- **Native SVG**: exports linear/radial gradients measured by Blood
  Browser (`<linearGradient>`/`<radialGradient>` with stops), `path` nodes
  (`<path transform="translate(x y)">`) and decimal measurements.
- **Animated film**: `export --film` includes the document's animations and
  extends each clip's duration if any ends later than
  `--duration`. `bloodmotion check` accepts the `poster` template film
  with no warnings, and the motion is visible between frames.
- **Direct video**: new `export --video <file.mp4> [--page ID]
  [--duration N] [--fps N] [--quality Q]`. Compiles the film to
  `.bloodframe/tmp/video`, calls `bloodmotion render`, copies the MP4 to the target and
  cleans up the temp dir. `--fps` 1..120 (30 by default); `--quality` ∈
  `draft|looks|standard|high|delivery`.
- **Optional shared renderer**: if `BLOODFRAME_RENDERER=http://127.0.0.1:PORT`
  is set, `render`/`inspect`/`observe`/`snapshot`/`verify` and the
  `export` measurements use the already-running `blood-browser serve` over HTTP,
  inlining the HTML assets as data URIs. Without the variable, everything still
  uses subprocesses as before.
- **`poster` template**: 1080×1350 poster with gradient, vector curve,
  decimal measurements and animated timeline; `template list` now returns
  `blank`, `landing`, `slide`, `poster`.
- **MCP**: adds `export_video` (with `file`, `page`, `duration`, `fps`,
  `quality`) → **24 tools**.
- **Diff**: includes `d` in node fields and `animation_added/removed/changed`.
- **Tests**: 25 unit tests (v4 decimals/gradient/path/animations and
  validations) and F1–F6 integration green.

## Animation details

- The document defines tracks once; each track points to a single node
  (`node`), so there is no need to repeat the page.
- In the film, `totalTime(t)` receives the composition's global time and
  subtracts the `data-start` of the `.clip` containing the node. Interpolation is
  piecewise and evenly spaced between `keys`, using the `ease` curve.
- Multiple tracks on the same node (for example `opacity` and `y`) are combined
  into a single `translate(...) scale(...) rotate(...)` transform and
  `opacity`.
- Validation: existing node, known property, ≥ 2 finite keys, `opacity`
  in 0..1, `start >= 0`, `duration > 0`, end ≤ 3600 s, known ease and no
  duplicate tracks for the same node+property.
- `export --film/--video` computes `max(duration, ceil(animation_end))`
  so the motion is not cut off.

## Shared renderer: when it pays off

Implemented in `src/pool.blood` + `src/backend.blood`. The HTML is read from the
freshly compiled `file://` and its relative `url("...")`/`src="..."` are
replaced with data URIs before sending it to the Blood Browser HTTP service.

Measurements on this machine (medians, including CLI startup):

| Scenario | Subprocess per command | Reused `serve` |
|---|---|---|
| Mini HTML with no assets: screenshot (direct `blood-browser`) | 12.5 ms | 2.8 ms |
| `fixtures/demo` (assets ≈ 5 KB): `render` | 57.0 ms | 39.0 ms |
| `fixtures/demo`: `inspect` | 24.0 ms | 11.7 ms |
| `fixtures/demo`: `observe` | 87.5 ms | 47.4 ms |
| `fixtures/terrenos` (assets ≈ 375 KB): `render` | 158.7 ms | 192.0 ms |
| `fixtures/terrenos`: `inspect` | 29.0 ms | 38.8 ms |

Conclusion: **reusing the process pays off when the document is light
or when many operations are chained** (for example an agent doing several
`render --node`/`inspect` calls in a row). With heavy assets (variable fonts +
photo) the base64/inline cost exceeds the startup savings, so the default mode
remains the subprocess. Shared mode is opt-in, adds no resident processes of its own
and produces byte-for-byte identical PNG and `inspect.json` (verified in integration).
`serve --cdp` was not used because the Blood Browser HTTP service exposes
screenshot/evaluate without implementing WebSocket in Blood.

## Measurements (Blood 0.0.25, this machine)

- CLI binary: **1,865,520 B ≈ 1.87 MB** (F5: 1,678,568 B; +187 KB).
- `doc validate` / `lint`: ≈ 1.1–1.2 ms; `init --template poster`: ≈ 0.9 ms.
- Terrenos `render`: ≈ 128 ms; terrenos `inspect`: ≈ 24 ms;
  terrenos `export --svg/--pdf/--film`: ≈ 28 / 64 / 28 ms.
- Poster `export --svg/--film`: ≈ 24 / 23 ms; poster `export --video`
  2 s at 10 fps `draft`: ≈ 0.46 s.
- Sizes: terrenos SVG 22,412 B, terrenos PDF 218,202 B, terrenos film
  23,752 B (unchanged); poster SVG 3,123 B, film 5,812 B, 2 s/10 fps MP4
  124,803 B.
- `blood test`: 25/25; `tests/integration.sh`: F1–F6 green.

## Decisions and deviations

- **f64 measurements across the schema:** previous documents with integers
  are still valid (JSON accepts `96` for an f64 field) and canonical saving
  does not add `.0`; real decimals are preserved.
- **Gradients via CSS:** no stop model was invented in JSON; `fill`
  stores the CSS gradient and Blood Browser resolves it. Exported SVG
  reconstructs stops from the computed style (supports linear and radial;
  `conic-gradient` renders in HTML/PNG but SVG degrades it without crashing).
- **`path` without editable curves:** the node stores the SVG `d` as-is; there is
  no Bézier or boolean node editing yet.
- **Video coupled to bloodmotion:** `export --video` requires `bloodmotion` in
  PATH (already installed on this machine); if missing, it returns a clear `export`
  error. The film is still pure HTML and can be rendered by hand with
  `bloodmotion render`.
- **Shared renderer with data URIs:** enough for light documents;
  not worthwhile for heavy assets (see table). `export --pdf` still runs
  `blood-browser pdf` per page.
- **`poster` template:** covers the poster format with an example timeline; it
  does not change the editor's scope (which remains document + HTML/CSS/SVG/PDF/
  film/video).

## How to reproduce

```bash
export TMPDIR="$HOME/.cache/bloodframe-tmp"
B="$TMPDIR/bloodframe-f6"
blood build -o "$B"
"$B" init "$TMPDIR/cartel" --template poster --json
cd "$TMPDIR/cartel"
"$B" lint --json
"$B" render --json
"$B" export --svg svg --json
"$B" export --film film --json
bloodmotion check film --json
"$B" export --video cartel.mp4 --duration 2 --fps 24 --quality draft --json
```

Shared renderer:

```bash
blood-browser serve --port 9333 --workers 1 &
BLOODFRAME_RENDERER=http://127.0.0.1:9333 "$B" observe --json
```
