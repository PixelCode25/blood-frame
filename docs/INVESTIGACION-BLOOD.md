# Investigación — Blood y Blood Browser

Investigado el 2026-12-28 en la web (sitio de Blood, GitHub, blog de Context.dev, docs y ARCHITECTURE.md de Blood Browser) y en el equipo local. Las cifras de benchmarks son **declaradas por el blog/proyecto**; no fueron reproducidas acá.

## 1. Blood (lenguaje)

- Sitio: https://blood-lang.org/ · Repo: https://github.com/anomalyco/blood · Licencia: MIT (Copyright 2026 Anomaly).
- Lenguaje de sistemas que compila a **nativo y WebAssembly**; pensado para construir cualquier cosa con foco en velocidad de compilación/chequeo.
- **Estado: pre-alpha.** Avisan que cambiará mucho y sin compatibilidad hacia atrás antes de 1.0; el chequeador de ownership tiene huecos conocidos; criptografía y TLS no auditados; «no usar en producción». No aceptan pull requests externos.
- Rasgos relevantes para un editor headless:
  - **Memoria segura por ownership en compilación**, sin recolector y sin lifetimes.
  - **Concurrencia estructurada** (`race`, tareas, timeouts).
  - **Efectos/ servicios tipados**: cada función declara qué servicios usa (`needs { std.sys.Fs }`) y en tests se reemplazan con `provide`. Permite garantizar que código que viene de un documento no abra archivos ni sockets.
  - `@derive` para JSON, CLI y HTTP.
  - **Chequeo incremental**: `blood check` reutiliza resultados y `blood test` saltea tests inmutables (≈0,2 s para un cambio de una línea en 3,6 millones de líneas propias, según el README).
  - Property-based testing y model checking (`verify`).
  - Módulos WASM 25–27 % más chicos que Rust tras gzip (benchmark propio).
- Herramientas: un solo comando `blood` (build, check, lint, test, bench, profile, pkg, LSP). Editores: VS Code, Zed, Neovim, Sublime. Skill para agentes en `skills/blood/SKILL.md`.
- Plataformas: macOS 15+ Apple Silicon; Linux x86-64 (glibc 2.27+, Clang 16+, CPU Haswell/Zen o más nuevo); Linux arm64 (Graviton2/Pi 5 o más nuevo); Windows 10/11 x86-64 experimental. Compilador **autohospedado** (`compiler/`).
- Instalación (NO ejecutada): `curl -fsSL https://blood-lang.org/install.sh | sh` → binario en `~/.blood/bin`. `blood update` actualiza. Caché en `~/.cache/blood`.
- Paquetes propios útiles para Blood Frame (en `pkg/` del mismo repo):
  - **Gráficos:** `image` (decodifica, redimensiona y codifica imágenes; también ABI C/WebAssembly), `svg` (parsea SVG y lo dibuja en CPU), `color`, `motion` (resortes, curvas de easing, secuencias), `shader` (WGSL que también corre en CPU), `gpu` (simulador).
  - **UI:** `ui` (ventanas nativas macOS/Linux/Windows + iOS/Android/web; controles, layout, texto, animación), `tui`, `terminal`, `ui.doc`, `ui.render_plan`, `ui.tokens`.
  - **Protocolo y datos:** `http` (HTTP/1.1 y /2, cliente y servidor, routing, SSE, WebSocket; `http.h3` early), `mcp` y `mcp.stdio` (early), `jsonrpc` (early), `toml`, `yaml`, `csv`, `xml`, `md`, `pdf` (lee/divide/une PDF y extrae texto), `mermaid` (diagramas a SVG), `diff` (diffs, parches y merge en tres vías), `regex`, `zip`, `bsqlite`.
  - **Sistemas:** `watch` (vigila árboles de directorios, también ABI C), `log`, `metrics`, `verify`, `walk`.
- Ojo: `ui` en Linux pide Clang 19+, driver Vulkan, `wgpu-native` v29 en `/usr/local` y paquetes de desarrollo de Wayland/XCB/xkbcommon/FreeType/HarfBuzz. Un editor headless no necesita `ui`.

## 2. Blood Browser (Context.dev)

- Repo: https://github.com/context-dot-dev/blood-browser · Web: https://bloodbrowser.context.dev/ · Blog: https://www.context.dev/blog/introducing-blood-browser · Licencia MIT.
- Navegador **headless escrito de cero en Blood**, **un solo archivo de 26 MB** (contra 273 MB de `chrome-headless-shell`), sin Chromium dentro. Creado el 2026-12-25; al 2026-12-27 tenía ~3.400 estrellas y 172 issues abiertas.
- Qué hace: corre el JS de la página y devuelve HTML, Markdown, texto, enlaces, JSON estructurado (`extract --spec`), **screenshot** (también `--full-page`) y PDF; evalúa scripts (`eval --script`). Automatiza clics, tipeo, scroll, esperas. Habla **CDP** (`serve --cdp`: Playwright/Puppeteer), **WebDriver** (Selenium), WebDriver BiDi, tiene **servidor MCP** integrado (`blood-browser mcp`, stdio o Streamable HTTP), servicio HTTP con pool de trabajadores (`serve`) y modo agente con modelos locales (llama.cpp/Ollama).
- Benchmarks del proyecto/blog (no reproducidos):
  - Crawl de 933 páginas: **29 MB de RAM (PSS) contra 1.011 MB** de Chromium; 3,8 s contra 14,5 s; CPU 1,3 s contra 21,2 s.
  - De lanzar a captura en página chica: **20 ms contra 144 ms**.
  - 100 corridas de un script de Puppeteer: 0,58 s contra 4,4 s.
  - HTML de 240 páginas reales: 8,6 contra 4,7 páginas/s.
  - La brecha se achica en páginas pesadas y Chrome gana en algunas; el intérprete de Blood Browser es bytecode (sin JIT).
- **Arquitectura (docs/ARCHITECTURE.md)**: un programa nativo = CLI + servicio HTTP + motor. Paquetes separados y reutilizables:
  - `base` (ids, geometría, color, átomos), `dom` (arena de nodos, mutaciones), `html`, `css` (cascada, selectores, media, flexbox, grid, tablas, transforms 3D, texto vertical, valores computados), `fonts` (sfnt, CFF, WOFF/WOFF2, matching, shaping, bidi, cortes de línea, contornos), `raster` (trazos, rellenos, gradientes, imágenes, clips, capas, blending), `layout` (cajas, líneas, geometría), `paint` (stacking, fondos, bordes, texto, imágenes, SVG inline), `net`/`netio` (E/S en hilo aparte), `engine` (JS + APIs web), `extract`, `image`, `app` (CLI, servicio, workers, CDP).
  - Arenas planas con índices `u32` (sin punteros), **un proceso por página**, cálculo perezoso. El motor **no nombra servicios del host** (las páginas no pueden abrir archivos ni sockets; el compilador lo garantiza).
- Límites declarados (docs/SUPPORT.md):
  - **No se ve igual que Chrome**: muchas páginas difieren en layout o detalle; algunos tests de WebDriver fallan.
  - Apps web muy pesadas pueden ir lentas; sin audio ni video; sin stealth.
  - **Sin auditoría de seguridad** (Blood pre-alpha y TLS sin auditar): usar datos de prueba.
  - El renderizador software limita los dibujos WebGL largos (1,2 s por draw mientras el contexto usó menos de 2,4 s, después 350 ms, más presupuesto de instrucciones).
  - Windows x64 experimental (AVX2; múltiples URLs secuenciales); Linux x64 con AVX2 o Arm64 con dot-product (glibc 2.28+); macOS Apple Silicon.
- Instalación (NO ejecutada): `npx -y @context-dot-dev/blood-browser ...`, o `curl -fsSL https://raw.githubusercontent.com/context-dot-dev/blood-browser/main/install.sh | sh`.

## 3. Motor embebible de terceros en Blood puro

- https://github.com/adonm/blood-web (antes `adonm/blood-browser`): paquete `browser` (namespace `browser`) escrito en Blood puro, **cero `unsafe` y cero FFI**: parseo HTML5, cascada CSS, layout bloque/flex/grid/tabla, VM de JS con bytecode, DOM/CSSOM, display list, visores de PDF y código fuente. Se usa como librería:
  `let state = browser.State.new(900.0, true); state.navigate("index.html", true)?`
- Sirve como prueba de que los paquetes del motor se pueden embeber en otro programa Blood; es más chico y menos completo que Blood Browser (y de un tercero, no de Context.dev).

## 4. Qué implica para Blood Frame

- La parte más difícil de un editor headless (layout, fuentes con shaping/bidi, rasterizado, pintura) ya está escrita en Blood y es MIT (Blood Browser) o reusable como librería (blood-web).
- Con Blood Browser como subproceso se obtiene casi gratis: screenshot PNG/JPEG, PDF, `eval` para medir cajas (`getBoundingClientRect`, `scrollWidth/Height`, `getClientRects`), MCP y CDP.
- Con paquetes de Blood se cubren JSON/HTTP/MCP(early)/diff/imágenes.
- **Spike F0** (ver `docs/PLAN.md`) para confirmar fidelidad, tiempo, RAM y tamaño con un diseño real (la página de terrenos) antes de comprometer la arquitectura.

## 5. Fuentes

- https://blood-lang.org/
- https://github.com/anomalyco/blood
- https://github.com/anomalyco/blood/blob/dev/pkg/README.md
- https://github.com/adonm/blood-browser (redirige a https://github.com/adonm/blood-web)
- https://github.com/context-dot-dev/blood-browser
- https://github.com/context-dot-dev/blood-browser/blob/main/docs/ARCHITECTURE.md
- https://github.com/context-dot-dev/blood-browser/blob/main/docs/SUPPORT.md
- https://www.context.dev/blog/introducing-blood-browser
- https://bloodbrowser.context.dev/ y https://bloodbrowser.context.dev/docs