# Publicaciones para difundir Blood Frame

Regla de oro: mostrar algo concreto (el GIF, un comando, un diseño exportado) y no pedir upvotes. Un post por comunidad, adaptado, sin spamear.

## X / Twitter (hilo corto)

```text
Presenté Blood Frame: un editor de diseño headless para agentes, escrito en Blood.

- Documento JSON versionado (v4)
- CLI --json + MCP por stdio (24 tools)
- Export a HTML, SVG, PDF, film animado y MP4
- Render + inspect para que el agente "vea" lo que hizo
- Binario de ~2 MB, sin cuenta ni nube

Repo: https://github.com/PixelCode25/blood-frame

[adjuntar docs/demo.gif]
```

Hilo de seguimiento (opcional):

```text
Probalo en un minuto (Linux x86_64):

curl -fsSL https://raw.githubusercontent.com/PixelCode25/blood-frame/main/scripts/install.sh | bash
bloodframe init demo --template landing --json
cd demo && bloodframe render --json

Requiere Blood Browser para PNG/PDF y bloodmotion para video.
```

## Reddit — r/mcp o r/LocalLLaMA (inglés, tono sobrio)

Título: **Blood Frame – a ~2 MB headless design editor with a stdio MCP server (24 tools), JSON files and HTML/SVG/PDF/video export**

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

Título: **Show HN: Blood Frame – Headless design editor for agents (~2 MB, JSON + MCP)**

```text
Hi HN,

Blood Frame is a headless design tool for AI agents and CLI workflows. Instead of a canvas app, the design is a versioned JSON document; commands render it to HTML/SVG/PDF/film/MP4 and return layout metrics so an agent can check its own work.

It is written in Blood (a pre-alpha language) and the CLI binary is ~2 MB. The MCP server exposes 24 tools over stdio. There are templates for web, presentations, posters, social and A4 print, plus a deterministic fixture used for regression tests.

It's early (v0.1.0), but the core loop works: init a template, add/edit nodes or batch changes, lint, render/inspect, export.

Repo: https://github.com/PixelCode25/blood-frame

I'd love feedback on the document schema, the agent workflow and what export targets or node types are missing.
```

## LinkedIn (español)

```text
Publicamos Blood Frame, un editor de diseño headless pensado para agentes de IA y automatización.

Permite crear y editar diseños desde la terminal (documento JSON versionado), renderizarlos para que el agente los analice, y exportarlos a HTML, SVG, PDF, film animado o video MP4. Incluye servidor MCP por stdio con 24 herramientas, plantillas para web, presentaciones, carteles, redes e impresión, y un binario de ~2 MB.

Es open source y está en GitHub: https://github.com/PixelCode25/blood-frame
```

## Comunidad de Blood / Discord / foros

```text
Hola 👋 Armé Blood Frame, un editor de diseño headless escrito en Blood 0.0.25 (usando Blood Browser para render/PDF y bloodmotion para video). Es un documento JSON + CLI --json + MCP por stdio, con export a HTML/SVG/PDF/film/MP4 y plantillas.

Repo: https://github.com/PixelCode25/blood-frame

Me interesa feedback sobre el uso de Blood, el tamaño del binario y qué le falta para ser útil desde agentes. Si a alguien le sirve para probar Blood en un proyecto real, está abierto.
```

## Buenas prácticas

- Publicar primero en la comunidad de Blood y en X; esperar 24–48 h antes de Reddit/HN.
- Adjuntar siempre el GIF de `docs/demo.gif` o una captura exportada por la herramienta.
- Responder comentarios con datos concretos (tiempos, tamaño, limitaciones actuales: solo Linux x86_64, requiere Blood Browser).
- No pedir estrellas de forma explícita; sí invitar a abrir issues con ideas.
- Revisar las reglas de cada subreddit/discord antes de postear.
