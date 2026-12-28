# Arquitectura propuesta — Lienzo

> Propuesta inicial (2026-12-28). Nada de esto está implementado y varias decisiones siguen abiertas (ver `CONTEXTO.md`).

## Principios

1. **Headless primero:** todo se maneja por CLI/MCP; el visor es un extra opcional.
2. **Liviano:** sin Chromium ni Electron; render con Blood Browser (26 MB) o con los paquetes de Blood; una sola pasada por comando; sin procesos residentes salvo el visor.
3. **El documento es la fuente de verdad:** un JSON con IDs estables y esquema versionado, diffable en git y editable por agentes.
4. **Renderizador intercambiable:** el núcleo no depende de Blood Browser; se conecta por una interfaz (`RenderBackend`).
5. **Determinista:** mismos datos → mismos IDs, mismo orden, mismo render.
6. **Todo output para agentes tiene versión JSON**: `--json` en la CLI y herramientas MCP equivalentes.

## Piezas

### 1. Documento (`.lienzo` / `doc.json`)

Esquema tentativo, en evolución:

```json
{
  "version": 1,
  "name": "Landing demo",
  "tokens": { "color": { "text": "#1a1a1a", "bg": "#f4efe3" }, "font": { "body": "Inter", "title": "Fraunces" }, "space": [0, 4, 8, 16, 24, 32, 48, 64] },
  "pages": [
    { "id": "p_home", "name": "Home", "children": [
      { "id": "f_hero", "type": "frame", "name": "Hero", "w": 1440, "h": 900, "layout": { "mode": "stack", "dir": "col", "gap": 24, "pad": 64 }, "fill": "$color.bg", "children": [
        { "id": "t_1", "type": "text", "text": "Terrenos en venta", "font": "$font.title", "size": 64, "weight": 700, "color": "$color.text" },
        { "id": "i_1", "type": "image", "src": "assets/casa.webp", "fit": "cover", "w": 640, "h": 360 }
      ] }
    ] }
  ]
}
```

- Tipos iniciales de nodo: `frame` (artboard o contenedor), `rect`, `text`, `image`, `group`. Otros (línea, ellipse, icono/SVG) después.
- Layout: al menos `stack` vertical/horizontal con `gap`, `pad`, `align`, `justify`, `wrap` y `grow`/`fixed`/`hug` (equivalente a flexbox); `grid` y restricciones más adelante.
- Estilos: tokens con referencia `$categoria.nombre`, overrides por nodo.
- Assets: `assets/` al lado del documento; las imágenes se referencian por ruta relativa.

### 2. Núcleo (Blood)

- Modelo en memoria + validación del documento.
- Operaciones atómicas: `add`, `update`, `remove`, `move`, `reorder` (por `id`, con índice/padre), `setToken`, `group`. Las operaciones devuelven el nodo resultante.
- **`batch` transaccional**: ejecuta N operaciones contra un snapshot; si una falla o el resultado no valida, **rollback** y devuelve error con la operación culpable.
- Undo/redo por comando o por archivo de historial (`.lienzo.history` o snapshots).
- La CLI escribe el JSON con formato canónico (orden fijo de claves, 2 espacios, UTF-8, `\n` final) para que el diff sea limpio.

### 3. Compilador documento → HTML/CSS

- Cada nodo del documento se traduce a un `<div data-id="...">` (o `<img>`/`<h1>` según el tipo) con clases generadas determinísticamente; `data-id` permite CruDar el `inspect` de vuelta al documento.
- Tokens → variables CSS (`:root { --color-bg: #f4efe3; }`).
- Auto-layout → flexbox/grid; posición absoluta para nodos sueltos.
- Fuentes: `@font-face` con archivos locales del proyecto; fallback a fuentes del sistema.
- El HTML/CSS se escribe en `out/render/index.html` (o se sirve por stdin/temporal) y es **también** un entregable: un HTML autónomo con el diseño.

### 4. Renderizador (interfaz `RenderBackend`)

- `screenshot(page, {fullPage, selector/área, scale, format})` → PNG/JPEG/WebP.
- `pdf(page)` → PDF (Blood Browser ya lo hace).
- `eval(page, script)` → resultado de un script en la página (para `inspect` y mediciones).
- Implementación inicial propuesta: **Blood Browser como subproceso** (`blood-browser serve` o `--cdp` para reusar la pestaña entre comandos y evitar pagar el lanzamiento en cada paso).
- Implementación alternativa: embeber los paquetes de Blood (`fonts`, `layout`, `raster`, `paint`) o el paquete `browser` de blood-web; o un renderizador propio con `raster`/`svg`/`image`.
- El backend que se use se registra en la salida (`render.backend`) para saber con qué motor se midió.

### 5. `inspect` (análisis visual para agentes)

Un script JS en la página devuelve, por cada `data-id`:

- rectángulo (x, y, w, h) relativo a la página y al frame;
- si desborda (`scrollWidth/Height > clientWidth/Height`, texto truncado, `overflow` distinto de visible);
- estilos computados relevantes (fuente, tamaño, color, fondo, radio, sombra);
- líneas de texto (con `Range.getClientRects`);
- alertas: nodos vacíos, texto fuera de su caja, imágenes faltantes o sin cargar, solapamientos entre hermanos.

Salida: JSON con lista de nodos + resumen (páginas, frames, nodos, alertas). Opcionalmente, una imagen anotada (outline de cajas + etiquetas de id) para que el agente «vea» la estructura.

### 6. `diff` y snapshots

- `diff docA docB` semántico: nodos agregados/quitados/modificados, con ruta e id.
- `diff imgA imgB` de píxeles: porcentaje distinto y bounding box de las diferencias (PNG).
- `snapshot` guarda `out/snapshots/<nombre>/` (documento + PNG + inspect.json). `check` compara contra el snapshot y falla si hay diferencias no aceptadas.

### 7. `lint`

- Contraste WCAG texto/fondo (por token y por par usado), desbordes, solapamientos, fuentes no cargadas, imágenes sin `alt`, textos con palabras repetidas o sin traducir (opcional), nodos sin nombre, estilos sueltos repetidos que podrían ser token.

### 8. Visor para el usuario

- `lienzo serve` levanta un servidor local mínimo (en Blood, `http`) que sirve `out/render/index.html` + los PNG generados, con **auto-recarga por SSE** (o polling simple) cuando cambia el documento.
- También `lienzo export --html` deja una carpeta estática para abrir o compartir sin servidor.
- No requiere instalar nada visible: el usuario lo abre en su navegador.

### 9. API para agentes

CLI (todos aceptan `--json` y códigos de salida claros):

| Comando | Qué hace |
|---|---|
| `lienzo init <dir>` / `doc new` | Crea documento y carpeta `assets/`. |
| `lienzo doc info` / `validate` | Resume o valida el documento. |
| `lienzo node add <tipo> ...` / `update <id>` / `remove <id>` / `move <id>` | Ediciones atómicas. |
| `lienzo batch archivo.json` | Varias operaciones, transaccional. |
| `lienzo render [--page N] [--scale 1] [--full] [--node id]` | PNG de página, región o nodo. |
| `lienzo inspect [--page N]` | JSON de cajas/estilos/alertas + imagen anotada opcional. |
| `lienzo lint` | Problemas de diseño/accesibilidad. |
| `lienzo diff a b [--pixels]` | Diferencias semánticas o de píxeles. |
| `lienzo snapshot <nombre>` / `verify` | Regresiones visuales. |
| `lienzo export --html/--svg/--pdf` | Entregables. |
| `lienzo serve` | Visor local. |
| `lienzo mcp` | Servidor MCP por stdio con las mismas herramientas. |

MCP (stdio, JSON-RPC; Blood tiene el paquete `mcp.stdio`, early): `get_document`, `get_tree`, `get_node`, `add_node`, `update_node`, `remove_node`, `batch`, `render`, `inspect`, `lint`, `diff`, `snapshot`, `verify`, `export`. Los agentes pueden pedir el PNG de un nodo y el JSON de inspect en una sola llamada (`observe`).

## Estructura futura del repo (tentativa)

```
Lienzo/
  AGENTS.md
  CONTEXTO.md
  README.md
  docs/                  (INVESTIGACION-BLOOD.md, ARQUITECTURA.md, PLAN.md, notas/)
  package.blood          (manifiesto Blood; versión de compilador fijada)
  src/                   (código Blood: doc, ops, css, render, inspect, lint, cli, mcp, serve)
  tests/                 (tests Blood; fixtures de documentos)
  fixtures/              (documentos de ejemplo; p. ej. una copia del diseño de terrenos)
  assets/                (imágenes de los documentos de ejemplo)
  out/                   (generados; ignorado por git)
```

## Decisiones abiertas

- ¿Blood Browser subproceso (más fiel y completo) o paquetes embebidos (más liviano y sin proceso hijo) o los dos?
- ¿Se compila el documento a HTML/CSS (reutiliza todo el ecosistema y coincide con el entregable web) o se dibuja con `raster`/`svg` directo?
- ¿Un archivo JSON por proyecto o carpeta con `doc.json` + `assets/` + `out/`?
- Extensión del documento (`.lienzo`, `.lj`) y del comando.
- Nivel de fidelidad y soporte CSS mínimo del spike.