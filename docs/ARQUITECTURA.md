# Arquitectura — Lienzo (F1 + F2 + F3 implementados)

> Actualizado el 2026-12-28 al cerrar F2 y F3. Describe el esquema v1 (sin cambios de contrato) y los comandos tal como están implementados en `src/`.

## Principios

1. **Headless primero:** todo se maneja por CLI (`--json`) o MCP por stdio; el visor es un servidor HTTP local mínimo.
2. **Liviano:** sin Chromium/Electron; render con Blood Browser como subproceso; sin procesos residentes salvo `serve` mientras se lo usa. Binario de la CLI ≈ 1,35 MB; `serve` ocioso ≈ 3 MB de RSS; comandos comunes (`validate`, `lint`, `diff`, `token list`) ≈ 1 ms y pico ≈ 12 MB.
3. **El documento es el contrato:** `doc.json` versionado, con IDs estables, diffable y editable por agentes. **El esquema v1 no cambió en F2/F3**; solo se agregaron operaciones sobre él.
4. **Renderizador intercambiable:** la CLI solo llama a `lienzo.backend` (`screenshot`, `eval_json`, `inspect_script`). Cambiar de motor es reemplazar ese módulo.
5. **Determinista:** mismo documento → mismo JSON canónico (orden fijo, 2 espacios, UTF-8, `\n` final), mismos IDs, mismo orden y mismo hash. `inspect.json`, `lint`, `diff` y las respuestas `--json` y MCP también son deterministas.
6. **Todo output para agentes tiene modo `--json`** y códigos de salida 0 (ok), 1 (error de comando o verificación fallida), 2 (uso).

## Estructura del proyecto en disco

```
proyecto/
  doc.json        documento (esquema v1); es la fuente de verdad
  assets/         imágenes referenciadas por src (relativo a esta carpeta)
  .lienzo/
    history/undo/000001.json   pila de undo (textos canónicos previos)
    history/redo/000001.json   pila de redo
    tmp/batch.json             temporal del lote por MCP (se borra al terminar)
  out/
    render/index.html   HTML/CSS autónomo generado
    render/index.png    captura de todas las páginas (viewport)
    render/<page_id>.png captura por página (selector de la página)
    inspect.json        análisis de cajas/estilos/alertas
    snapshots/<name>/   doc.json, index.html, index.png, <page>.png, inspect.json, snapshot.json
    verify/             salida temporal de `verify` (se regenera y compara)
  <export>/           salida de `export --html`: index.html + assets/
```

## Esquema del documento (versión 1, sin cambios)

```json
{
  "version": 1,
  "name": "Demo Lienzo",
  "tokens": {
    "color.bg": "#f4efe3",
    "font.body": "Inter, sans-serif"
  },
  "pages": [
    {
      "id": "p_1",
      "name": "Pagina 1",
      "children": [
        {
          "id": "f_home",
          "type": "frame",
          "name": "Home",
          "w": 960,
          "h": 540,
          "fill": "$color.bg",
          "radius": 0,
          "grow": false,
          "layout": {
            "mode": "stack",
            "dir": "col",
            "gap": 20,
            "pad": 48,
            "align": "start",
            "justify": "center",
            "wrap": false
          },
          "children": [
            {
              "id": "t_title",
              "type": "text",
              "text": "Diseño headless en Blood",
              "font": "$font.body",
              "size": 48,
              "weight": 700,
              "color": "$color.text",
              "line_height": 0,
              "align": "left"
            },
            {
              "id": "i_logo",
              "type": "image",
              "w": 96,
              "h": 96,
              "src": "logo.png",
              "fit": "contain"
            }
          ]
        }
      ]
    }
  ]
}
```

- **Raíz:** `version` (solo se acepta `1`), `name` (texto), `tokens` (mapa `nombre → valor CSS`), `pages` (al menos una). No hay campos nuevos en F2/F3.
- **Página:** `id`, `name` (opcional), `children` (nodos de nivel superior).
- **Nodos:** `id`, `type`, `name`, `w`, `h`, `fill`, `radius`, `grow`, `layout`, `children`, y según el tipo:
  - `text`: `text`, `font`, `size`, `weight`, `color`, `line_height`, `align`.
  - `image`: `src`, `fit`.
- **Tipos:** `frame`, `group`, `rect`, `text`, `image`. Solo `frame` y `group` admiten `children`.
- **IDs:** empiezan con letra minúscula y siguen con `a-z`, `0-9` o `_`; únicos en todo el documento (incluidas páginas).
- **Medidas:** enteros sin signo en píxeles (`u64`); `w: 0` o `h: 0` significa automático.
- **Tokens:** nombre con `a-zA-Z0-9_-.`; valor no vacío y sin `;`, `{`, `}` ni saltos de línea. Se referencian con `$nombre` en `fill`, `font` y `color`; el compilador los emite como variables CSS `:root` (`--color-bg`, `--font-body`). Desde F2 se editan con `token set/remove/list`.
- **Layout:** `mode` ∈ `"none" | "stack"`; `dir` ∈ `"col" | "row"`; `align` ∈ `start | center | end | stretch`; `justify` ∈ `start | center | end | between`; `gap` y `pad` en px; `wrap` booleano. `stack` compila a flexbox; `grow` agrega `flex: 1 1 0%`.
- **Imágenes:** `src` relativo a `assets/`, sin rutas absolutas ni `..`; `fit` ∈ `cover | contain | fill`.
- **Texto:** `size` > 0 y `color` obligatorios; `align` ∈ `left | center | right`.
- **JSON canónico:** claves en orden fijo (`version, name, tokens, pages`; en nodos `id, type, name, w, h, text, font, fill, radius, grow, size, weight, color, line_height, align, src, fit, layout, children`), 2 espacios de sangría, tokens ordenados por nombre, valores por defecto omitidos y `\n` final. El orden de entrada de claves no importa al parsear. `node update` sin cambios no altera el hash.

## Módulos (Blood 0.0.25)

| Archivo | Responsabilidad |
|---|---|
| `src/model.blood` | Tipos, parseo, validación, emisión canónica, consultas y edición de árbol (copy-on-write), documento `blank`, tokens (`set_token`, `remove_token`). |
| `src/html.blood` | Compilador documento → HTML/CSS autónomo: `data-id`/`data-type` en cada nodo, tokens `:root`, estilos inline, prefijo de assets parametrizable (`compile_with_prefix`; `compile` usa `../../assets/`). |
| `src/backend.blood` | Interfaz con el renderizador: `screenshot`, `eval_json` e `inspect_script` sobre `blood-browser` como subproceso (timeout 120 s). |
| `src/cli.blood` | Comandos, parseo de opciones, lectura/escritura atómica de `doc.json`, historial, salida JSON y códigos de error. |
| `src/batch.blood` | Lote transaccional: aplica ops sobre una copia y valida al final; si algo falla no guarda nada. |
| `src/history.blood` | Pilas de undo/redo en `.lienzo/history/{undo,redo}/NNNNNN.json`; cada mutación apila el documento previo y `push_undo` limpia redo. |
| `src/lint.blood` | Lint estático (sin Blood Browser): `empty_text`, `image_missing` y contraste WCAG (`contrast`) con herencia de fondo y resolución de tokens. |
| `src/png.blood` | Decodificador/encoder PNG 8-bit (RGB/RGBA/gris, sin entrelazar, filtros 0–4) y `diff_files` con imagen de diferencias opcional. |
| `src/diff.blood` | Diff semántico de documentos: cambios por nodo/página/token con IDs y campos afectados. |
| `src/mcp.blood` | Servidor MCP por stdio (JSON-RPC 2.0 por líneas); traduce `tools/call` a la CLI usando `self_path` y devuelve el texto JSON. |
| `src/serve.blood` | Visor HTTP local (`std.sys.Net`): compila el HTML en cada request, sirve assets/render y expone `/__state` para auto-recarga. |
| `src/model_tests.blood`, `batch_tests.blood`, `png_tests.blood`, `diff_tests.blood` | Tests unitarios (`blood test`: 17 tests). |
| `tests/integration.sh` | Integración real: build, fixture, F1, F2 y F3 (MCP y serve incluidos). |

## Comandos implementados

```
lienzo init [dir] [--name NOMBRE]
lienzo doc validate
lienzo node add <parent_id> '<json>'
lienzo node update <id> '<json>'
lienzo node remove <id>
lienzo token set <nombre> <valor>
lienzo token remove <nombre>
lienzo token list
lienzo batch <archivo.json|->
lienzo undo | lienzo redo
lienzo render [--page ID] [--viewport WxH] [--out DIR] [--node ID | --region X,Y,W,H] [--scale N]
lienzo inspect [--page ID] [--viewport WxH] [--out DIR]
lienzo observe [--page ID] [--viewport WxH] [--out DIR]
lienzo diff <a> <b> [--diff salida.png]
lienzo lint
lienzo snapshot <nombre> [--page ID] [--viewport WxH]
lienzo verify <nombre> [--tolerance N]
lienzo export --html <dir> [--page ID]
lienzo mcp
lienzo serve [--port N]
lienzo version
lienzo help
```

Reglas generales:

- `--json` es global y puede ir en cualquier posición; éxito `{"ok":true,...}`, error `{"ok":false,"error":{"kind":"...","message":"..."}}`. Códigos: 0 ok, 1 error de comando / verify distinto, 2 uso.
- **Mutaciones e historial:** `node add/update/remove`, `token set/remove` y cada `batch` exitoso apilan una entrada en undo (un batch = un paso). Un `update` sin cambios no altera el archivo.
- `node add`: asigna ID automático si el payload no trae `id`; el padre puede ser una página o un `frame`/`group`.
- `node update`: combina el JSON sobre el nodo existente; `layout` reemplaza el objeto completo. No se puede cambiar `id` a uno existente.
- `node remove`: quita el nodo y su subárbol; falla si el ID no existe.
- `init`: crea `doc.json` canónico, `assets/` y `out/`; falla si ya hay documento.
- `render`: compila `<out>/render/index.html` y captura `index.png` + `<page_id>.png` (modo `full`, el de siempre). `--page` limita páginas, `--viewport WxH` pisa el viewport (por defecto ancho de la página más ancha × 900), `--out` cambia la carpeta de salida.
  - `--node ID`: captura solo ese nodo (selector `[data-id="ID"]`) en `<out>/render/<ID>.png` (modo `node`); el ID tiene que existir (y pertenecer a `--page` si se indicó). No captura `index.png` ni las páginas.
  - `--region X,Y,W,H`: captura la base (`index.png`, o `<page>.png` con `--page`), recorta el rectángulo y lo guarda en `<out>/render/region.png` (modo `region`); falla si la región se sale de la imagen. La base intermedia se borra.
  - `--scale N`: escala del dispositivo (0.1..8, admite decimales) que se pasa a Blood Browser; en `--node` y `--region` se usa al capturar y `--region` se mide sobre la imagen ya escalada. 
  - `--node` y `--region` no se combinan; el JSON agrega `mode` (`full|node|region`), `node`, `region` y `scale`.
- `inspect`: compila el HTML, evalúa el script en Blood Browser y escribe `<out>/inspect.json`; reporta páginas, nodos y alertas.
- `observe`: hace render + inspect en una sola pasada (mismo HTML, mismas capturas que `render` y `inspect.json` como `inspect`); el JSON trae `html`, `screenshots`, `inspect`, `pages`, `nodes`, `alerts` y `viewport`.

### F2: tokens, batch, historial, lint, diff, snapshots y export

- `token set <nombre> <valor>`: crea o actualiza; output incluye tokens ordenados. `token remove <nombre>`: falla si el token está referenciado; `token list`: lista ordenada con `count`. Si el token no existe, el error es `invalid`.
- `batch <archivo.json|->`: el archivo (o stdin con `-`) es `{"ops":[...]}`. Ops soportadas:
  - `{"op":"add","parent":"id","node":{...}}`
  - `{"op":"update","id":"...","patch":{...}}`
  - `{"op":"remove","id":"..."}`
  - `{"op":"token_set","name":"...","value":"..."}`
  - `{"op":"token_remove","name":"..."}`
  Si cualquier op falla no se guarda nada y el error es `{"kind":"batch","message":"...","index":N,"op":"..."}` con `index` en base 1. Éxito: `{"ok":true,"command":"batch","ops":N,"nodes":..,"tokens":..,"file":"doc.json"}`.
- `undo` / `redo`: restauran el documento previo/siguiente desde las pilas; output incluye `nodes`, `undo` y `redo` (profundidades). Si no hay nada que deshacer/rehacer: error `empty` (exit 1).
- `lint`: corre sobre `doc.json` sin navegador. Reporta `empty_text` (texto vacío o solo espacios), `image_missing` (sin `src` o `assets/<src>` inexistente) y `contrast` (WCAG: mínimo 4.5:1; 3.0:1 para texto grande ≥24 px o ≥19 px con weight ≥700; resuelve `$tokens` y hereda `fill` del contenedor, fondo blanco por defecto). Output `{"ok":true,"command":"lint","clean":bool,"count":N,"issues":[{"kind","id","page","message"}]}`; el comando sale 0 aunque haya issues (el agente decide por `clean`/`count`). Los desbordes se siguen detectando con `inspect` (necesitan layout real).
- `diff <a> <b> [--diff salida.png]`: si alguno termina en `.png` compara píxeles de dos PNG iguales en tamaño y devuelve `kind:"png"`, `width`, `height`, `pixels`, `total`, `has_diff`, `bounds` (o `null`) y `diff` (ruta o `null`); `--diff` escribe una imagen marcando diferencias en rojo. Si no, compara dos `doc.json` semánticamente y devuelve `kind:"doc"`, `changed`, `count`, `changes` (`node_added/node_removed/node_changed/page_*​/token_*` con IDs y campos).
- `snapshot <nombre>`: nombre válido `[A-Za-z0-9._-]+`; borra el snapshot previo de ese nombre y escribe en `out/snapshots/<nombre>/`: `doc.json`, `index.html` (prefijo `../../../assets/`), `index.png`, `<page>.png`, `inspect.json` y `snapshot.json` (`name`, `page`, `viewport_w`, `viewport_h`). El `inspect.json` del snapshot/verify normaliza el prefijo de assets a `assets/` para que sea comparable entre carpetas.
- `verify <nombre> [--tolerance N]`: renderiza el estado actual en `out/verify/` con el page/viewport del snapshot y compara: (1) diff semántico del doc, (2) `inspect.json` exacto, (3) cada PNG por píxeles distintos con umbral `tolerance` (por defecto 0). Devuelve `match`, `doc_changes`, `inspect_match`, `images:[{file,pixels,ok}]`, `differing_pixels`, `tolerance`, `mismatches`; sale 0 si todo coincide y 1 si no.
- `export --html <dir> [--page ID]`: compila el HTML con prefijo `assets/`, lo escribe en `<dir>/index.html`, copia recursivamente `assets/` a `<dir>/assets/` y devuelve `dir`, `html`, `assets`, `page`. Es autocontenido para abrir con un servidor estático o `file://`.

### F3: MCP, visor y export

- **MCP por stdio (`lienzo mcp`):** JSON-RPC 2.0, un mensaje por línea (sin Content-Length). Métodos: `initialize` (devuelve protocolVersion, `capabilities.tools`, `serverInfo:{name:"lienzo",version:"0.1.0"}`), `ping`, `tools/list`, `tools/call`; ignora `notifications/*`. Errores JSON-RPC: -32700 JSON inválido, -32600 falta `method`, -32601 método desconocido, -32602 params inválidos; los `tools/call` devuelven `{"content":[{"type":"text","text":"<json o error>"}],"isError":bool}` en vez de error de protocolo. `isError:true` trae el JSON de error de la CLI. Son **19 herramientas**: `get_document` (lee `doc.json` directo), `validate`, `add_node`, `update_node`, `remove_node`, `token_set`, `token_remove`, `list_tokens`, `batch` (acepta `ops` o `file`; con `ops` escribe un temporal `.lienzo/tmp/batch.json` y lo borra), `undo`, `redo`, `render` (acepta `node`, `region` y `scale`), `inspect`, `observe`, `diff`, `lint`, `snapshot`, `verify`, `export_html`. Cada herramienta reutiliza la CLI ejecutando el propio binario (`self_path`) con `--json` y timeout de 180 s; el proceso MCP no duplica lógica.
- **Visor (`lienzo serve [--port N]`):** por defecto puerto 4173 (1..65535 validado); valida `doc.json` antes de arrancar y escucha en `127.0.0.1`. HTTP/1.1 mínimo, una conexión a la vez (aceptación bloqueante), `Connection: close` y `Cache-Control: no-store`.
  - `GET /` (o `/index.html`): compila `doc.json` en cada request con prefijo `/assets/` e inyecta al final un script que consulta `/__state` cada 600 ms y hace `location.reload()` cuando cambia la revisión.
  - `GET /__state`: `{"rev":"<fnv1a-64 en hex de 16 dígitos>"}` calculado sobre el texto de `doc.json`.
  - `GET /assets/<rel>`: sirve `assets/<rel>`; `GET /render/<rel>`: sirve `out/render/<rel>`.
  - `Content-Type` por extensión (html, css, js, json, png, jpeg, gif, webp, svg, ico, woff/woff2/ttf, txt; si no, `application/octet-stream`).
  - Rechaza `..`, `\` y rutas absolutas relativas (`403 Forbidden`) antes de tocar el disco; 404 para el resto; 405 para métodos distintos de GET.
  - Con `--json` imprime `{"ok":true,"command":"serve","port":N,"url":"http://127.0.0.1:N/"}` antes de quedar escuchando.

## Formato de `inspect.json`

```json
{
  "version": 1,
  "pages": [
    {
      "id": "p_1",
      "box": { "x": 0, "y": 0, "w": 960, "h": 780 },
      "nodes": [
        {
          "id": "f_home",
          "type": "frame",
          "parent": null,
          "box": { "x": 0, "y": 0, "w": 960, "h": 540 },
          "style": {
            "display": "flex", "backgroundColor": "rgb(...)", "color": "rgb(...)",
            "fontFamily": "...", "fontSize": "16px", "fontWeight": "400",
            "lineHeight": "normal", "textAlign": "left", "borderRadius": "0px",
            "gap": "normal", "paddingTop": "0px", "paddingRight": "0px",
            "paddingBottom": "0px", "paddingLeft": "0px",
            "alignItems": "flex-start", "justifyContent": "flex-start",
            "flexDirection": "column", "objectFit": "fill"
          },
          "overflow": { "x": false, "y": false },
          "alerts": []
        }
      ]
    }
  ],
  "alerts": [
    { "id": "f_tight", "page": "p_1", "kind": "overflow_x", "message": "..." }
  ]
}
```

- Las cajas son enteras y relativas a la página (`box` de página en coordenadas de la página; nodos relativos a su página).
- **Alertas por nodo:** `overflow_x`/`overflow_y` (solo en `frame`, comparando `scrollWidth/Height` con `clientWidth/Height`, tolerancia 1 px), `overflow` derivada cuando hay desborde en cualquier eje, `empty_text` en textos vacíos o solo con espacios, `image_missing` si la imagen no cargó (`!complete` o `naturalWidth == 0`).
- La lista superior `alerts` contiene las alertas globales (`overflow_x`, `overflow_y`, `empty_text`, `image_missing`) con `id`, `page`, `kind` y `message`.

## Decisiones cerradas en F2/F3

- `lint` es estático (sin Blood Browser) para ser rápido y determinista; el desborde real sigue en `inspect`.
- Historial en archivos numerados dentro de `.lienzo/history/{undo,redo}` (sin base de datos); un `batch` es un solo paso de undo.
- `snapshot` guarda todo lo necesario para comparar sin el backend (doc, HTML, PNG, inspect, metadata); `verify` re-renderiza en `out/verify/` y exige doc + inspect + PNG iguales (con tolerancia opcional de píxeles). Los prefijos de assets en mensajes de `inspect` se normalizan para que snapshot y verify sean comparables.
- MCP reutiliza la CLI (no hay lógica duplicada) y habla JSON-RPC por líneas; `batch` con `ops` pasa por `.lienzo/tmp/batch.json`.
- Visor con polling a `/__state` (cada 600 ms) en vez de SSE: menos código y más robusto para un servidor de un solo hilo; el HTML se recompila en cada request, así que no hay caché que invalidar.
- `export --html` produce una carpeta autocontenida con prefijo `assets/`, apta para hosting estático o `file://`.
- `observe` es un comando propio (no encadena procesos): compila una vez y reutiliza el mismo HTML para capturas e inspección. `--region` recorta el PNG localmente con `lienzo.png` en vez de depender de opciones extra del navegador.

## Pendiente (fuera de F2/F3 cerrados)

- F4: grid/restricciones, estilos reutilizables, fuentes propias, fixture de terrenos y comparación con Lunacy.
- F5: export SVG/PDF, iconos/SVG, más tipos de nodo, plantillas, integración con `bloodmotion`.