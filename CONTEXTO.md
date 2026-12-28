# Contexto del proyecto — Lienzo

Documento maestro de continuidad. Creado el 2026-12-28.

## Identidad

- **Nombre provisional:** Lienzo (se puede renombrar en cualquier momento; el usuario no eligió nombre todavía).
- **Ubicación:** `~/Documents/Programación/Otros Proyectos/Lienzo`.
- **Origen:** conversación del 2026-12-28 en la sesión del proyecto «Trabajo Terrenos», a partir de una pregunta del usuario sobre un editor de diseño tipo Lunacy pero headless y orientado al control por agentes de IA. Es un proyecto **independiente**: no tiene relación con el cliente de terrenos, con su bot ni con sus pagos.
- **Estado:** F0, F1, F2, F3 y **F4 (esquema v2, fuentes, estilos, grid y fixture terrenos)** implementados el 2026-12-28 sobre Blood 0.0.25 y Blood Browser 0.1.10. F0 validó el render (ver `docs/notas/F0-spike.md`). Sin remoto en git.

## Qué se quiere

Un editor de diseño **headless** (sin ventana ni app de escritorio, sin navegador pesado) que de a los agentes de IA las herramientas para trabajar **igual o más cómodo que con Lunacy**, y que:

- sea **lo más liviano posible** en RAM, almacenamiento, procesador y tamaño de binario;
- permita a los agentes **analizar visualmente** los resultados (imágenes + datos de layout) y **mostrárselos también al usuario**;
- pueda crear y modificar diseños de páginas/pantallas (frames, formas, texto, imágenes, auto-layout, estilos/tokens) con operaciones por lotes, IDs estables y diff en git;
- sea cómodo de automatizar: comandos con salida JSON, servidor MCP, render determinista, snapshots y lint.

### Requisitos (lo que pidió el usuario)

1. Editor de diseño tipo Lunacy (artboards, capas, texto, estilos) pero **headless**, casi completamente orientado al control por agentes de IA.
2. **Liviano** en RAM, almacenamiento y CPU.
3. Los agentes pueden **analizar visualmente** el resultado (render + inspección de layout) y **mostrárselo al usuario** (capturas, visor).
4. En este proyecto hay que poder reutilizar herramientas ya presentes en otros proyectos:
   - `diseno/terrenos-web.free` y `diseno/fuente/SPEC.md`: son la especificación del diseño de la página de terrenos.
   - `web/dist/index.html`: es la página de terrenos compilada.
   - `bloodmotion`: sirve para generar videos desde HTML, sin navegador.
   - `Quartz` (lenguaje, 0.2): está en `Otros Proyectos/Quartz`.
   - `INVESTIGACION-BLOOD.md`: contiene lo investigado sobre Blood y Blood Browser.

## Decisiones tomadas

- **2026-12-28 — Lenguaje: Blood**, no Rust (pedido explícito del usuario). Ver `docs/INVESTIGACION-BLOOD.md` para el porqué y las alternativas evaluadas.
- **2026-12-28 — Proyecto separado** en su propia carpeta, con su propio contexto.
- **2026-12-28 — Instalación aprobada por el usuario:** Blood 0.0.25 en `~/.blood` y Blood Browser 0.1.10 vía npx; symlinks en `~/.local/bin`.
- **2026-12-28 — Resultado de F0 y recomendación:** Blood Browser como subproceso rinde y es fiel en la página real (0,42 % de píxeles distintos a 1440, 0,12 % a 390; viewport 0,35 s y 64 MB; mini página 45 ms y 29 MB; full-page 1,9 s y 99,5 MB). Se recomienda usarlo detrás de `RenderBackend` y el camino documento → HTML/CSS → Blood Browser. **Confirmado por el usuario**; implementado así en F1.
- **2026-12-28 — Esquema v1 y CLI de F1:** documento `doc.json` + `assets/` + `out/`; `version: 1`; números `u64` (px), `w=0/h=0` auto, tokens mapa `nombre → valor CSS` con refs `$nombre`, layout `mode` ∈ `none|stack`, `dir` ∈ `col|row`. JSON canónico (orden fijo, 2 espacios, UTF-8, `\n` final, tokens ordenados, defaults omitidos). CLI: `init`, `doc validate`, `node add/update/remove`, `render`, `inspect`; `--json` global; salida JSON de error uniforme; códigos 0/1/2. Renderizador detrás del módulo `lienzo.backend` (Blood Browser como subproceso). `render` compila `out/render/index.html` y captura `index.png` + `<page_id>.png`; `inspect` escribe `out/inspect.json` con cajas, estilos, overflow y alertas (`overflow_x`, `overflow_y`, `overflow`, `empty_text`, `image_missing`). Todo documentado en `docs/ARQUITECTURA.md`.
- **2026-12-28 — F2 (esquema v1 sin cambios):** `token set/remove/list`; `batch` transaccional (un batch = un paso de undo; error `batch` con `index` base 1 y `op`, nada se guarda si falla); historial en `.lienzo/history/{undo,redo}` (`undo`/`redo`); `lint` estático sin Blood Browser (`empty_text`, `image_missing`, contraste WCAG 4.5:1 o 3.0:1 en texto grande, con herencia de fondo y tokens; exit 0 aunque haya issues); `diff` semántico de docs o de píxeles PNG con `--diff`; `snapshot`/`verify` en `out/snapshots/<name>/` y `out/verify/` (compara doc semántico, inspect exacto y PNG por píxeles con `--tolerance`, exit 1 si difiere; inspect normaliza el prefijo de assets para ser comparable); `export --html <dir>` autocontenido con prefijo `assets/` y copia de assets.
- **2026-12-28 — F3 (núcleo + extras):** MCP por stdio (`lienzo mcp`, JSON-RPC 2.0 por líneas, 19 herramientas que reutilizan la CLI vía `self_path`); visor HTTP local (`lienzo serve [--port N]`, por defecto 4173 en `127.0.0.1`) con `GET /` (HTML recompilado por request con script de auto-recarga), `/__state` (rev FNV-1a 64 en hex), `/assets/*`, `/render/*`, guard `..`, `no-store`; `export --html` ya listo desde F2. Se eligió polling cada 600 ms en vez de SSE por simplicidad y robustez. El MCP embebe `tools/list` estático y pasa `batch` con `ops` por `.lienzo/tmp/batch.json`.
- **2026-12-28 — F4 (esquema v2 + fixture terrenos + fidelidad):** el documento sube a **versión 2** (parse acepta v1 y lo normaliza a 2; validate exige v2). Agrega `fonts` (@font-face con peso/rango y estilo, src relativo a assets), `styles` (subconjunto de campos de nodo, resolución `merge_style`/resolve_tree: el nodo pisa con valores no-default), layout `grid` con `cols` (1..24), `pad_x`/`pad_y`, y en nodos `stroke`/`stroke_w`, `shadow`, `italic`, `min/max`, `pos {x,y}` i64 y `style: "$nombre"`. Compilador emite `@font-face`, grid, borde, sombra, min/max, posición absoluta, padding asimétrico, itálica y **`font-optical-sizing: none`** en textos (para que Fraunces use opsz 9 como el preview de Lunacy; medido: H1 643 vs 642 px, marca 134 vs 134, tarjeta 271 vs 270). Lint: resuelve estilos y suma `font_missing` (fuente literal no declarada, solo si hay fonts). Diff: versión, `font_*_added/removed/changed`, `style_*_added/removed/changed` y campos nuevos. Corregido bug en `src/png.blood`: `paeth` usaba u64 y desbordaba con predictor negativo; ahora i64 con test. Fixture `fixtures/terrenos/` (recorte header+hero+cinta, 1440×950, 56 nodos, 3 fuentes variables reales, 6 estilos, assets) con **golden** (`index.html`, `inspect.json`, `p_desktop.png`) determinista byte a byte. Lint del fixture: 26 issues, todos `contrast` 3.92:1 (terra sobre bone, hallazgo real de la paleta, tolerado explícito en la integración); inspect: 1 alerta esperada `overflow_x` en `cinta`. Desvíos anotados: sin ícono WhatsApp, sin letter-spacing, decimales redondeados, flechas como texto. Detalle en `docs/notas/F4-terrenos.md`. Tests: 21/21; integración completa F1–F4 en verde. Binario 1.521.896 B (≈ 1,45 MiB; +175 KB vs F3 ≈ 1,35 MB); `validate` ≈ 1,3 ms, `lint` ≈ 1,4 ms (pico ≈ 12 MB), `inspect` ≈ 29 ms / 31 MB, `render` ≈ 155 ms / 40 MB, `serve` ocioso ≈ 3,3 MB RSS.
- **2026-12-28 — Mediciones al cerrar F2/F3:** binario CLI 1.346.856 bytes (≈ 1,35 MB; F1 era ≈ 766 KB); `serve` ocioso VmRSS ≈ 3,0 MB; `validate`/`lint`/`diff`/`token list`/`mcp tools/list` ≈ 0,7–1,0 ms y pico de RSS de hijos ≈ 12 MB. `blood test`: 17/17; `tests/integration.sh` en verde (F1 + F2 + F3).

### Propuestas (aún no aprobadas por el usuario)

- Núcleo del editor en Blood; renderizado compilando el documento a HTML/CSS y pasándolo por **Blood Browser** (MIT, escrito en Blood) como subproceso o embebiendo sus paquetes de `raster`/`fonts`/`layout`/`paint`. (El subproceso ya está confirmado e implementado.)
- Visor local liviano con **SSE** de auto-recarga: se resolvió con polling a `/__state` en F3.
- Export SVG/PDF (F5).

## Estado actual (2026-12-28)

- Documentación de arranque creada: este archivo, `README.md`, `AGENTS.md`, `docs/INVESTIGACION-BLOOD.md`, `docs/ARQUITECTURA.md`, `docs/PLAN.md`, `.gitignore`.
- **F0 hecho** (ver `docs/notas/F0-spike.md` y adjuntos en `docs/notas/f0/`):
  - Blood 0.0.25 instalado en `~/.blood/toolchains/v0.0.25` (binario 52,6 MB; toolchain 258 MB), symlink `~/.local/bin/blood`.
  - Blood Browser 0.1.10 instalado vía npx (`~/.npm/_npx/...`, binario 27,6 MB), symlink `~/.local/bin/blood-browser` (apunta a la caché de npx).
  - `blood new`/`check`/`run` andan; screenshot, full-page, selector, PDF y `eval` de Blood Browser andan sobre la página de terrenos, con fidelidad alta contra la captura de Brave.
- Repo git inicializado localmente, sin remoto.
- `bloodmotion` sigue en `~/.local/bin` (HTML → video sin navegador; no es Blood Browser).
- **F1 implementado y probado (2026-12-28):**
  - `package.blood` con toolchain fijada 0.0.25 y entry `lienzo.cli.main`; código en `src/{model,html,backend,cli,model_tests}.blood`. Binario de la CLI ≈ 766 KB.
  - `init`, `doc validate`, `node add/update/remove`, `render` e `inspect` funcionando con `--json` y errores JSON uniformes. Escritura atómica de `doc.json`; JSON canónico con indentación de 2 espacios y UTF-8 correcto.
  - Render: HTML/CSS autónomo (`out/render/index.html`), capturas `index.png` y por página con Blood Browser; `inspect.json` con cajas, estilos, overflow y alertas. Fixture `fixtures/demo/` (1 página, 2 frames, 8 nodos, 0 alertas; caja de página 960×780).
  - Tests: 6 tests unitarios en `src/model_tests.blood` y prueba de integración `tests/integration.sh` (build + fixture + alertas forzadas + determinismo). Ambos pasan.
- **F2 implementado y probado (2026-12-28):**
  - Nuevos módulos `src/{batch,history,lint,png,diff}.blood` con tests (`batch_tests`, `png_tests`, `diff_tests`, más `model_tests` ampliado; 15 tests unitarios en ese momento).
  - CLI: `token set/remove/list`, `batch` transaccional, `undo`/`redo`, `lint`, `diff` (doc/PNG), `snapshot`/`verify`, `export --html`. Historial apilado en todas las mutaciones (batch = un paso). Prefijo de assets del HTML parametrizado (`compile_with_prefix`).
  - Corregido mensaje de token referenciado inexistente (`unknown token reference '$name'`) y normalización del prefijo de assets en `inspect.json` de snapshot/verify para evitar falsos mismatches con imágenes faltantes.
  - Probado a mano y en integración: tokens, batch OK/rollback/error con index, undo/redo, lint (contraste/texto vacío/imagen faltante), snapshot match/mismatch, diff PNG con 1916 píxeles de barra, export con assets.
- **F3 implementado (2026-12-28):**
  - `src/mcp.blood`: servidor MCP stdio (JSON-RPC por líneas) con `initialize`, `ping`, `tools/list` (19 herramientas) y `tools/call`; reutiliza la CLI vía `self_path`; probado handshake, validate, get_document, add_node, batch, error de update y método desconocido. Corregido `??` y el multiline de `tools/list` (ahora JSON en una línea).
  - `src/serve.blood`: visor HTTP local con `/`, `/__state`, `/assets/*`, `/render/*`, script de auto-recarga, content-types, `no-store` y guard `..`/`%2f`/absolutas (403). Probado con peticiones reales y cambio de `rev` al editar el doc. Ocioso ≈ 3 MB RSS.
  - `src/cli.blood`: dispatch `mcp` y `serve [--port N]`, `usage_text` actualizado, `needs { std.sys.Net }` en dispatch/main; `cmd_serve` valida doc y puerto.
  - `tests/integration.sh` ampliado (298 líneas) con secciones F2 (tokens/batch/undo, lint, snapshot/verify/diff/export) y F3 (MCP por stdin, serve con auto-recarga, assets, render y traversal). Pasa completo.
  - Tests unitarios totales: 17/17 (`blood test`). Binario ≈ 1,35 MB.
  - **F3 extras (2026-12-28):** `observe` (render + inspect en una pasada), `render --node ID` (selector `[data-id]`), `render --region X,Y,W,H` (recorte local con `lienzo.png` y borrado de la base) y `render --scale N` (0.1..8, pasado a blood-browser); tool MCP `observe` y parámetros nuevos en `render` del MCP (19 herramientas). Tests de integración nuevos para observe, node/region/scale y MCP.
- **F4 implementado y probado (2026-12-28):**
  - `src/model.blood`: esquema v2 (VERSION=2), fuentes, estilos con resolución, layout grid y campos nuevos; parse v1→v2, validaciones `check_font`/`check_style`, orden canónico actualizado.
  - `src/html.blood`: `@font-face` con `font-display: block`, estilos resueltos, grid, borde, sombra, min/max, `pos`, padding asimétrico, itálica y `font-optical-sizing: none`.
  - `src/lint.blood`: resuelve estilos y agrega `font_missing`; `src/diff.blood`: versión, fuentes, estilos y campos nuevos; `src/png.blood`: fix `paeth` i64.
  - Fixture `fixtures/terrenos/` con assets (foto + 3 woff2), `golden/` e integración F4 (validate/lint/inspect/golden HTML+inspect+PNG/snapshot/verify/determinismo). `fixtures/demo/doc.json` migrado a v2; F1–F3 siguen en verde.
  - Nota de cierre en `docs/notas/F4-terrenos.md`; `docs/ARQUITECTURA.md` reescrito a F4/v2; `CONTEXTO.md`, `PLAN.md` y `README.md` actualizados. 21 tests unitarios.
- Quartz 0.2 está en `~/Documents/Programación/Otros Proyectos/Quartz` (proyecto aparte; no se usa para este proyecto).

## Preguntas abiertas / pendientes de decisión

- Nombre definitivo del proyecto y del comando (sigue provisional «Lienzo»).
- Alcance inicial: por ahora solo diseño web (HTML/CSS); carteles/presentaciones/otros quedan para definir.
- ¿Este repo tendrá remoto en GitHub? El usuario no lo pidió.
- Fidelidad CSS sobre diseños propios: medida en F4 contra los previews de Lunacy (diferencias anotadas en `docs/notas/F4-terrenos.md`; sin ícono SVG ni letter-spacing en v2).

## Próximos pasos

1. Medir cuándo conviene reusar el proceso de Blood Browser (`serve --cdp`) cuando haya comandos encadenados.
2. F5: export SVG/PDF, iconos/SVG (permitiría el ícono de WhatsApp y flechas reales del fixture), más tipos de nodo, plantillas, integración con `bloodmotion`. Evaluar `letter-spacing`, medidas decimales y pistas de animación (cinta) si el uso real lo pide.

## Relación con otros proyectos

- **Trabajo Terrenos:** independiente. Queda como posible caso de prueba real (la página de terrenos y su especificación de diseño pueden servir de fixture). El bot de WhatsApp de terrenos está **pausado** a pedido del usuario hasta que el cliente pague; no tiene relación con este proyecto.

## Fuentes principales

- Blood: https://blood-lang.org/ · https://github.com/anomalyco/blood
- Blood Browser: https://github.com/context-dot-dev/blood-browser · https://bloodbrowser.context.dev/ · https://www.context.dev/blog/introducing-blood-browser
- Motor embebible de terceros en Blood: https://github.com/adonm/blood-web
- Detalle en `docs/INVESTIGACION-BLOOD.md`.

## Registro de novedades

- 2026-12-28 — Se crea el proyecto en `~/Documents/Programación/Otros Proyectos/Lienzo` a pedido del usuario, como carpeta separada con todo el contexto. Decisión registrada: el proyecto se hará en **Blood** en vez de Rust. Se investigan Blood y Blood Browser (web, GitHub, blog y arquitectura) y se dejan los hallazgos, la arquitectura propuesta y el plan en `docs/`. Sin código y sin instalar nada.
- 2026-12-28 — Con permiso del usuario se instalan Blood 0.0.25 y Blood Browser 0.1.10 y se corre el spike F0 completo con la página de terrenos. Resultado en `docs/notas/F0-spike.md` y capturas en `docs/notas/f0/`: render fiel y liviano; recomendado Blood Browser como subproceso detrás de `RenderBackend`. Sin código de Lienzo todavía.
- 2026-12-28 — **F1 implementado**: modelo y esquema v1, compilador HTML/CSS, backend Blood Browser, CLI (`init`, `doc validate`, `node add/update/remove`, `render`, `inspect`), fixture `fixtures/demo/`, tests unitarios e integración. Corregidos bugs de UTF-8 en escapes, eliminación de nodos anidados y sangría del JSON canónico. Documentación actualizada (`docs/ARQUITECTURA.md`, `README.md`, `docs/PLAN.md`).
- 2026-12-28 — **F2 implementado**: tokens por CLI, `batch` transaccional con rollback e `index`/`op` en el error, historial undo/redo en `.lienzo/history`, `lint` estático (contraste WCAG, texto vacío, imagen faltante), `diff` semántico y de píxeles PNG con imagen de diferencias, `snapshot`/`verify` con comparación de doc/inspect/PNG y tolerancia, `export --html` con assets. Tests unitarios (15) e integración ampliada. Corregidos mensaje de token inexistente y comparación de inspect entre snapshot/verify.
- 2026-12-28 — **F3 completo (núcleo + extras) implementado**: MCP por stdio con 19 herramientas (incluye `observe` y `render` con `node`/`region`/`scale`), `observe` y render por nodo/región/escala en la CLI; visor `serve` con auto-recarga por polling a `/__state`, assets, render y guard de rutas; `export --html`. Tests unitarios 17/17 e integración completa (MCP y serve incluidos) en verde. Medido: binario ≈ 1,35 MB, `serve` ocioso ≈ 3 MB RSS, comandos comunes ≈ 1 ms. Documentación actualizada (`docs/ARQUITECTURA.md`, `README.md`, `docs/PLAN.md`, este archivo).
- 2026-12-28 — **F4 implementado**: esquema v2 (fuentes, estilos, grid, stroke/shadow/italic/min-max/pos), compilador con `@font-face` y `font-optical-sizing: none`, lint con `font_missing`, diff de fuentes/estilos/versión, fix `paeth` i64 con test; fixture `fixtures/terrenos/` (56 nodos, 3 fuentes variables reales, 6 estilos, assets) con golden HTML/inspect/PNG determinista y comparación contra el preview de Lunacy (desvíos y mediciones en `docs/notas/F4-terrenos.md`); integración F4 en verde, 21 tests; binario ≈ 1,45 MiB.