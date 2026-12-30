<p align="center">
  <img src="assets/icon/bloodframe-icon-256.png" width="112" alt="Blood Frame icon">
</p>

<h1 align="center">Blood Frame</h1>

<p align="center">
  <strong>Headless design editor for agents.</strong><br>
  Create, edit and export designs from the terminal: web, presentations, posters, social media and print.
</p>

<p align="center">
  <a href="https://github.com/PixelCode25/blood-frame/releases/latest"><img src="https://img.shields.io/github/v/release/PixelCode25/blood-frame?style=flat-square&color=E23B3B" alt="Latest release"></a>
  <img src="https://img.shields.io/badge/Blood-0.0.25-E23B3B?style=flat-square" alt="Blood 0.0.25">
  <img src="https://img.shields.io/badge/CLI-2.1_MB_F2EFE6?style=flat-square" alt="2.1 MB binary">
  <img src="https://img.shields.io/badge/MCP-24_tools-E23B3B?style=flat-square" alt="MCP with 24 tools">
  <img src="https://img.shields.io/badge/tests-27%2F27_ok-E23B3B?style=flat-square" alt="27 tests">
  <img src="https://img.shields.io/badge/license-MIT-F2EFE6?style=flat-square" alt="MIT license">
</p>

![Blood Frame demo: templates rendered by the CLI](docs/demo.gif)

## What it is

**Blood Frame** is a design editor with **no window, no account and no cloud** that works on a versioned JSON document (v4 schema) and exports it to HTML, SVG, PDF, animated film or video. It is written in **Blood** and weighs ~2 MB, so an AI agent can create and review complete designs with few resources.

- **Made for agents:** CLI with `--json` and uniform errors, plus an **MCP server over stdio** with 24 tools.
- **The agent sees what it does:** `render` captures PNGs, `inspect` returns boxes, styles and overflow alerts; `observe` does both in one pass.
- **Local visual editing:** `serve` opens the design in the browser with auto-reload and lets you click any element, edit its properties in a side panel, **drag it directly on the canvas** and manage a **layer tree** (select, reorder, duplicate and delete), with undo/redo (`Ctrl+Z`/`Ctrl+Shift+Z`); everything writes to the same `doc.json` used by the CLI and the agent.
- **Real design workflow:** tokens, styles, `@font-face` fonts, grid, `path` curves, SVG icons, gradients, shadows, letter-spacing and an animation timeline.
- **Git-friendly:** canonical JSON, transactional `batch`, `undo`/`redo`, static `lint`, document and pixel `diff`, `snapshot`/`verify`.
- **One document, many formats:** self-contained HTML, native per-page SVG, PDF, HTML film with timeline and MP4 video via `bloodmotion`.
- **Genuinely lightweight:** binary ≈ 2.1 MB; idle `serve` ≈ 3.3 MB RSS. No Electron, no embedded Chromium.

## Try it in a minute

**Option A — binary from the latest release (Linux x86_64):**

```bash
curl -fsSL https://raw.githubusercontent.com/PixelCode25/blood-frame/main/scripts/install.sh | bash
bloodframe --help
```

Or download `bloodframe` and `bloodframe.sha256` from [Releases](https://github.com/PixelCode25/blood-frame/releases/latest).

**Option B — build from source** (requires Blood 0.0.25):

```bash
blood build -o bloodframe
./bloodframe --help
```

Rendering PNG/PDF and exporting video require [Blood Browser](https://github.com/blood-lang/blood-browser) 0.1.10 and `bloodmotion` 0.2.1 on the `PATH`. `validate`, `lint`, `diff` and `template list` work without them.

```bash
bloodframe init demo --template landing --json   # creates demo/doc.json
cd demo
bloodframe render --json                         # out/render/index.html + PNGs
bloodframe observe --json                        # render + inspect in one pass
bloodframe lint --json
bloodframe export --svg out-svg --json           # native SVG per page
bloodframe export --pdf out-pdf --json           # PDF per page
bloodframe export --video film.mp4 --fps 30 --quality high --json
bloodframe serve --port 4173                     # local viewer + editor with auto-reload
```

## Templates

`bloodframe template list --json` · `bloodframe init <folder> --template <name>`

| Template | Format | Size | Pages | What it is for |
|---|---|---|---|---|
| `blank` | base | 1440×900 | 1 | Minimal document |
| `landing` | web | 1440×900 | 1 | Editorial hero: oversized typography, CLI terminal, seal and palette |
| `slide` | presentation | 1920×1080 | 1 | Slide with italic serif, blood disc and crop marks |
| `deck` | presentation | 1920×1080 | 3 | Ink → cream → blood presentation ready for film or video |
| `poster` | print | 1080×1350 | 1 | Poster with gradient sun, wave and animation |
| `social` | print | 1080×1080 | 1 | Square piece: typographic manifesto and sun disc |
| `a4` | print | 1240×1754 | 1 | Vertical A4 at 150 ppi with sun, wave, spec sheet and CTA |

## Export

| Output | Command | Result |
|---|---|---|
| HTML | `export --html <dir>` | Self-contained `index.html` + `assets/` |
| SVG | `export --svg <dir>` | Native, editable `<page>.svg` per page |
| PDF | `export --pdf <dir>` | `<page>.pdf` per page (Blood Browser) |
| Film | `export --film <dir> [--duration N]` | HTML with a HyperFrames-style animated timeline |
| Video | `export --video <file.mp4> [--fps N] [--quality Q]` | MP4 rendered with `bloodmotion` |

## Connect an agent (MCP)

`bloodframe mcp` speaks JSON-RPC 2.0 over stdio and exposes 24 tools (create/edit nodes, tokens, batch, lint, diff, snapshot, render, inspect, observe, exports, templates and more).

```json
{
  "mcpServers": {
    "bloodframe": {
      "command": "/path/to/bloodframe",
      "args": ["mcp"]
    }
  }
}
```

Example request to a connected agent:

> "Build a landing page for an architecture studio using the `landing` template, change its copy and colors, run `lint` and `observe`, and export SVG and PDF."

## Blood Frame vs. alternatives

| | **Blood Frame** | [Penpot](https://penpot.app/) | [OpenPencil](https://openpencil.dev/) | [Figma MCP](https://developers.figma.com/docs/figma-mcp-server/) |
|---|---|---|---|---|
| Focus | Headless, CLI + MCP | Collaborative web platform | Desktop editor + CLI/MCP | Reads from and writes to Figma |
| Installation | ~2 MB binary | Server/cloud | Desktop app | Requires Figma |
| Document | Versioned JSON in git | Proprietary format / SVG | `.fig`, `.pen`, `.sketch` | Closed Figma format |
| No window or account | ✅ | ❌ | Partial | ❌ |
| Export | HTML, SVG, PDF, film, MP4 | SVG, PDF, code | SVG, code, figma | Design/code |
| Best for | Agents and lightweight automation | Design teams | Editing Figma files | Teams already on Figma |

It does not aim to replace Figma: it covers the case of **automating design from the terminal and from agents**, without opening a heavy editor.

## Status

Phases **F0 to F7 complete** on Blood 0.0.25, Blood Browser 0.1.10 and bloodmotion 0.2.1:

- **v4 schema** documented in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md); `parse` accepts v1–v4 and normalizes to v4.
- Real fixture [`fixtures/terrenos/`](fixtures/terrenos/) (57 nodes, variable fonts, licensed icons, byte-for-byte deterministic golden) and [`fixtures/demo/`](fixtures/demo/).
- 27 unit tests and the F1–F7 integration suite: `bash tests/integration.sh`.
- Binary ≈ 2.1 MB (2,209,136 B); Linux x86_64 builds in Releases.

## Documentation

| File | What it contains |
|---|---|
| [`AGENTS.md`](AGENTS.md) | Rules for agents working in the repo. |
| [`CONTEXT.md`](CONTEXT.md) | Master document: origin, requirements, decisions, status and changelog. |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | v4 schema, modules, commands, formats and technical decisions. |
| [`docs/BLOOD-RESEARCH.md`](docs/BLOOD-RESEARCH.md) | Research on Blood and Blood Browser. |
| [`docs/PLAN.md`](docs/PLAN.md) | Phases, acceptance criteria and plan status. |
| [`docs/notes/`](docs/notes/) | F0 and F4–F7 closing notes with measurements and how to reproduce. |
| [`docs/outreach/`](docs/outreach/) | Copy for MCP listings, posts, demo script and Nano Banana image prompts. |

## License

Blood Frame's code is under the [MIT](LICENSE) license © 2026 PixelCode25. You may use, modify and redistribute it freely while keeping the copyright notice.

Third-party assets included in `fixtures/` keep their own licenses: the icons in `fixtures/terrenos/assets/icons/` are Material Icons (Apache 2.0, see `NOTICE.md` and `LICENSE-Apache-2.0.txt`) and the fonts in `fixtures/terrenos/assets/fonts/` belong to their authors (Fraunces and Inter, SIL Open Font License).

## Contributing

Issues and ideas are welcome. If you find a bug, tell us what command you ran, what you expected and what came out; if you can, attach the minimal `doc.json` that reproduces it. The repo is developed in Blood: see [`docs/BLOOD-RESEARCH.md`](docs/BLOOD-RESEARCH.md) and check the compiler version in `package.blood` before touching code.
