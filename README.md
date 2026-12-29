# Blood Frame

> Editor de diseño headless en Blood, pensado para agentes. Ver `CONTEXTO.md` y `docs/ARQUITECTURA.md`.

Editor de diseño **general y headless** (sin ventana) para **web/apps, presentaciones, carteles, redes e impresión**, pensado para que lo controlen agentes de IA: los agentes crean y editan el diseño, reciben imágenes e información de layout para analizar visualmente el resultado, y el usuario puede ver lo producido con un visor simple. Escrito en **Blood**, con el objetivo de ser lo más liviano posible en RAM, almacenamiento y procesador.


## Estado

**F0 a F7 (esquema v4 + fidelidad, animación, video, renderer compartido y alcance general: web, presentaciones, carteles e impresión) completos** en Blood 0.0.25; render con Blood Browser 0.1.10 (ver `docs/notas/F0-spike.md`). Hay CLI con `--json` y errores uniformes, **esquema v4** documentado en `docs/ARQUITECTURA.md` (parse acepta v1–v4 y los guarda como v4), tokens, fuentes `@font-face`, estilos con nombre, layout `grid`, nodos `ellipse`, `icon` (SVG tintado con `fill`) y `path` (curvas SVG), `letter_spacing`, medidas decimales, gradientes CSS, `batch` transaccional, `undo`/`redo`, `lint`, `diff` (docs y PNG), `snapshot`/`verify`, `export --html|--pdf|--svg|--film|--video`, animaciones por timeline en los films, plantillas `blank`/`landing`/`slide`/`deck`/`poster`/`social`/`a4` (`template list` con categoría y páginas, `init --template`), servidor **MCP por stdio** (24 herramientas), visor local `serve` con auto-recarga y renderer compartido opcional con `BLOODFRAME_RENDERER`. Fixtures `fixtures/demo/` y `fixtures/terrenos/` (57 nodos, fuentes variables reales, iconos Material Icons con licencia, golden HTML/inspect/PNG determinista), 25 tests unitarios e integración completa F1–F7. Binario de la CLI ≈ 1,92 MB; `serve` ocioso ≈ 3,3 MB de RSS. Listo para publicar en GitHub.

## Uso rápido

```bash
blood build -o bloodframe                       # compila la CLI
./bloodframe init demo --name "Mi diseño" --json
./bloodframe init charla --template deck --json      # plantillas: blank, landing, slide, deck, poster, social, a4
./bloodframe init pieza --template social --json     # pieza 1080x1080 para redes
./bloodframe init afiche --template a4 --json        # A4 vertical 1240x1754 (150 ppp)
./bloodframe template list --json
./bloodframe node add p_1 '{"type":"text","text":"Hola","size":32,"color":"#111"}' --json
./bloodframe doc validate --json
./bloodframe render --json                      # out/render/index.html + PNGs
./bloodframe observe --json                     # render + inspect en una pasada
./bloodframe render --node t_title --scale 2 --json   # PNG solo del nodo
./bloodframe render --region 0,0,320,200 --json        # recorte de la captura
./bloodframe inspect --json                     # out/inspect.json con cajas y alertas
./bloodframe lint --json                        # contraste, texto vacío, imagen faltante
./bloodframe snapshot base --json               # out/snapshots/base/...
./bloodframe verify base --json                 # compara doc + inspect + PNG
./bloodframe export --html dist --json          # index.html + assets/ autocontenido
./bloodframe export --svg svg-out --json        # una página por SVG nativo + assets/
./bloodframe export --pdf pdf-out --json        # una página por PDF (Blood Browser)
./bloodframe export --film film-out --duration 3 --json   # HTML HyperFrames-style con timeline animada
./bloodframe export --video film.mp4 --fps 30 --quality high --json   # renderiza el film con bloodmotion
BLOODFRAME_RENDERER=http://127.0.0.1:9333 ./bloodframe observe --json    # reutiliza un blood-browser serve
./bloodframe serve --port 4173                  # visor con auto-recarga
./bloodframe mcp                                # servidor MCP por stdio (24 tools)
blood test                                  # tests unitarios (25)
bash tests/integration.sh                   # integración F1 a F7
```

El documento (`doc.json`), el esquema v4 (medidas decimales, gradientes, `path`, `animations`, fuentes, estilos, grid, pos, borde, sombra, min/max, `icon`, `ellipse`, `letter_spacing`), los comandos, los formatos de `inspect.json`, `batch`, `lint`, `diff`, `snapshot`/`verify`, export, plantillas por formato, MCP y `serve` están descritos en `docs/ARQUITECTURA.md`. El fixture de terrenos, la comparación contra Lunacy y las mediciones están en `docs/notas/F4-terrenos.md`; el cierre de F5 (export, plantillas, iconos y mediciones) en `docs/notas/F5-export.md`; el cierre de F6 (fidelidad, animación, video y renderer compartido) en `docs/notas/F6-fidelidad-animacion.md`; el cierre de F7 (alcance general y catálogo de plantillas) en `docs/notas/F7-formatos.md`.

## Documentos

| Archivo | Qué contiene |
|---|---|
| `AGENTS.md` | Reglas para agentes que trabajen en este repo (leer antes de tocar nada). |
| `CONTEXTO.md` | Documento maestro: origen, requisitos, decisiones, estado, pendientes y registro de novedades. |
| `docs/INVESTIGACION-BLOOD.md` | Lo investigado sobre Blood y Blood Browser (con fuentes y límites). |
| `docs/ARQUITECTURA.md` | Esquema v4 implementado, módulos, comandos F1–F7, formatos y decisiones técnicas. |
| `docs/PLAN.md` | Fases, criterios de aceptación, riesgos y estado del plan. |
| `docs/notas/F0-spike.md` | Resultado del spike F0: versiones instaladas, mediciones de tiempo/RAM/peso y fidelidad contra Brave. |
| `docs/notas/F4-terrenos.md` | Fixture terrenos, comparación con el preview de Lunacy, desvíos, lint/inspect, mediciones y cómo reproducir (con banner de los cambios de F5). |
| `docs/notas/F5-export.md` | Cierre de F5: esquema v3, export SVG/PDF/film, plantillas, iconos y licencia, fixture migrado y mediciones. |
| `docs/notas/F6-fidelidad-animacion.md` | Cierre de F6: esquema v4, decimales/gradientes/curvas, timeline, video con bloodmotion, renderer compartido y mediciones. |
| `docs/notas/F7-formatos.md` | Cierre de F7: alcance general (web, presentación, cartel, redes, impresión), catálogo de plantillas y mediciones. |