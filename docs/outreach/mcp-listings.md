# Listings and discovery

Status as of 2026-12-29. Repo: https://github.com/PixelCode25/blood-frame · MCP: `bloodframe mcp` (stdio, 24 tools).

## GitHub metadata (already applied)

- **Description:** Headless design editor in Blood for agents: `--json` CLI, stdio MCP, HTML/PNG/SVG/PDF/film/video export.
- **Topics:** `mcp`, `mcp-server`, `ai-agents`, `design-tool`, `headless`, `cli`, `blood`, `blood-lang`, `svg`, `pdf`, `design-automation`, `agent-tools`, `json-schema`, `layout-engine`, `figma-alternative`, `no-cloud`.
- **Social preview:** upload `docs/social-preview.png` manually under *Settings → General → Social preview* (the GitHub API cannot set it).
- **Homepage:** link to the release or the repo URL.

## Glama (automatic with `glama.json`)

The repo has `glama.json` at the root with `maintainers: ["PixelCode25"]`, which allows claiming/editing the listing on Glama. Glama also indexes via crawler.

- Listing: https://glama.ai/mcp/servers/PixelCode25/blood-frame
- *Add Server* button: https://glama.ai/mcp/servers (search for "Add Server" or "Submit")
- Once the listing exists, add the Glama badge and a short section to the README:

```markdown
## MCP on Glama

[![Blood Frame MCP server](https://glama.ai/mcp/servers/PixelCode25/blood-frame/badges/score.svg)](https://glama.ai/mcp/servers/PixelCode25/blood-frame)

You can see the tools and quality score on Glama, or try the server online with [MCP Inspector](https://glama.ai/mcp/inspector).
```

**`awesome-mcp-servers` requirement:** the PR must include the Glama backlink in the README (the badge above). Do it after the listing exists.

## awesome-mcp-servers (PR)

File: `README.md`, section **📐 Architecture & Design** (around line 464), alphabetical order. Entry ready to paste (replace the badge if Glama hasn't generated it yet):

```markdown
- [PixelCode25/blood-frame](https://github.com/PixelCode25/blood-frame) [![PixelCode25/blood-frame MCP server](https://glama.ai/mcp/servers/PixelCode25/blood-frame/badges/score.svg)](https://glama.ai/mcp/servers/PixelCode25/blood-frame) 📇 🏠 🐧 - Headless design editor in Blood for AI agents: JSON document, CLI `--json`, stdio MCP (24 tools), deterministic render/inspect, lint, diff, and export to HTML, SVG, PDF, animated film and MP4 video. ~2 MB binary.
```

- PR title: `Add Blood Frame MCP server`
- PR description:

```markdown
Adds Blood Frame, a headless design editor with a stdio MCP server (24 tools) for creating and exporting designs from JSON documents.

- Repo: https://github.com/PixelCode25/blood-frame
- Glama listing / backlink: https://glama.ai/mcp/servers/PixelCode25/blood-frame (badge added in the README)
- Install: prebuilt Linux x86_64 binary in Releases or build with Blood 0.0.25
- Transport: local stdio (`bloodframe mcp`); no API keys or accounts required
```

## mcpservers.org (form)

https://mcpservers.org/submit (free; review ~2 weeks).

- **Server Name:** Blood Frame
- **GitHub URL:** https://github.com/PixelCode25/blood-frame
- **Description:** Headless design editor for AI agents: create and edit designs from a versioned JSON document and export HTML, SVG, PDF, film and MP4. CLI with `--json` and stdio MCP server with 24 tools. ~2 MB binary, no account or cloud required.
- **Category:** Design / Developer Tools
- **Install:** `curl -fsSL https://raw.githubusercontent.com/PixelCode25/blood-frame/main/scripts/install.sh | bash` (Linux x86_64) or build from source with Blood 0.0.25.
- **Transport:** stdio (`bloodframe mcp`).

## Smithery / Arcade

https://smithery.ai/new (web dashboard) or `smithery mcp publish` if it accepts local binaries. Since the server isn't npm, it's best to publish an **MCPB** or use the local server option with the `bloodframe mcp` command. If the platform only accepts npm packages, leave it pending until an npm wrapper is published.

## mcp.so

Form at https://mcp.so/submit (check if it costs; as of 2026-12 there are free/paid options). Same data as above. Paid directories (standard mcp.so, Launch Boost) are not necessary to start.

## PulseMCP and others

- PulseMCP: https://www.pulsemcp.com/submit (free) — same data.
- Official MCP registry: https://modelcontextprotocol.io/registry — requires publishing a package first (npm/PyPI/MCPB/OCI) named `io.github.PixelCode25/blood-frame`; left for when there's an npm wrapper or an `.mcpb` asset in Releases.
- Guides that list directories: https://agentatlas.dev/where-to-list-mcp-server/ and https://dynomapper.com/blog/ai/mcp-server-directories/.

## Publishing checklist

- [x] README with demo GIF, install, MCP, templates, export and comparison.
- [x] Icon in `assets/icon/` + `docs/social-preview.png`.
- [x] `glama.json` at the root.
- [x] `scripts/install.sh` script tested.
- [x] GitHub description and topics.
- [ ] Upload social preview in Settings (manual).
- [ ] Verify the Glama listing and add the badge to the README.
- [ ] PR to `punkpeye/awesome-mcp-servers` (after the badge).
- [ ] mcpservers.org and PulseMCP forms.
