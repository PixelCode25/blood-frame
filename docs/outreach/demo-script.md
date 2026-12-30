# Demo script — 30 seconds

Goal: show the full agent → design → render → export loop without explaining the architecture.

## Setup

```bash
export PATH="$HOME/.local/bin:$PATH"
export TMPDIR=/tmp/opencode
rm -rf /tmp/bf-video && mkdir -p /tmp/bf-video && cd /tmp/bf-video
```

Record your screen at 1280×720 or 1920×1080, with a large terminal font (~18–20 px). Have `bloodframe` installed on PATH.

## Shots (total ~30 s)

| Time | On screen | Text/overlay |
|---|---|---|
| 0–3 s | Icon + title "Blood Frame" | "Headless design editor for agents" |
| 3–9 s | `bloodframe init demo --template landing --json` and `cd demo` | "One template, one JSON document" |
| 9–14 s | `bloodframe node update ...` changing title/color | "The agent edits via CLI or MCP" |
| 14–19 s | `bloodframe lint --json` and `bloodframe observe --json` | "Lint + render + inspect: the agent sees what it did" |
| 19–24 s | `bloodframe export --svg out-svg --json` and `bloodframe export --pdf out-pdf --json` | "SVG and PDF per page" |
| 24–28 s | Open the SVG or show a render screenshot | "Web, presentations, posters, social and print" |
| 28–30 s | Closing with repo | "github.com/PixelCode25/blood-frame · ~2 MB" |

## Commands to record

```bash
bloodframe init demo --template landing --json
cd demo
bloodframe node update t_title '{"text":"Design from the terminal"}' --json
bloodframe lint --json
bloodframe observe --json
bloodframe export --svg ../out-svg --json
bloodframe export --pdf ../out-pdf --json
# optional: export --video ../demo.mp4 --fps 30 --quality high --json
```

## Variant with a real agent

If you want to record an agent (Claude Code, Cursor, Codex or another with MCP):

1. Configure `bloodframe mcp` in the client.
2. Ask: *"Create a landing page for a specialty coffee shop using the landing template, change colors and text, run lint and observe, and export SVG and PDF"*.
3. Show the MCP tool timeline running and the resulting PNG/SVG.

## Editing

- Hard cuts, no loud music; if you use music, keep it soft and instrumental.
- Always add captions (many people watch muted).
- Export a 1080p MP4 for X/LinkedIn and a short 5–8 s GIF for the README if needed.
