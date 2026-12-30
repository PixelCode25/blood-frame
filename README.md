[![BloodPkg](https://bloodpkg.org/badge/pixelcode25/blood-frame.svg)](https://bloodpkg.org/pkg/pixelcode25/blood-frame/)

<p align="center">
  <img src="assets/icon/bloodframe-icon-256.png" width="112" alt="Icono de Blood Frame">
</p>

<h1 align="center">Blood Frame</h1>

<p align="center">
  <strong>Editor de diseño headless para agentes.</strong><br>
  Creá, editá y exportá diseños desde la terminal: web, presentaciones, carteles, redes e impresión.
</p>

<p align="center">
  <a href="https://github.com/PixelCode25/blood-frame/releases/latest"><img src="https://img.shields.io/github/v/release/PixelCode25/blood-frame?style=flat-square&color=E23B3B" alt="Última release"></a>
  <img src="https://img.shields.io/badge/Blood-0.0.25-E23B3B?style=flat-square" alt="Blood 0.0.25">
  <img src="https://img.shields.io/badge/CLI-1,9_MB_F2EFE6?style=flat-square" alt="Binario de 1,9 MB">
  <img src="https://img.shields.io/badge/MCP-24_tools-E23B3B?style=flat-square" alt="MCP con 24 herramientas">
  <img src="https://img.shields.io/badge/tests-27%2F27_ok-E23B3B?style=flat-square" alt="27 tests">
  <img src="https://img.shields.io/badge/license-MIT-F2EFE6?style=flat-square" alt="Licencia MIT">
</p>

![Demo de Blood Frame: plantillas renderizadas por la CLI](docs/demo.gif)

## Qué es

**Blood Frame** es un editor de diseño **sin ventana, sin cuenta y sin nube** que trabaja sobre un documento JSON versionado (esquema v4) y lo exporta a HTML, SVG, PDF, film animado o video. Está escrito en **Blood** y pesa ~2 MB, para que un agente de IA pueda crear y revisar diseños completos con pocos recursos.

- **Hecho para agentes:** CLI con `--json` y errores uniformes, más servidor **MCP por stdio** con 24 herramientas.
- **El agente ve lo que hace:** `render` captura PNGs, `inspect` devuelve cajas, estilos y alertas de overflow; `observe` hace las dos cosas de una pasada.
- **Edición visual local:** `serve` abre el diseño en el navegador con auto-recarga, permite clickear cualquier elemento, editar sus propiedades en un panel lateral, **arrastrarlo directo en el canvas** y manejar un **árbol de capas** (seleccionar, reordenar, duplicar y borrar), con deshacer/rehacer (`Ctrl+Z`/`Ctrl+Shift+Z`); todo escribe sobre el mismo `doc.json` que usan la CLI y el agente.
- **Flujo de diseño real:** tokens, estilos, fuentes `@font-face`, grid, curvas `path`, iconos SVG, gradientes, sombras, letter-spacing y timeline de animaciones.
- **Confiable en git:** JSON canónico, `batch` transaccional, `undo`/`redo`, `lint` estático, `diff` de documento y de píxeles, `snapshot`/`verify`.
- **Un documento, muchos formatos:** HTML autocontenido, SVG nativo por página, PDF, film HTML con timeline y video MP4 vía `bloodmotion`.
- **Liviano de verdad:** binario ≈ 1,9 MB; `serve` ocioso ≈ 3,3 MB de RSS. Sin Electron, sin Chromium embebido.

## Probarlo en un minuto

**Opción A — binario de la última release (Linux x86_64):**

```bash
curl -fsSL https://raw.githubusercontent.com/PixelCode25/blood-frame/main/scripts/install.sh | bash
bloodframe --help
```

O bajá `bloodframe` y `bloodframe.sha256` desde [Releases](https://github.com/PixelCode25/blood-frame/releases/latest).

**Opción B — compilar desde fuente** (requiere Blood 0.0.25):

```bash
blood build -o bloodframe
./bloodframe --help
```

Para renderizar PNG/PDF y exportar video hacen falta [Blood Browser](https://github.com/blood-lang/blood-browser) 0.1.10 y `bloodmotion` 0.2.1 en el `PATH`. `validate`, `lint`, `diff` y `template list` funcionan sin ellos.

```bash
bloodframe init demo --template landing --json   # crea demo/doc.json
cd demo
bloodframe render --json                         # out/render/index.html + PNGs
bloodframe observe --json                        # render + inspect en una pasada
bloodframe lint --json
bloodframe export --svg out-svg --json           # SVG nativo por página
bloodframe export --pdf out-pdf --json           # PDF por página
bloodframe export --video film.mp4 --fps 30 --quality high --json
bloodframe serve --port 4173                     # visor + editor local con auto-recarga
```

## Plantillas

`bloodframe template list --json` · `bloodframe init <carpeta> --template <nombre>`

| Plantilla | Formato | Tamaño | Páginas | Para qué |
|---|---|---|---|---|
| `blank` | base | 1440×900 | 1 | Documento mínimo |
| `landing` | web | 1440×900 | 1 | Landing con hero y tres tarjetas |
| `slide` | presentación | 1920×1080 | 1 | Diapositiva con tipografía espaciada y geometría |
| `deck` | presentación | 1920×1080 | 3 | Presentación multipágina |
| `poster` | cartel | 1080×1350 | 1 | Cartel con gradiente, curva y timeline |
| `social` | redes | 1080×1080 | 1 | Pieza cuadrada para redes |
| `a4` | impresión | 1240×1754 | 1 | A4 vertical a 150 ppp |

## Exportación

| Salida | Comando | Resultado |
|---|---|---|
| HTML | `export --html <dir>` | `index.html` + `assets/` autocontenido |
| SVG | `export --svg <dir>` | `<pagina>.svg` por página, nativo y editable |
| PDF | `export --pdf <dir>` | `<pagina>.pdf` por página (Blood Browser) |
| Film | `export --film <dir> [--duration N]` | HTML con timeline animada estilo HyperFrames |
| Video | `export --video <archivo.mp4> [--fps N] [--quality Q]` | MP4 renderizado con `bloodmotion` |

## Conectar un agente (MCP)

`bloodframe mcp` habla JSON-RPC 2.0 por stdio y expone 24 herramientas (crear/editar nodos, tokens, batch, lint, diff, snapshot, render, inspect, observe, exportaciones, plantillas y más).

```json
{
  "mcpServers": {
    "bloodframe": {
      "command": "/ruta/a/bloodframe",
      "args": ["mcp"]
    }
  }
}
```

Ejemplo de pedido a un agente conectado:

> «Armá una landing para un estudio de arquitectura con la plantilla `landing`, cambiale los textos y los colores, corré `lint` y `observe`, y exportá SVG y PDF.»

## Blood Frame vs. alternativas

| | **Blood Frame** | [Penpot](https://penpot.app/) | [OpenPencil](https://openpencil.dev/) | [Figma MCP](https://developers.figma.com/docs/figma-mcp-server/) |
|---|---|---|---|---|
| Enfoque | Headless, CLI + MCP | Plataforma web colaborativa | Editor de escritorio + CLI/MCP | Lee y escribe en Figma |
| Instalación | Binario de ~2 MB | Servidor/cloud | App de escritorio | Requiere Figma |
| Documento | JSON versionado en git | Formato propio / SVG | `.fig`, `.pen`, `.sketch` | Formato cerrado de Figma |
| Sin ventana ni cuenta | ✅ | ❌ | Parcial | ❌ |
| Export | HTML, SVG, PDF, film, MP4 | SVG, PDF, código | SVG, código, figma | Diseño/código |
| Ideal para | Agentes y automatización liviana | Equipos de diseño | Editar archivos de Figma | Equipos ya en Figma |

No busca reemplazar a Figma: cubre el caso de **automatizar diseño desde la terminal y desde agentes**, sin abrir un editor pesado.

## Estado

Fases **F0 a F7 completas** sobre Blood 0.0.25, Blood Browser 0.1.10 y bloodmotion 0.2.1:

- **Esquema v4** documentado en [docs/ARQUITECTURA.md](docs/ARQUITECTURA.md); `parse` acepta v1–v4 y normaliza a v4.
- Fixture real [`fixtures/terrenos/`](fixtures/terrenos/) (57 nodos, fuentes variables, iconos con licencia, golden determinista byte a byte) y [`fixtures/demo/`](fixtures/demo/).
- 27 tests unitarios y suite de integración F1–F7: `bash tests/integration.sh`.
- Binario ≈ 1,9 MB; builds para Linux x86_64 en Releases.

## Documentación

| Archivo | Qué contiene |
|---|---|
| [`AGENTS.md`](AGENTS.md) | Reglas para agentes que trabajen en el repo. |
| [`CONTEXTO.md`](CONTEXTO.md) | Documento maestro: origen, requisitos, decisiones, estado y registro de novedades. |
| [`docs/ARQUITECTURA.md`](docs/ARQUITECTURA.md) | Esquema v4, módulos, comandos, formatos y decisiones técnicas. |
| [`docs/INVESTIGACION-BLOOD.md`](docs/INVESTIGACION-BLOOD.md) | Lo investigado sobre Blood y Blood Browser. |
| [`docs/PLAN.md`](docs/PLAN.md) | Fases, criterios de aceptación y estado del plan. |
| [`docs/notas/`](docs/notas/) | Notas de cierre F0 y F4–F7 con mediciones y cómo reproducir. |
| [`docs/difusion/`](docs/difusion/) | Textos para listados MCP, posts, guion de demo y prompts de imágenes con Nano Banana. |

## Licencia

El código de Blood Frame está bajo licencia [MIT](LICENSE) © 2026 PixelCode25. Podés usarlo, modificarlo y redistribuirlo libremente citando el aviso de copyright.

Los assets de terceros incluidos en `fixtures/` conservan sus propias licencias: los iconos de `fixtures/terrenos/assets/icons/` son Material Icons (Apache 2.0, ver `NOTICE.md` y `LICENSE-Apache-2.0.txt`) y las fuentes de `fixtures/terrenos/assets/fonts/` pertenecen a sus autores (Fraunces e Inter, SIL Open Font License).

## Contribuir

Los issues y las ideas son bienvenidos. Si encontrás un bug, contá qué comando corriste, qué esperabas y qué salió; si podés, adjuntá el `doc.json` mínimo que lo reproduce. El repo se desarrolla en Blood: mirá [`docs/INVESTIGACION-BLOOD.md`](docs/INVESTIGACION-BLOOD.md) y fijate la versión del compilador en `package.blood` antes de tocar código.
