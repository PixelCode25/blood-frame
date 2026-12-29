# Guion de demo — 30 segundos

Objetivo: mostrar el ciclo completo agente → diseño → render → export sin explicar la arquitectura.

## Preparación

```bash
export PATH="$HOME/.local/bin:$PATH"
export TMPDIR=/tmp/opencode
rm -rf /tmp/bf-video && mkdir -p /tmp/bf-video && cd /tmp/bf-video
```

Grabar pantalla en 1280×720 o 1920×1080, terminal con fuente grande (~18–20 px). Tener `bloodframe` instalado en el PATH.

## Tomas (tiempos totales ~30 s)

| Tiempo | En pantalla | Texto/overlay |
|---|---|---|
| 0–3 s | Icono + título "Blood Frame" | "Editor de diseño headless para agentes" |
| 3–9 s | `bloodframe init demo --template landing --json` y `cd demo` | "Una plantilla, un documento JSON" |
| 9–14 s | `bloodframe node update ...` cambiando título/color | "El agente edita con CLI o MCP" |
| 14–19 s | `bloodframe lint --json` y `bloodframe observe --json` | "Lint + render + inspect: el agente ve lo que hizo" |
| 19–24 s | `bloodframe export --svg out-svg --json` y `bloodframe export --pdf out-pdf --json` | "SVG y PDF por página" |
| 24–28 s | Abrir el SVG o mostrar captura del render | "Web, presentación, cartel, redes e impresión" |
| 28–30 s | Cierre con repo | "github.com/PixelCode25/blood-frame · ~2 MB" |

## Comandos para grabar

```bash
bloodframe init demo --template landing --json
cd demo
bloodframe node update t_title '{"text":"Diseño desde la terminal"}' --json
bloodframe lint --json
bloodframe observe --json
bloodframe export --svg ../out-svg --json
bloodframe export --pdf ../out-pdf --json
# opcional: export --video ../demo.mp4 --fps 30 --quality high --json
```

## Variante con agente real

Si querés grabar a un agente (Claude Code, Cursor, Codex u otro con MCP):

1. Configurar `bloodframe mcp` en el cliente.
2. Pedir: *"Creá una landing para una cafetería de especialidad con la plantilla landing, cambiá colores y textos, corré lint y observe, y exportá SVG y PDF"*.
3. Mostrar el timeline de herramientas MCP ejecutándose y el PNG/SVG resultante.

## Edición

- Cortes directos, sin música fuerte; si usás música, que sea suave y sin letra.
- Subtítulos siempre (muchos ven sin sonido).
- Exportar MP4 1080p para X/LinkedIn y un GIF corto de 5–8 s para el README si hace falta.
