# Contexto del proyecto — Lienzo

Documento maestro de continuidad. Creado el 2026-12-28.

## Identidad

- **Nombre provisional:** Lienzo (se puede renombrar en cualquier momento; el usuario no eligió nombre todavía).
- **Ubicación:** `~/Documents/Programación/Otros Proyectos/Lienzo`.
- **Origen:** conversación del 2026-12-28 en la sesión del proyecto «Trabajo Terrenos», a partir de una pregunta del usuario sobre un editor de diseño tipo Lunacy pero headless y orientado al control por agentes de IA. Es un proyecto **independiente**: no tiene relación con el cliente de terrenos, con su bot ni con sus pagos.
- **Estado:** F0 (spike) hecho el 2026-12-28: Blood 0.0.25 y Blood Browser 0.1.10 instalados; fidelidad, tiempos y peso medidos con la página de terrenos (ver `docs/notas/F0-spike.md`). Sin código todavía, sin remoto en git.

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
- **2026-12-28 — Resultado de F0 y recomendación:** Blood Browser como subproceso rinde y es fiel en la página real (0,42 % de píxeles distintos a 1440, 0,12 % a 390; viewport 0,35 s y 64 MB; mini página 45 ms y 29 MB; full-page 1,9 s y 99,5 MB). Se recomienda usarlo detrás de `RenderBackend` y el camino documento → HTML/CSS → Blood Browser. Queda a confirmar por el usuario antes de codificar.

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
- Quartz 0.2 está en `~/Documents/Programación/Otros Proyectos/Quartz` (proyecto aparte; no se usa para este proyecto).

## Preguntas abiertas / pendientes de decisión

- Nombre definitivo del proyecto y del comando.
- Estrategia de render: **recomendada** Blood Browser como subproceso (validado en F0); alternativa abierta: embeber paquetes de Blood o motor propio con `raster`, `svg`, `image`. Falta confirmación del usuario.
- Nivel de fidelidad CSS aceptable: F0 midió 0,42 % / 0,12 % de píxeles distintos y sin fallas de layout en la página de terrenos; falta que el usuario dé el visto bueno al nivel.
- Formato y extensión del documento; versión inicial del esquema.
- Alcance inicial: ¿solo diseño web (HTML/CSS) o también carteles/presentaciones/otros?
- Visor: servidor local con auto-recarga vs. export estático vs. los dos.
- ¿Instalar Blood y Blood Browser? Requiere permiso del usuario (no se instaló nada).
- ¿Este repo tendrá remoto en GitHub? El usuario no lo pidió.

## Próximos pasos

1. Confirmar con el usuario la estrategia de render (subproceso de Blood Browser) y ajustar `docs/ARQUITECTURA.md` con los datos de F0.
2. Empezar F1 (documento JSON + render + inspect) con `blood new` o estructura equivalente, fijando la versión del compilador (0.0.25) en `package.blood`.
3. Medir en F1, si hace falta, `blood-browser serve`/`serve --cdp` para reusar el proceso entre comandos.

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