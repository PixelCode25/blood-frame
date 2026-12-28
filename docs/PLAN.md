# Plan de trabajo — Lienzo

> Estado al 2026-12-28: **F0 ejecutado** (`docs/notas/F0-spike.md`), **F1 implementado**, **F2 implementado** y **F3 (núcleo: MCP + visor + export) implementado**. Próximo: extras de F3 y F4.

## F0 — Spike de validación (primero de todo)

Objetivo: saber si Blood + Blood Browser sirven para el render y con cuánta fidelidad, peso y velocidad.

1. Pedir permiso al usuario para instalar Blood y Blood Browser (no se instaló nada aún).
2. Instalar: Blood (`https://blood-lang.org/install.sh`) y Blood Browser (`npx -y @context-dot-dev/blood-browser` o su `install.sh`). Anotar versiones.
3. Probar con un diseño real: usar `~/Documents/Programación/Encargos/Trabajo Terrenos/web/dist/index.html` o una página mínima de prueba con stack, grid, sombras, gradientes, `border-radius`, fuentes propias (`@font-face`), imágenes webp y texto largo.
4. Medir: `blood-browser screenshot` a 1440 y 390; tiempo de arranque y de captura; pico de RAM; tamaño en disco; `blood-browser eval` con `getBoundingClientRect` y `scrollHeight`; comparar la captura con la que ya existe hecha con Brave (`/tmp/opencode/review2/pub_1440.png` puede servir de referencia si sigue en el equipo).
5. Probar también un «hola mundo» en Blood con `blood new`, `blood check`, `blood run` para confirmar que compila en este equipo (Linux x86-64, revisar requisitos: glibc, Clang 16+).
6. Entregable: nota `docs/notas/F0-spike.md` con versiones, mediciones, capturas y recomendación: subproceso vs. embebido, fidelidad aceptable o no.

**Criterio de salida:** captura legible, fiel al diseño de prueba (diferencias anotadas) y consumo bajo (idealmente < 100 MB de RAM y < 100 ms por captura en página liviana).

**Estado: HECHO (2026-12-28).** Blood 0.0.25 y Blood Browser 0.1.10 instalados. Mini página: ~45 ms y ~29 MB. Terrenos viewport 1440: 0,35 s y 64 MB; full-page: 1,9 s y 99,5 MB. Fidelidad: 0,42 % de píxeles distintos a 1440 y 0,12 % a 390, sin fallas de layout. Recomendación: Blood Browser como subproceso. Detalle en `docs/notas/F0-spike.md`.

## F1 — Documento + render + inspect

- Esquema v1 del documento (frame, rect, text, image, group; stack layout; tokens; assets).
- CLI `init`, `doc validate`, `node add/update/remove`, `render`.
- Compilador documento → HTML/CSS.
- `inspect` básico: cajas, desbordes, estilos computados, imágenes faltantes.
- Test mínimo: documento de ejemplo de 2 frames renderiza y el JSON de inspect coincide con las cajas esperadas.

**Estado: HECHO (2026-12-28).** Implementado en `src/{model,html,backend,cli}.blood`, fixture en `fixtures/demo/` (1 página, 2 frames, 8 nodos, 0 alertas), tests unitarios y `tests/integration.sh`. Detalle del esquema y formatos en `docs/ARQUITECTURA.md`.

## F2 — Edición por lotes, diff y snapshots

- `batch` transaccional con rollback; historial/undo.
- `diff` semántico y de píxeles; `snapshot`/`verify`.
- `lint` básico (desbordes, solapamientos, contraste, fuentes).
- Formato canónico del JSON y tests de determinismo (mismo hash).

**Estado: HECHO (2026-12-28).** Implementado en `src/{batch,history,lint,png,diff}.blood` + CLI y tests (`batch_tests`, `png_tests`, `diff_tests`, `model_tests`). `batch` es transaccional con error `{kind:"batch",index,op}` (index base 1); `undo`/`redo` en `.lienzo/history`; `diff` de docs y de PNG (con `--diff`); `snapshot`/`verify` en `out/snapshots/<name>/` y `out/verify/` con tolerancia de píxeles; `lint` estático detecta contraste WCAG, texto vacío e imagen faltante (los desbordes siguen en `inspect`); `export --html` autocontenido; determinismo del JSON canónico verificado en integración. Tests: 17 unitarios y `tests/integration.sh` completo.

## F3 — Agentes y visor

- Servidor MCP (stdio) con las herramientas de `docs/ARQUITECTURA.md`.
- `render` por nodo/región/escala; `observe` (render + inspect juntos).
- Visor local `serve` con auto-recarga; `export --html` estático.

**Estado: HECHO el núcleo (2026-12-28); quedan extras.** Implementado: `src/mcp.blood` (JSON-RPC 2.0 por stdio, 18 herramientas que reutilizan la CLI), `src/serve.blood` (visor HTTP local con `/`, `/__state`, `/assets/*`, `/render/*`, auto-recarga por polling cada 600 ms, guard de rutas) y `export --html` (desde F2). Integración cubre handshake MCP, tools/call, errores JSON-RPC, serve con assets/render/auto-recarga y bloqueo de `..`. Pendiente de F3: `observe` (render + inspect juntos), `render` por nodo/región/escala (`--node`, `--region`, `--scale`) y sus herramientas MCP equivalentes.

## F4 — Fidelidad y caso real

- Grid y restricciones; estilos reutilizables y tokens completos.
- Fuentes propias (Fraunces/Inter) y fallback.
- Armar como fixture una parte del diseño de terrenos (especificación en `~/Documents/Programación/Encargos/Trabajo Terrenos/diseno/fuente/SPEC.md`) y comparar contra las vistas previas de Lunacy (`preview-desktop.png`, `preview-mobile.png`).
- Tests dorados por fixture.

## F5 — Extras

- Export SVG y PDF; iconos/SVG; más tipos de nodo; plantillas; integración con el flujo de trabajo del usuario (por ejemplo, alimentar `bloodmotion` con el HTML generado).

## Riesgos y mitigaciones

| Riesgo | Impacto | Mitigación |
|---|---|---|
| Blood está en pre-alpha y cambia sin compatibilidad | Alto | Fijar versión en `package.blood`/`package.lock`; cambios pequeños; `blood check`/`blood test` frecuentes. |
| Fidelidad de Blood Browser «no igual a Chrome» | Alto | Medir en F0; si no alcanza: embeber paquetes del motor, aportar al proyecto o usar otro backend tras la interfaz. |
| Faltan librerías de fuentes/JSON/HTTP maduras en Blood | Medio | `http`, `image`, `svg`, `diff`, `mcp` (early) ya existen; lo que falte, paquete propio chico o FFI. |
| Acoplamiento al renderizador | Medio | Interfaz `RenderBackend`; el HTML/CSS generado es entregable por sí mismo. |
| Tiempo de desarrollo por aprender Blood | Medio | `blood guide`, `blood map`, skill oficial; empezar por F1 acotado. |
| Peso (objetivo «liviano») | Medio | Medir en cada fase: tamaño del binario, RAM pico, tiempo por comando. Al cerrar F2/F3: binario ≈ 1,35 MB, `serve` ocioso ≈ 3 MB RSS, comandos comunes ≈ 1 ms. |
| Windows sin soporte completo | Bajo | Desarrollo y uso en Linux (este equipo); revisar después. |