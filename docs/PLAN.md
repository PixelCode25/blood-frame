# Plan de trabajo — Lienzo

> Estado al 2026-12-28: **F0 ejecutado** (`docs/notas/F0-spike.md`), **F1**, **F2**, **F3 completo (MCP + visor + export + observe + render parcial)**, **F4 (esquema v2 + fixture terrenos + fidelidad)**, **F5 (esquema v3 + export SVG/PDF/film + plantillas + iconos)**, **F6 (esquema v4 + decimales/gradientes/curvas + timeline + video + renderer compartido)** y **F7 (alcance general + catálogo de plantillas por formato)** implementados.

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

**Estado: HECHO (2026-12-28).** Implementado: `src/mcp.blood` (JSON-RPC 2.0 por stdio, 19 herramientas que reutilizan la CLI), `src/serve.blood` (visor HTTP local con `/`, `/__state`, `/assets/*`, `/render/*`, auto-recarga por polling cada 600 ms, guard de rutas), `export --html`, `observe` (render + inspect en una pasada) y `render --node/--region/--scale` con sus equivalentes MCP. Integración cubre handshake MCP, tools/call, errores JSON-RPC, observe, node/region/scale, serve con assets/render/auto-recarga y bloqueo de `..`.

## F4 — Fidelidad y caso real

- Grid y restricciones; estilos reutilizables y tokens completos.
- Fuentes propias (Fraunces/Inter) y fallback.
- Armar como fixture una parte del diseño de terrenos (especificación en `~/Documents/Programación/Encargos/Trabajo Terrenos/diseno/fuente/SPEC.md`) y comparar contra las vistas previas de Lunacy (`preview-desktop.png`, `preview-mobile.png`).
- Tests dorados por fixture.

**Estado: HECHO (2026-12-28).** Esquema **v2** (parse lee v1 y normaliza a 2): `fonts` (@font-face con weight/rango y style), `styles` con resolución (`merge_style`/`resolve_tree`), layout `grid` + `cols`, `pad_x/pad_y`, y campos de nodo `stroke/stroke_w`, `shadow`, `italic`, `min/max`, `pos` y `style`. Compilador con `@font-face`, grid, borde, sombra, min/max, posición absoluta, itálica y `font-optical-sizing: none`. Lint suma `font_missing`; diff suma versión, fuentes y estilos; `paeth` corregido a i64. Fixture `fixtures/terrenos/` (header + hero + cinta, 1440×950, 56 nodos, 3 fuentes variables reales, 6 estilos, assets) con **golden** (`index.html`, `inspect.json`, `p_desktop.png`, determinista byte a byte); lint = 26 `contrast` 3.92:1 reales de la paleta (tolerados en la integración), inspect = 1 alerta esperada `overflow_x` en `cinta`. Fidelidad contra el preview de Lunacy y desvíos (sin ícono WhatsApp, sin letter-spacing, decimales redondeados, flechas como texto) en `docs/notas/F4-terrenos.md`. Tests: 21 unitarios; `tests/integration.sh` verde completo (F1–F4). Medido: binario ≈ 1,45 MiB, `validate` ≈ 1,3 ms, `lint` ≈ 1,4 ms, `inspect` ≈ 29 ms / 31 MB, `render` ≈ 155 ms / 40 MB, `serve` ocioso ≈ 3,3 MB RSS.

## F5 — Extras

- Export SVG y PDF; iconos/SVG; más tipos de nodo; plantillas; integración con el flujo de trabajo del usuario (por ejemplo, alimentar `bloodmotion` con el HTML generado).

**Estado: HECHO (2026-12-28).** Esquema **v3** (parse lee v1/v2/v3 y normaliza a 3, validate exige 3): nodos `icon` (SVG en `assets/`, tintado con `fill` vía máscara CSS) y `ellipse`, `letter_spacing` (texto/estilos, milésimas de em, -200..1000), lint `icon_missing`, diff de `letter_spacing`. `export` suma `--svg` (SVG nativo por página, iconos inline, clips y sombras), `--pdf` (Blood Browser PDF) y `--film` (composición HyperFrames-style con un clip por página y `--duration`); mantiene `--html`. Plantillas `blank`/`landing`/`slide` con `template list` e `init --template`. MCP con 23 herramientas (suma `export_pdf`, `export_svg`, `export_film`, `list_templates`). Fixture terrenos migrado a v3 con iconos Material Icons (Apache 2.0, `NOTICE.md` + licencia): 57 nodos, 24 `contrast`, golden regenerado. Tests: 23 unitarios; `tests/integration.sh` verde completo (F1–F5). Medido: binario 1.678.568 B (≈ 1,68 MB), `validate`/`lint`/`template list` ≈ 1 ms, `init --template` ≈ 4 ms, `export --svg/--pdf/--film` del fixture ≈ 34/68/40 ms con pico ≈ 31–33 MB; SVG 22 KB, PDF 218 KB, film HTML 24 KB. Detalle en `docs/notas/F5-export.md`.


## F6 — Fidelidad, animación y video

- Medidas decimales (f64) en nodos, textos y layout; gradientes CSS en `fill`; nodo `path` para curvas SVG con fill/borde.
- Timeline de animaciones en el documento (`animations`: opacity/x/y/scale/rotate, keys, start, duration, ease) y film animado determinista sin GSAP.
- Export `--film` con animaciones y duración extendida si hace falta; `export --video <mp4>` integrado con `bloodmotion` (`--fps`, `--quality`).
- Renderer compartido opcional: `LIENZO_RENDERER=http://127.0.0.1:PORT` reutiliza `blood-browser serve` con assets inlineados; medido contra el modo subproceso.
- Plantilla `poster` (1080×1350) con gradiente, curva, decimales y timeline; MCP `export_video` (24 herramientas).

**Estado: HECHO (2026-12-28).** Esquema **v4** (parse v1–v4→4, validate exige 4). `src/pool.blood` nuevo; `html`/`svg`/`backend`/`cli`/`mcp`/`diff`/`templates` ampliados. Plantilla poster validada y `bloodmotion check` limpio; video MP4 verificado con fotogramas distintos; renderer compartido con PNG e inspect idénticos byte a byte. Tests: 25 unitarios; integración F1–F6 en verde. Binario 1.865.520 B (≈ 1,87 MB); demo con renderer compartido 39 ms en `render`/11,7 ms en `inspect` (subproceso 57/24 ms), terrenos pierde por assets pesados (192 vs 159 ms en `render`). Detalle en `docs/notas/F6-fidelidad-animacion.md`.


## F7 — Alcance general y catálogo de plantillas

- Alcance oficial: web/apps, presentaciones, carteles, redes e impresión con el mismo documento (sin cambios de esquema).
- `template list` con `kind` (`base`, `web`, `presentacion`, `cartel`) y `pages`; orden estable.
- Plantillas nuevas: `deck` (presentación de 3 páginas 1920×1080), `social` (1080×1080) y `a4` (1240×1754, 150 ppp).
- Documentación del alcance y salidas recomendadas por formato.

**Estado: HECHO (2026-12-28).** Esquema sigue en **v4**; fixtures sin cambios. `src/templates.blood` y `src/cli.blood` actualizados; 7 plantillas validan con `lint` limpio e `inspect` sin alertas. Integración F7: deck exporta SVG/PDF/film de 3 clips, social y a4 exportan SVG/PDF con dimensiones correctas. Tests: 25 unitarios; integración F1–F7 en verde. Binario 1.917.104 B (≈ 1,92 MB; +51,6 KB vs F6). Detalle en `docs/notas/F7-formatos.md`.

## Riesgos y mitigaciones

| Riesgo | Impacto | Mitigación |
|---|---|---|
| Blood está en pre-alpha y cambia sin compatibilidad | Alto | Fijar versión en `package.blood`/`package.lock`; cambios pequeños; `blood check`/`blood test` frecuentes. |
| Fidelidad de Blood Browser «no igual a Chrome» | Alto | Medir en F0; si no alcanza: embeber paquetes del motor, aportar al proyecto o usar otro backend tras la interfaz. |
| Faltan librerías de fuentes/JSON/HTTP maduras en Blood | Medio | `http`, `image`, `svg`, `diff`, `mcp` (early) ya existen; lo que falte, paquete propio chico o FFI. |
| Acoplamiento al renderizador | Medio | Interfaz `RenderBackend`; el HTML/CSS generado es entregable por sí mismo. |
| Tiempo de desarrollo por aprender Blood | Medio | `blood guide`, `blood map`, skill oficial; empezar por F1 acotado. |
| Peso (objetivo «liviano») | Medio | Medir en cada fase: tamaño del binario, RAM pico, tiempo por comando. Al cerrar F7: binario ≈ 1,92 MB (1.917.104 B), `serve` ocioso ≈ 3,3 MB RSS, `validate`/`lint` ≈ 1 ms, `inspect` terrenos ≈ 24 ms, `render` terrenos ≈ 128 ms, `export --svg/--pdf/--film` terrenos ≈ 28/64/28 ms, `init --template` ≈ 1–1,4 ms; video 2 s/10 fps ≈ 0,46 s; `render` deck/social/a4 ≈ 172/80/87 ms. El modo `LIENZO_RENDERER` conviene con docs livianos (demo) y no con assets pesados (terrenos). |
| Windows sin soporte completo | Bajo | Desarrollo y uso en Linux (este equipo); revisar después. |