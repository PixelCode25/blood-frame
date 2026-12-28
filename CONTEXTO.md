# Contexto del proyecto — Lienzo

Documento maestro de continuidad. Creado el 2026-12-28.

## Identidad

- **Nombre provisional:** Lienzo (se puede renombrar en cualquier momento; el usuario no eligió nombre todavía).
- **Ubicación:** `~/Documents/Programación/Otros Proyectos/Lienzo`.
- **Origen:** conversación del 2026-12-28 en la sesión del proyecto «Trabajo Terrenos», a partir de una pregunta del usuario sobre un editor de diseño tipo Lunacy pero headless y orientado al control por agentes de IA. Es un proyecto **independiente**: no tiene relación con el cliente de terrenos, con su bot ni con sus pagos.
- **Estado:** F1 (documento + render + inspect) implementado el 2026-12-28 sobre Blood 0.0.25. F0 (spike) había validado Blood Browser 0.1.10 (ver `docs/notas/F0-spike.md`). Sin remoto en git.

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

### Propuestas (aún no aprobadas por el usuario)

- Núcleo del editor en Blood; renderizado compilando el documento a HTML/CSS y pasándolo por **Blood Browser** (MIT, escrito en Blood) como subproceso o embebiendo sus paquetes de `raster`/`fonts`/`layout`/`paint`.
- Documento en JSON (`.lienzo` o similar) con IDs estables; assets en carpeta aparte.
- CLI `lienzo <comando> --json` + servidor **MCP por stdio**.
- Visor local liviano (servidor HTTP + SSE de auto-recarga) y export a PNG/SVG/PDF/HTML.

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
  - `init`, `doc validate`, `node add/update/remove`, `render` e `inspect` funcionando con `--json` y errores JSON uniformes. Escritura atómica de `doc.json`; JSON canónico con indentación de 2 espacios y UTF-8 correcto (escape por code points, control chars como `\u00XX`).
  - Render: HTML/CSS autónomo (`out/render/index.html`), capturas `index.png` y por página con Blood Browser; `inspect.json` con cajas, estilos, overflow y alertas. Fixture `fixtures/demo/` (1 página, 2 frames, 8 nodos, 0 alertas; caja de página 960×780).
  - Tests: 6 tests unitarios en `src/model_tests.blood` y prueba de integración `tests/integration.sh` (build + fixture + alertas forzadas + determinismo). Ambos pasan.
  - Pendiente de F1: nada funcional; quedan MCP/visor para F3 y edición de tokens para F2.
- Quartz 0.2 está en `~/Documents/Programación/Otros Proyectos/Quartz` (proyecto aparte; no se usa para este proyecto).

## Preguntas abiertas / pendientes de decisión

- Nombre definitivo del proyecto y del comando (sigue provisional «Lienzo»).
- Alcance inicial: por ahora solo diseño web (HTML/CSS); carteles/presentaciones/otros quedan para definir.
- Visor: servidor local con auto-recarga vs. export estático vs. los dos (F3).
- ¿Este repo tendrá remoto en GitHub? El usuario no lo pidió.
- Fidelidad CSS de Blood Browser sobre los diseños propios: falta armar el fixture de terrenos en F4 y comparar.

## Próximos pasos

1. F2: `batch` transaccional con rollback, historial/undo, `diff` semántico y de píxeles, `snapshot`/`verify`, `lint` básico y edición de tokens por CLI.
2. F3: servidor MCP por stdio con las mismas herramientas; `observe` (render + inspect); visor `serve` y `export --html`.
3. Medir cuándo conviene reusar el proceso de Blood Browser (`serve --cdp`) cuando haya comandos encadenados.
4. F4: fixture con parte del diseño de terrenos y comparación contra las vistas previas de Lunacy.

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