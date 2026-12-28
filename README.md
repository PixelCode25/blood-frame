# Lienzo

> **Nombre provisional** (se puede cambiar; ver `CONTEXTO.md`). Directorio: `~/Documents/Programación/Otros Proyectos/Lienzo`.

Editor de diseño **headless** (sin ventana) pensado para que lo controlen agentes de IA: los agentes crean y editan el diseño, reciben imágenes e información de layout para analizar visualmente el resultado, y el usuario puede ver lo producido con un visor simple. Escrito en **Blood**, con el objetivo de ser lo más liviano posible en RAM, almacenamiento y procesador.

Proyecto independiente del resto (no forma parte de «Trabajo Terrenos» ni de Quartz).

## Estado

**F1 (documento + render + inspect) implementado** en Blood 0.0.25; F0 validó Blood Browser 0.1.10 (ver `docs/notas/F0-spike.md`). Hay CLI con `--json`, esquema v1 documentado en `docs/ARQUITECTURA.md`, fixture `fixtures/demo/` y tests. Sin MCP, visor ni remoto en git todavía.

## Uso rápido

```bash
blood build -o lienzo                       # compila la CLI
./lienzo init demo --name "Mi diseño" --json
./lienzo node add p_1 '{"type":"text","text":"Hola","size":32,"color":"#111"}' --json
./lienzo doc validate --json
./lienzo render --json                      # out/render/index.html + PNGs
./lienzo inspect --json                     # out/inspect.json con cajas y alertas
blood test                                  # tests unitarios
bash tests/integration.sh                   # integración con fixtures/demo
```

El documento (`doc.json`), el esquema v1, los comandos y el formato de `inspect.json` están descritos en `docs/ARQUITECTURA.md`.

## Documentos

| Archivo | Qué contiene |
|---|---|
| `AGENTS.md` | Reglas para agentes que trabajen en este repo (leer antes de tocar nada). |
| `CONTEXTO.md` | Documento maestro: origen, requisitos, decisiones, estado, pendientes y registro de novedades. |
| `docs/INVESTIGACION-BLOOD.md` | Lo investigado sobre Blood y Blood Browser (con fuentes y límites). |
| `docs/ARQUITECTURA.md` | Esquema v1 implementado, módulos, comandos, formatos de `render` e `inspect` y decisiones técnicas. |
| `docs/PLAN.md` | Fases, criterios de aceptación, riesgos y lista del spike inicial. |
| `docs/notas/F0-spike.md` | Resultado del spike F0: versiones instaladas, mediciones de tiempo/RAM/peso y fidelidad contra Brave. |