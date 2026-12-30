# Posts to promote Blood Frame

Golden rule: show something concrete (the GIF, a command, an exported design) and don't ask for upvotes. One post per community, adapted, no spamming.

## X / Twitter (short thread)

```text
I built Blood Frame: a headless design editor for agents, written in Blood.

- Versioned JSON document (v4)
- --json CLI + stdio MCP (24 tools)
- Export to HTML, SVG, PDF, animated film and MP4
- Render + inspect so the agent can "see" what it made
- ~2 MB binary, no account or cloud

Repo: https://github.com/PixelCode25/blood-frame

[attach docs/demo.gif]
```

Follow-up thread (optional):

```text
Try it in a minute (Linux x86_64):

curl -fsSL https://raw.githubusercontent.com/PixelCode25/blood-frame/main/scripts/install.sh | bash
bloodframe init demo --template landing --json
cd demo && bloodframe render --json

Requires Blood Browser for PNG/PDF and bloodmotion for video.
```

## Reddit — r/mcp or r/LocalLLaMA (English, sober tone)

Title: **Blood Frame – a ~2 MB headless design editor with a stdio MCP server (24 tools), JSON files and HTML/SVG/PDF/video export**

```text
I built Blood Frame (in the Blood language) to let coding agents create and review design artifacts without opening a browser-heavy editor.

How it works: a versioned JSON document (v4) is the source of truth. The CLI can render PNGs and inspect boxes/overflow, lint contrast and missing assets, diff documents or pixels, and export HTML, per-page SVG/PDF, an animated film with a timeline, or MP4 via bloodmotion. The MCP server exposes 24 of those operations over stdio.

There are templates for landing pages, slides/decks, posters, social posts and A4 print. It ships with a real fixture and deterministic golden outputs.

- Repo: https://github.com/PixelCode25/blood-frame
- Demo GIF and quick start in the README
- Prebuilt Linux x86_64 binary in Releases (no account, no API keys)
- Needs Blood Browser for rendering/PDF and bloodmotion for video

Feedback welcome, especially on what would make it more useful from an agent workflow.
```

## Hacker News — Show HN

Title: **Show HN: Blood Frame – Headless design editor for agents (~2 MB, JSON + MCP)**

```text
Hi HN,

Blood Frame is a headless design tool for AI agents and CLI workflows. Instead of a canvas app, the design is a versioned JSON document; commands render it to HTML/SVG/PDF/film/MP4 and return layout metrics so an agent can check its own work.

It is written in Blood (a pre-alpha language) and the CLI binary is ~2 MB. The MCP server exposes 24 tools over stdio. There are templates for web, presentations, posters, social and A4 print, plus a deterministic fixture used for regression tests.

It's early (v0.1.0), but the core loop works: init a template, add/edit nodes or batch changes, lint, render/inspect, export.

Repo: https://github.com/PixelCode25/blood-frame

I'd love feedback on the document schema, the agent workflow and what export targets or node types are missing.
```

## LinkedIn (English)

```text
We're releasing Blood Frame, a headless design editor built for AI agents and automation.

Create and edit designs from the terminal (versioned JSON document), render them so the agent can analyze them, and export them to HTML, SVG, PDF, animated film or MP4 video. It includes a stdio MCP server with 24 tools, templates for web, presentations, posters, social media and print, and a ~2 MB binary.

It's open source on GitHub: https://github.com/PixelCode25/blood-frame
```

## Blood community / Discord / forums

```text
Hey 👋 I built Blood Frame, a headless design editor written in Blood 0.0.25 (using Blood Browser for render/PDF and bloodmotion for video). It's a JSON document + --json CLI + stdio MCP, with export to HTML/SVG/PDF/film/MP4 and templates.

Repo: https://github.com/PixelCode25/blood-frame

I'd love feedback on how it uses Blood, the binary size, and what's missing to make it more useful for agents. If it helps someone try Blood on a real project, it's open.
```

## Best practices

- Post first in the Blood community and on X; wait 24–48 h before Reddit/HN.
- Always attach the GIF from `docs/demo.gif` or a screenshot exported with the tool.
- Answer comments with concrete data (times, size, current limitations: Linux x86_64 only, requires Blood Browser).
- Don't ask for stars explicitly; do invite people to open issues with ideas.
- Check each subreddit/Discord's rules before posting.
