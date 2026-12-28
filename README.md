# Lienzo

> **Nombre provisional** (se puede cambiar; ver `CONTEXTO.md`). Directorio: `~/Documents/Programación/Otros Proyectos/Lienzo`.

Editor de diseño **headless** (sin ventana) pensado para que lo controlen agentes de IA: los agentes crean y editan el diseño, reciben imágenes e información de layout para analizar visualmente el resultado, y el usuario puede ver lo producido con un visor simple. Escrito en **Blood**, con el objetivo de ser lo más liviano posible en RAM, almacenamiento y procesador.

Proyecto independiente del resto (no forma parte de «Trabajo Terrenos» ni de Quartz).

## Estado

**F0, F1, F2, F3, F4 y F5 (esquema v3 + export SVG/PDF/film + plantillas + iconos) completos** en Blood 0.0.25; render con Blood Browser 0.1.10 (ver `docs/notas/F0-spike.md`). Hay CLI con `--json` y errores uniformes, **esquema v3** documentado en `docs/ARQUITECTURA.md` (parse acepta v1, v2 y v3 y los guarda como v3), tokens, fuentes `@font-face`, estilos con nombre, layout `grid`, nodos `ellipse` e `icon` (SVG tintado con `fill`), `letter_spacing`, `batch` transaccional, `undo`/`redo`, `lint`, `diff` (docs y PNG), `snapshot`/`verify`, `export --html|--pdf|--svg|--film`, plantillas `blank`/`landing`/`slide` (`template list`, `init --template`), servidor **MCP por stdio** (23 herramientas) y visor local `serve` con auto-recarga. Fixtures `fixtures/demo/` y `fixtures/terrenos/` (57 nodos, fuentes variables reales, iconos Material Icons con licencia, golden HTML/inspect/PNG determinista), 23 tests unitarios e integración completa F1–F5. Binario de la CLI ≈ 1,68 MB; `serve` ocioso ≈ 3,3 MB de RSS. Sin remoto en git todavía.

## Uso rápido

```bash
blood build -o lienzo                       # compila la CLI
./lienzo init demo --name "Mi diseño" --json
./lienzo init charla --template slide --json     # plantillas: blank, landing, slide
./lienzo template list --json
./lienzo node add p_1 '{"type":"text","text":"Hola","size":32,"color":"#111"}' --json
./lienzo doc validate --json
./lienzo render --json                      # out/render/index.html + PNGs
./lienzo observe --json                     # render + inspect en una pasada
./lienzo render --node t_title --scale 2 --json   # PNG solo del nodo
./lienzo render --region 0,0,320,200 --json        # recorte de la captura
./lienzo inspect --json                     # out/inspect.json con cajas y alertas
./lienzo lint --json                        # contraste, texto vacío, imagen faltante
./lienzo snapshot base --json               # out/snapshots/base/...
./lienzo verify base --json                 # compara doc + inspect + PNG
./lienzo export --html dist --json          # index.html + assets/ autocontenido
./lienzo export --svg svg-out --json        # una página por SVG nativo + assets/
./lienzo export --pdf pdf-out --json        # una página por PDF (Blood Browser)
./lienzo export --film film-out --duration 3 --json   # HTML estilo HyperFrames para bloodmotion
./lienzo serve --port 4173                  # visor con auto-recarga
./lienzo mcp                                # servidor MCP por stdio (23 tools)
blood test                                  # tests unitarios (23)
bash tests/integration.sh                   # integración F1 a F5
```

El documento (`doc.json`), el esquema v3 (fuentes, estilos, grid, pos, borde, sombra, min/max, `icon`, `ellipse`, `letter_spacing`), los comandos, los formatos de `inspect.json`, `batch`, `lint`, `diff`, `snapshot`/`verify`, export, plantillas, MCP y `serve` están descritos en `docs/ARQUITECTURA.md`. El fixture de terrenos, la comparación contra Lunacy y las mediciones están en `docs/notas/F4-terrenos.md`; el cierre de F5 (export, plantillas, iconos y mediciones) en `docs/notas/F5-export.md`.

## Documentos

| Archivo | Qué contiene |
|---|---|
| `AGENTS.md` | Reglas para agentes que trabajen en este repo (leer antes de tocar nada). |
| `CONTEXTO.md` | Documento maestro: origen, requisitos, decisiones, estado, pendientes y registro de novedades. |
| `docs/INVESTIGACION-BLOOD.md` | Lo investigado sobre Blood y Blood Browser (con fuentes y límites). |
| `docs/ARQUITECTURA.md` | Esquema v3 implementado, módulos, comandos F1–F5, formatos y decisiones técnicas. |
| `docs/PLAN.md` | Fases, criterios de aceptación, riesgos y estado del plan. |
| `docs/notas/F0-spike.md` | Resultado del spike F0: versiones instaladas, mediciones de tiempo/RAM/peso y fidelidad contra Brave. |
| `docs/notas/F4-terrenos.md` | Fixture terrenos, comparación con el preview de Lunacy, desvíos, lint/inspect, mediciones y cómo reproducir (con banner de los cambios de F5). |
| `docs/notas/F5-export.md` | Cierre de F5: esquema v3, export SVG/PDF/film, plantillas, iconos y licencia, fixture migrado y mediciones. |