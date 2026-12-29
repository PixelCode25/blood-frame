# Listados y descubrimiento

Estado al 2026-12-29. Repo: https://github.com/PixelCode25/blood-frame · MCP: `bloodframe mcp` (stdio, 24 herramientas).

## Metadatos de GitHub (ya aplicados)

- **Descripción:** Editor de diseño headless en Blood para agentes: CLI `--json`, MCP por stdio, export HTML/PNG/SVG/PDF/film/video.
- **Topics:** `mcp`, `mcp-server`, `ai-agents`, `design-tool`, `headless`, `cli`, `blood`, `blood-lang`, `svg`, `pdf`, `design-automation`, `agent-tools`, `json-schema`, `layout-engine`, `figma-alternative`, `no-cloud`.
- **Social preview:** subir manualmente `docs/social-preview.png` en *Settings → General → Social preview* (la API de GitHub no permite setearla).
- **Homepage:** el link a la release o la URL del repo.

## Glama (automático con `glama.json`)

El repo tiene `glama.json` en la raíz con `maintainers: ["PixelCode25"]`, que permite reclamar/editar la ficha en Glama. Glama también indexa por crawler.

- Ficha: https://glama.ai/mcp/servers/PixelCode25/blood-frame
- Botón *Add Server*: https://glama.ai/mcp/servers (buscar "Add Server" o "Submit")
- Cuando la ficha exista, agregar al README el badge de Glama y una sección corta:

```markdown
## MCP en Glama

[![Blood Frame MCP server](https://glama.ai/mcp/servers/PixelCode25/blood-frame/badges/score.svg)](https://glama.ai/mcp/servers/PixelCode25/blood-frame)

Podés ver las herramientas y el puntaje de calidad en Glama, o probar el servidor online con [MCP Inspector](https://glama.ai/mcp/inspector).
```

**Requisito de `awesome-mcp-servers`:** el PR debe incluir el backlink a Glama en el README (el badge de arriba). Hacerlo después de que la ficha exista.

## awesome-mcp-servers (PR)

Archivo: `README.md`, sección **📐 Architecture & Design** (alrededor de la línea 464), orden alfabético. Entrada lista para pegar (reemplazar el badge si Glama aún no lo generó):

```markdown
- [PixelCode25/blood-frame](https://github.com/PixelCode25/blood-frame) [![PixelCode25/blood-frame MCP server](https://glama.ai/mcp/servers/PixelCode25/blood-frame/badges/score.svg)](https://glama.ai/mcp/servers/PixelCode25/blood-frame) 📇 🏠 🐧 - Headless design editor in Blood for AI agents: JSON document, CLI `--json`, stdio MCP (24 tools), deterministic render/inspect, lint, diff, and export to HTML, SVG, PDF, animated film and MP4 video. ~2 MB binary.
```

- Título del PR: `Add Blood Frame MCP server`
- Descripción del PR:

```markdown
Adds Blood Frame, a headless design editor with a stdio MCP server (24 tools) for creating and exporting designs from JSON documents.

- Repo: https://github.com/PixelCode25/blood-frame
- Glama listing / backlink: https://glama.ai/mcp/servers/PixelCode25/blood-frame (badge added in the README)
- Install: prebuilt Linux x86_64 binary in Releases or build with Blood 0.0.25
- Transport: local stdio (`bloodframe mcp`); no API keys or accounts required
```

## mcpservers.org (formulario)

https://mcpservers.org/submit (gratuito; revisión ~2 semanas).

- **Server Name:** Blood Frame
- **GitHub URL:** https://github.com/PixelCode25/blood-frame
- **Description:** Headless design editor for AI agents: create and edit designs from a versioned JSON document and export HTML, SVG, PDF, film and MP4. CLI with `--json` and stdio MCP server with 24 tools. ~2 MB binary, no account or cloud required.
- **Category:** Design / Developer Tools
- **Install:** `curl -fsSL https://raw.githubusercontent.com/PixelCode25/blood-frame/main/scripts/install.sh | bash` (Linux x86_64) or build from source with Blood 0.0.25.
- **Transport:** stdio (`bloodframe mcp`).

## Smithery / Arcade

https://smithery.ai/new (dashboard web) o `smithery mcp publish` si acepta binarios locales. Como el servidor no es npm, conviene publicar un **MCPB** o usar la opción de servidor local con comando `bloodframe mcp`. Si la plataforma solo acepta paquetes npm, dejar pendiente hasta publicar un wrapper npm.

## mcp.so

Formulario en https://mcp.so/submit (revisar si tiene costo; al 2026-12 hay opciones gratuitas/pagas). Mismos datos que arriba. Los directorios pagos (mcp.so estándar, Launch Boost) no son necesarios para empezar.

## PulseMCP y otros

- PulseMCP: https://www.pulsemcp.com/submit (gratis) — mismos datos.
- Registro oficial MCP: https://modelcontextprotocol.io/registry — requiere publicar antes un paquete (npm/PyPI/MCPB/OCI) con el nombre `io.github.PixelCode25/blood-frame`; queda para cuando haya un wrapper npm o un asset `.mcpb` en Releases.
- Guías que listan directorios: https://agentatlas.dev/where-to-list-mcp-server/ y https://dynomapper.com/blog/ai/mcp-server-directories/.

## Checklist de publicación

- [x] README con demo GIF, instalación, MCP, plantillas, export y comparación.
- [x] Icono en `assets/icon/` + `docs/social-preview.png`.
- [x] `glama.json` en la raíz.
- [x] Script `scripts/install.sh` probado.
- [x] Descripción y topics de GitHub.
- [ ] Subir social preview en Settings (manual).
- [ ] Verificar ficha de Glama y agregar badge al README.
- [ ] PR a `punkpeye/awesome-mcp-servers` (después del badge).
- [ ] Formulario de mcpservers.org y PulseMCP.
