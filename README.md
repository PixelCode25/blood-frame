# Lienzo

> **Nombre provisional** (se puede cambiar; ver `CONTEXTO.md`). Directorio: `~/Documents/Programación/Otros Proyectos/Lienzo`.

Editor de diseño **headless** (sin ventana) pensado para que lo controlen agentes de IA: los agentes crean y editan el diseño, reciben imágenes e información de layout para analizar visualmente el resultado, y el usuario puede ver lo producido con un visor simple. Escrito en **Blood**, con el objetivo de ser lo más liviano posible en RAM, almacenamiento y procesador.

Proyecto independiente del resto (no forma parte de «Trabajo Terrenos» ni de Quartz).

## Estado

**F0, F1, F2 y F3 completos (MCP + visor + export + observe/render parcial) implementados** en Blood 0.0.25; render con Blood Browser 0.1.10 (ver `docs/notas/F0-spike.md`). Hay CLI con `--json` y errores uniformes, esquema v1 documentado en `docs/ARQUITECTURA.md`, edición de tokens, `batch` transaccional, `undo`/`redo`, `lint`, `diff` (docs y PNG), `snapshot`/`verify`, `export --html`, servidor **MCP por stdio** (19 herramientas) y visor local `serve` con auto-recarga. Fixture `fixtures/demo/`, 17 tests unitarios y prueba de integración completa. Binario de la CLI ≈ 1,35 MB; `serve` ocioso ≈ 3 MB de RSS. Incluye `observe` y `render --node/--region/--scale`. Sin remoto en git todavía.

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
blood test                                  # tests unitarios (17)
bash tests/integration.sh                   # integración F1 + F2 + F3
```

El documento (`doc.json`), el esquema v1, los comandos, los formatos de `inspect.json`, `batch`, `lint`, `diff`, `snapshot`/`verify`, MCP y `serve` están descritos en `docs/ARQUITECTURA.md`.

## Documentos

| Archivo | Qué contiene |
|---|---|
| `AGENTS.md` | Reglas para agentes que trabajen en este repo (leer antes de tocar nada). |
| `CONTEXTO.md` | Documento maestro: origen, requisitos, decisiones, estado, pendientes y registro de novedades. |
| `docs/INVESTIGACION-BLOOD.md` | Lo investigado sobre Blood y Blood Browser (con fuentes y límites). |
| `docs/ARQUITECTURA.md` | Esquema v1 implementado, módulos, comandos F1/F2/F3, formatos y decisiones técnicas. |
| `docs/PLAN.md` | Fases, criterios de aceptación, riesgos y estado del plan. |
| `docs/notas/F0-spike.md` | Resultado del spike F0: versiones instaladas, mediciones de tiempo/RAM/peso y fidelidad contra Brave. |