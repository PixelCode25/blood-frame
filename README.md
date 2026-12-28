# Lienzo

> **Nombre provisional** (se puede cambiar; ver `CONTEXTO.md`). Directorio: `~/Documents/Programación/Otros Proyectos/Lienzo`.

Editor de diseño **headless** (sin ventana) pensado para que lo controlen agentes de IA: los agentes crean y editan el diseño, reciben imágenes e información de layout para analizar visualmente el resultado, y el usuario puede ver lo producido con un visor simple. Escrito en **Blood**, con el objetivo de ser lo más liviano posible en RAM, almacenamiento y procesador.

Proyecto independiente del resto (no forma parte de «Trabajo Terrenos» ni de Quartz).

## Estado

**F0, F1, F2, F3 y F4 (esquema v2 + fuentes/estilos/grid + fixture terrenos) completos** en Blood 0.0.25; render con Blood Browser 0.1.10 (ver `docs/notas/F0-spike.md`). Hay CLI con `--json` y errores uniformes, **esquema v2** documentado en `docs/ARQUITECTURA.md` (parse acepta v1 y lo guarda como v2), tokens, fuentes `@font-face`, estilos con nombre, layout `grid`, `batch` transaccional, `undo`/`redo`, `lint`, `diff` (docs y PNG), `snapshot`/`verify`, `export --html`, servidor **MCP por stdio** (19 herramientas) y visor local `serve` con auto-recarga. Fixtures `fixtures/demo/` y `fixtures/terrenos/` (56 nodos, fuentes variables reales, golden HTML/inspect/PNG determinista), 21 tests unitarios e integración completa F1–F4. Binario de la CLI ≈ 1,45 MiB; `serve` ocioso ≈ 3,3 MB de RSS. Sin remoto en git todavía.

## Uso rápido

```bash
blood build -o lienzo                       # compila la CLI
./lienzo init demo --name "Mi diseño" --json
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
./lienzo serve --port 4173                  # visor con auto-recarga
./lienzo mcp                                # servidor MCP por stdio
blood test                                  # tests unitarios (21)
bash tests/integration.sh                   # integración F1 + F2 + F3 + F4
```

El documento (`doc.json`), el esquema v2 (fuentes, estilos, grid, pos, borde, sombra, min/max), los comandos, los formatos de `inspect.json`, `batch`, `lint`, `diff`, `snapshot`/`verify`, MCP y `serve` están descritos en `docs/ARQUITECTURA.md`. El fixture de terrenos, la comparación contra Lunacy y las mediciones están en `docs/notas/F4-terrenos.md`.

## Documentos

| Archivo | Qué contiene |
|---|---|
| `AGENTS.md` | Reglas para agentes que trabajen en este repo (leer antes de tocar nada). |
| `CONTEXTO.md` | Documento maestro: origen, requisitos, decisiones, estado, pendientes y registro de novedades. |
| `docs/INVESTIGACION-BLOOD.md` | Lo investigado sobre Blood y Blood Browser (con fuentes y límites). |
| `docs/ARQUITECTURA.md` | Esquema v2 implementado, módulos, comandos F1–F4, formatos y decisiones técnicas. |
| `docs/PLAN.md` | Fases, criterios de aceptación, riesgos y estado del plan. |
| `docs/notas/F0-spike.md` | Resultado del spike F0: versiones instaladas, mediciones de tiempo/RAM/peso y fidelidad contra Brave. |
| `docs/notas/F4-terrenos.md` | Fixture terrenos, comparación con el preview de Lunacy, desvíos, lint/inspect, mediciones y cómo reproducir. |