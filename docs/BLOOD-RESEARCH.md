# Research — Blood and Blood Browser

Researched on 2026-12-28 on the web (Blood site, GitHub, Context.dev blog, docs and ARCHITECTURE.md of Blood Browser) and on the local machine. Benchmark figures are **declared by the blog/project**; they were not reproduced here.

## 1. Blood (language)

- Site: https://blood-lang.org/ · Repo: https://github.com/anomalyco/blood · License: MIT (Copyright 2026 Anomaly).
- Systems language that compiles to **native and WebAssembly**; designed to build anything with a focus on compile/check speed.
- **Status: pre-alpha.** They warn it will change a lot and without backward compatibility before 1.0; the ownership checker has known holes; cryptography and TLS are unaudited; "do not use in production". They do not accept external pull requests.
- Traits relevant to a headless editor:
  - **Memory-safety by compile-time ownership**, no garbage collector and no lifetimes.
  - **Structured concurrency** (`race`, tasks, timeouts).
  - **Typed effects/services**: each function declares which services it uses (`needs { std.sys.Fs }`) and in tests they are replaced with `provide`. This makes it possible to guarantee that code coming from a document cannot open files or sockets.
  - `@derive` for JSON, CLI and HTTP.
  - **Incremental checking**: `blood check` reuses results and `blood test` skips immutable tests (≈0.2 s for a one-line change in 3.6 million own lines, according to the README).
  - Property-based testing and model checking (`verify`).
  - WASM modules 25–27% smaller than Rust after gzip (their own benchmark).
- Tools: a single `blood` command (build, check, lint, test, bench, profile, pkg, LSP). Editors: VS Code, Zed, Neovim, Sublime. Agent skill in `skills/blood/SKILL.md`.
- Platforms: macOS 15+ Apple Silicon; Linux x86-64 (glibc 2.27+, Clang 16+, Haswell/Zen CPU or newer); Linux arm64 (Graviton2/Pi 5 or newer); Windows 10/11 x86-64 experimental. **Self-hosted** compiler (`compiler/`).
- Installation (NOT executed): `curl -fsSL https://blood-lang.org/install.sh | sh` → binary in `~/.blood/bin`. `blood update` updates it. Cache in `~/.cache/blood`.
- Own packages useful for Blood Frame (in `pkg/` of the same repo):
  - **Graphics:** `image` (decodes, resizes and encodes images; also C/WebAssembly ABI), `svg` (parses SVG and draws it on CPU), `color`, `motion` (springs, easing curves, sequences), `shader` (WGSL that also runs on CPU), `gpu` (simulator).
  - **UI:** `ui` (native windows macOS/Linux/Windows + iOS/Android/web; controls, layout, text, animation), `tui`, `terminal`, `ui.doc`, `ui.render_plan`, `ui.tokens`.
  - **Protocol and data:** `http` (HTTP/1.1 and /2, client and server, routing, SSE, WebSocket; `http.h3` early), `mcp` and `mcp.stdio` (early), `jsonrpc` (early), `toml`, `yaml`, `csv`, `xml`, `md`, `pdf` (reads/splits/merges PDF and extracts text), `mermaid` (diagrams to SVG), `diff` (diffs, patches and three-way merge), `regex`, `zip`, `bsqlite`.
  - **Systems:** `watch` (watches directory trees, also C ABI), `log`, `metrics`, `verify`, `walk`.
- Note: `ui` on Linux requires Clang 19+, Vulkan driver, `wgpu-native` v29 in `/usr/local` and Wayland/XCB/xkbcommon/FreeType/HarfBuzz development packages. A headless editor does not need `ui`.

## 2. Blood Browser (Context.dev)

- Repo: https://github.com/context-dot-dev/blood-browser · Web: https://bloodbrowser.context.dev/ · Blog: https://www.context.dev/blog/introducing-blood-browser · MIT license.
- **Headless browser written from scratch in Blood**, **a single 26 MB file** (against 273 MB of `chrome-headless-shell`), with no Chromium inside. Created on 2026-12-25; as of 2026-12-27 it had ~3,400 stars and 172 open issues.
- What it does: runs the page's JS and returns HTML, Markdown, text, links, structured JSON (`extract --spec`), **screenshot** (also `--full-page`) and PDF; evaluates scripts (`eval --script`). Automates clicks, typing, scrolling, waits. Speaks **CDP** (`serve --cdp`: Playwright/Puppeteer), **WebDriver** (Selenium), WebDriver BiDi, has a built-in **MCP server** (`blood-browser mcp`, stdio or Streamable HTTP), an HTTP service with a worker pool (`serve`) and an agent mode with local models (llama.cpp/Ollama).
- Project/blog benchmarks (not reproduced):
  - Crawl of 933 pages: **29 MB RAM (PSS) against 1,011 MB** for Chromium; 3.8 s against 14.5 s; CPU 1.3 s against 21.2 s.
  - From launch to capture on a small page: **20 ms against 144 ms**.
  - 100 runs of a Puppeteer script: 0.58 s against 4.4 s.
  - HTML of 240 real pages: 8.6 against 4.7 pages/s.
  - The gap narrows on heavy pages and Chrome wins on some; Blood Browser's interpreter is bytecode (no JIT).
- **Architecture (docs/ARCHITECTURE.md)**: one native program = CLI + HTTP service + engine. Separate, reusable packages:
  - `base` (ids, geometry, color, atoms), `dom` (node arena, mutations), `html`, `css` (cascade, selectors, media, flexbox, grid, tables, 3D transforms, vertical text, computed values), `fonts` (sfnt, CFF, WOFF/WOFF2, matching, shaping, bidi, line breaking, outlines), `raster` (strokes, fills, gradients, images, clips, layers, blending), `layout` (boxes, lines, geometry), `paint` (stacking, backgrounds, borders, text, images, inline SVG), `net`/`netio` (I/O on a separate thread), `engine` (JS + web APIs), `extract`, `image`, `app` (CLI, service, workers, CDP).
  - Flat arenas with `u32` indexes (no pointers), **one process per page**, lazy computation. The engine **does not name host services** (pages cannot open files or sockets; the compiler guarantees it).
- Declared limits (docs/SUPPORT.md):
  - **It does not look the same as Chrome**: many pages differ in layout or detail; some WebDriver tests fail.
  - Very heavy web apps can be slow; no audio or video; no stealth.
  - **No security audit** (Blood pre-alpha and unaudited TLS): use test data.
  - The software renderer limits long WebGL draws (1.2 s per draw while the context used less than 2.4 s, then 350 ms, plus an instruction budget).
  - Experimental Windows x64 (AVX2; multiple sequential URLs); Linux x64 with AVX2 or Arm64 with dot-product (glibc 2.28+); macOS Apple Silicon.
- Installation (NOT executed): `npx -y @context-dot-dev/blood-browser ...`, or `curl -fsSL https://raw.githubusercontent.com/context-dot-dev/blood-browser/main/install.sh | sh`.

## 3. Third-party embeddable engine in pure Blood

- https://github.com/adonm/blood-web (formerly `adonm/blood-browser`): `browser` package (namespace `browser`) written in pure Blood, **zero `unsafe` and zero FFI**: HTML5 parsing, CSS cascade, block/flex/grid/table layout, bytecode JS VM, DOM/CSSOM, display list, PDF and source code viewers. Used as a library:
  `let state = browser.State.new(900.0, true); state.navigate("index.html", true)?`
- It serves as proof that the engine packages can be embedded in another Blood program; it is smaller and less complete than Blood Browser (and from a third party, not Context.dev).

## 4. What this implies for Blood Frame

- The hardest part of a headless editor (layout, fonts with shaping/bidi, rasterization, painting) is already written in Blood and is MIT (Blood Browser) or reusable as a library (blood-web).
- With Blood Browser as a subprocess you get almost for free: PNG/JPEG screenshot, PDF, `eval` to measure boxes (`getBoundingClientRect`, `scrollWidth/Height`, `getClientRects`), MCP and CDP.
- Blood packages cover JSON/HTTP/MCP (early)/diff/images.
- **F0 spike** (see `docs/PLAN.md`) to confirm fidelity, time, RAM and size with a real design (the terrenos page) before committing to the architecture.

## 5. Sources

- https://blood-lang.org/
- https://github.com/anomalyco/blood
- https://github.com/anomalyco/blood/blob/dev/pkg/README.md
- https://github.com/adonm/blood-browser (redirects to https://github.com/adonm/blood-web)
- https://github.com/context-dot-dev/blood-browser
- https://github.com/context-dot-dev/blood-browser/blob/main/docs/ARCHITECTURE.md
- https://github.com/context-dot-dev/blood-browser/blob/main/docs/SUPPORT.md
- https://www.context.dev/blog/introducing-blood-browser
- https://bloodbrowser.context.dev/ and https://bloodbrowser.context.dev/docs
