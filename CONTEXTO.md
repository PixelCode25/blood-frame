# Contexto del proyecto — Lienzo

Documento maestro de continuidad. Creado el 2026-12-28.

## Identidad

- **Nombre provisional:** Lienzo (se puede renombrar en cualquier momento; el usuario no eligió nombre todavía).
- **Ubicación:** `~/Documents/Programación/Otros Proyectos/Lienzo`.
- **Origen:** conversación del 2026-12-28 en la sesión del proyecto «Trabajo Terrenos», a partir de una pregunta del usuario sobre un editor de diseño tipo Lunacy pero headless y orientado al control por agentes de IA. Es un proyecto **independiente**: no tiene relación con el cliente de terrenos, con su bot ni con sus pagos.
- **Estado:** solo contexto y plan. Sin código, sin Blood instalado, sin remoto en git.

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

### Propuestas (aún no aprobadas por el usuario)

- Núcleo del editor en Blood; renderizado compilando el documento a HTML/CSS y pasándolo por **Blood Browser** (MIT, escrito en Blood) como subproceso o embebiendo sus paquetes de `raster`/`fonts`/`layout`/`paint`.
- Documento en JSON (`.lienzo` o similar) con IDs estables; assets en carpeta aparte.
- CLI `lienzo <comando> --json` + servidor **MCP por stdio**.
- Visor local liviano (servidor HTTP + SSE de auto-recarga) y export a PNG/SVG/PDF/HTML.

## Estado actual (2026-12-28)

- Documentación de arranque creada: este archivo, `README.md`, `AGENTS.md`, `docs/INVESTIGACION-BLOOD.md`, `docs/ARQUITECTURA.md`, `docs/PLAN.md`, `.gitignore`.
- Repo git inicializado localmente, sin remoto.
- **Blood no está instalado** en el equipo (`blood` no está en PATH; no existe `~/.blood`). Tampoco está instalado Blood Browser.
- Sí existe `bloodmotion` en `~/.local/bin` (HTML → video sin navegador; no es Blood Browser).
- Quartz 0.2 está en `~/Documents/Programación/Otros Proyectos/Quartz` (proyecto aparte; no se usa para este proyecto).

## Preguntas abiertas / pendientes de decisión

- Nombre definitivo del proyecto y del comando.
- Estrategia de render: Blood Browser como subproceso vs. embeber sus paquetes vs. motor propio con los paquetes de Blood (`raster`, `svg`, `image`, `ui`).
- Nivel de fidelidad CSS aceptable (Blood Browser avisa que «muchas páginas todavía difieren de Chrome»). Hay que medirlo en el spike F0.
- Formato y extensión del documento; versión inicial del esquema.
- Alcance inicial: ¿solo diseño web (HTML/CSS) o también carteles/presentaciones/otros?
- Visor: servidor local con auto-recarga vs. export estático vs. los dos.
- ¿Instalar Blood y Blood Browser? Requiere permiso del usuario (no se instaló nada).
- ¿Este repo tendrá remoto en GitHub? El usuario no lo pidió.

## Próximos pasos

1. Pedir permiso al usuario para instalar Blood y Blood Browser y correr el **spike F0** descrito en `docs/PLAN.md`.
2. Con el resultado del spike, confirmar la estrategia de render y ajustar `docs/ARQUITECTURA.md`.
3. Recién después empezar el código de F1 (documento JSON + render + inspect) con `blood new` o estructura equivalente.

## Relación con otros proyectos

- **Trabajo Terrenos:** independiente. Queda como posible caso de prueba real (la página de terrenos y su especificación de diseño pueden servir de fixture). El bot de WhatsApp de terrenos está **pausado** a pedido del usuario hasta que el cliente pague; no tiene relación con este proyecto.

## Fuentes principales

- Blood: https://blood-lang.org/ · https://github.com/anomalyco/blood
- Blood Browser: https://github.com/context-dot-dev/blood-browser · https://bloodbrowser.context.dev/ · https://www.context.dev/blog/introducing-blood-browser
- Motor embebible de terceros en Blood: https://github.com/adonm/blood-web
- Detalle en `docs/INVESTIGACION-BLOOD.md`.

## Registro de novedades

- 2026-12-28 — Se crea el proyecto en `~/Documents/Programación/Otros Proyectos/Lienzo` a pedido del usuario, como carpeta separada con todo el contexto. Decisión registrada: el proyecto se hará en **Blood** en vez de Rust. Se investigan Blood y Blood Browser (web, GitHub, blog y arquitectura) y se dejan los hallazgos, la arquitectura propuesta y el plan en `docs/`. Sin código y sin instalar nada.