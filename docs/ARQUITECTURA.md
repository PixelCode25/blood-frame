# Arquitectura — Blood Frame (F1 a F7 implementados)

> Actualizado el 2026-12-28 al cerrar F7. Describe el **esquema v4** y los comandos
> tal como están implementados en `src/`.

## Principios

1. **Headless primero:** todo se maneja por CLI (`--json`) o MCP por stdio; el visor local (`serve`) agrega edición visual mínima sobre el mismo `doc.json`, sin app de escritorio.
2. **Liviano:** sin Chromium/Electron; render con Blood Browser como subproceso (o `blood-browser serve` opt-in vía `BLOODFRAME_RENDERER`); sin procesos residentes propios salvo `serve` mientras se lo usa. Binario de la CLI ≈ 1,92 MB (1.917.104 bytes); `serve` ocioso ≈ 3,3 MB de RSS; comandos comunes (`validate`, `lint`, `diff`, `token list`, `template list`) ≈ 1 ms; `init --template` ≈ 1–1,4 ms; `render` del fixture terrenos ≈ 128 ms; `inspect` ≈ 24 ms; `export --svg/--pdf/--film` del fixture ≈ 28/64/28 ms; video del poster 2 s a 10 fps `draft` ≈ 0,46 s; plantillas nuevas: `render` deck/social/a4 ≈ 172/80/87 ms y `export --pdf` ≈ 114/58/63 ms. El renderer compartido acelera documentos livianos (demo: render 39 vs 57 ms, inspect 11,7 vs 24 ms) pero no pesados (terrenos: 192 vs 159 ms) por el inline base64 de assets.
3. **El documento es el contrato:** `doc.json` versionado, con IDs estables, diffable y editable por agentes. **F6 sube el formato a v4** (medidas f64, gradientes, nodo `path`, `animations`); `parse` lee v1–v4 y guarda normalizado como v4.
4. **Renderizador intercambiable:** la CLI solo llama a `bloodframe.backend` (`screenshot`, `eval_json`, `inspect_script`). Cambiar de motor es reemplazar ese módulo.
5. **Determinista:** mismo documento → mismo JSON canónico (orden fijo, 2 espacios, UTF-8, `\n` final), mismos IDs, mismo orden y mismo hash. `inspect.json`, `lint`, `diff`, las respuestas `--json`/MCP y el render (HTML y PNG) también son deterministas.
6. **Todo output para agentes tiene modo `--json`** y códigos de salida 0 (ok), 1 (error de comando o verificación fallida), 2 (uso).
7. **Alcance general:** el mismo documento y motor sirven para páginas y apps web, presentaciones de varias páginas, carteles, piezas para redes e impresión. El tamaño y la cantidad de páginas los define el documento; las plantillas cubren los formatos comunes (ver «F7»).

## Estructura del proyecto en disco

```
proyecto/
  doc.json        documento (esquema v4); es la fuente de verdad
  assets/         imágenes (`src` de nodos) y fuentes (`src` de fonts), relativos a esta carpeta
  .bloodframe/
    history/undo/000001.json   pila de undo (textos canónicos previos)
    history/redo/000001.json   pila de redo
    tmp/batch.json             temporal del lote por MCP (se borra al terminar)
    tmp/export.html            temporal para medir páginas con Blood Browser (se borra al terminar)
    tmp/video/                 film temporal para export --video (se borra al terminar)
  out/
    render/index.html   HTML/CSS autónomo generado
    render/index.png    captura de todas las páginas (viewport)
    render/<page_id>.png captura por página (selector de la página)
    inspect.json        análisis de cajas/estilos/alertas
    snapshots/<name>/   doc.json, index.html, index.png, <page>.png, inspect.json, snapshot.json
    verify/             salida temporal de `verify` (se regenera y compara)
  <export>/           salida de export: --html (index.html + assets/); --pdf (<page>.pdf);
                      --svg (<page>.svg + assets/); --film (index.html + assets/);
                      --video (<archivo>.mp4)
  golden/             (fixtures) salida de referencia: index.html, inspect.json, PNG
```

## Esquema del documento (versión 4)

```json
{
  "version": 3,
  "name": "Demo Blood Frame",
  "tokens": {
    "color.bg": "#f4efe3",
    "color.ink": "#14231b"
  },
  "fonts": [
    { "family": "Fraunces", "src": "fonts/fraunces.woff2", "weight": "100 900" },
    { "family": "Fraunces", "src": "fonts/fraunces-italic.woff2", "weight": "100 900", "style": "italic" },
    { "family": "Inter", "src": "fonts/inter.woff2", "weight": "100 900" }
  ],
  "styles": {
    "card": {
      "fill": "$color.bg",
      "radius": 22,
      "stroke": "$color.line",
      "stroke_w": 1,
      "shadow": "0 18px 40px rgba(20,35,27,0.15)"
    },
    "h1": { "font": "Fraunces", "size": 96, "weight": 700, "line_height": 96, "color": "$color.ink" },
    "kicker": { "font": "Inter", "size": 13, "weight": 600, "color": "$color.ink", "letter_spacing": 140 }
  },
  "animations": [
    { "node": "t_title", "property": "opacity", "keys": [0, 1], "start": 0.1, "duration": 0.6, "ease": "out" }
  ],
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
              "w": 700,
              "pos": { "x": 88, "y": 80 },
              "style": "$h1",
              "color": "$color.ink"
            },
            {
              "id": "i_logo",
              "type": "image",
              "w": 96,
              "h": 96,
              "src": "logo.png",
              "fit": "contain"
            },
            { "id": "dot", "type": "ellipse", "w": 24, "h": 24, "fill": "$color.accent" },
            { "id": "wa", "type": "icon", "w": 24, "h": 24, "src": "icons/wa.svg", "fill": "$color.ink" },
            { "id": "curve", "type": "path", "w": 200, "h": 80, "d": "M 0 80 C 40 0, 160 0, 200 80 Z", "fill": "$color.accent" },
            { "id": "card", "type": "rect", "w": 200.5, "h": 120, "radius": 12.5, "fill": "linear-gradient(135deg, #ff7a18 0%, #af002d 100%)" }
          ]
        }
      ]
    }
  ]
}
```

- **Raíz:** `version` (se exige `4` al validar; `parse` acepta `1`–`4` y los normaliza a 4; otras versiones se conservan y `validate` falla con `unsupported version`), `name`, `tokens`, `fonts`, `styles`, `animations`, `pages` (al menos una).
- **Página:** `id`, `name` (opcional), `children` (nodos de nivel superior).
- **Tokens:** nombre `a-zA-Z0-9_-.`; valor no vacío y sin `;`, `{`, `}` ni saltos de línea (puede ser un color, fuente o gradiente CSS). Se referencian con `$nombre` en `fill`, `stroke`, `font` y `color`; el compilador los emite como variables CSS `--nombre` en `:root`.
- **Fuentes (`fonts`):** lista de `@font-face`:
  - `family`: no vacío y sin comillas, `;`, `{`, `}`, `<`, `>` ni saltos de línea.
  - `src`: relativo a `assets/`, sin `/` inicial, sin `..` ni `://`, sin comillas/espacios/llaves.
  - `weight`: `"400"` por defecto, o un rango ascendente `"100 900"` (1..1000).
  - `style`: `normal` (por defecto) o `italic`.
  - Se emiten como `@font-face` con `font-display: block` y `format(...)` según extensión (`woff2`, `woff`, `ttf`, `otf`); ordenadas por `family|style|weight|src`.
- **Estilos (`styles`):** mapa `nombre → objeto` con nombre de estilo válido (`valid_id`, único) y un subconjunto de campos de nodo en orden fijo: `w, h, fill, radius, grow, stroke, stroke_w, shadow, italic, min_w, max_w, min_h, max_h, font, size, weight, color, line_height, letter_spacing, align, layout`. Se validan las refs de tokens (`fill`, `stroke`, `font`, `color`), el `layout`, el `shadow` y `letter_spacing` (-200..1000). Se emiten ordenados por nombre.
  - **Resolución (`merge_style` / `apply_style` / `resolve_tree`):** un nodo con `style: "$nombre"` (se acepta también `"nombre"` sin `$`, y `to_json` siempre emite `"$nombre"`) hereda del estilo los campos que dejó en default: `w=0`, `h=0`, `fill=""`, `radius=0`, `grow=false`, `stroke=""`, `stroke_w=0`, `shadow=""`, `min/max=0`, `layout.mode="none"` y, si es texto, `font=""`, `size=0`, `weight=0`, `color=""`, `line_height=0`, `letter_spacing=0`, `italic=false`, `align="left"`. El nodo pisa con cualquier valor no-default. La validación de texto/layout se hace sobre el nodo efectivo; HTML y lint resuelven estilos recursivamente por subárbol.
- **Nodos:** campos de v1 (`id`, `type`, `name`, `w`, `h`, `fill`, `radius`, `grow`, `layout`, `children`; según tipo: `text`, `font`, `size`, `weight`, `color`, `line_height`, `align` para texto; `src`, `fit` para imagen) más los de v2:
  - `stroke` (color o `$token`) y `stroke_w` (1..64; si falta, el borde se dibuja de 1 px).
  - `shadow`: valor CSS de `box-shadow` (sin `;`, `{`, `}` ni saltos de línea).
  - `italic`: booleano (texto).
  - `min_w`, `max_w`, `min_h`, `max_h`: restricciones de tamaño (`min ≤ max` cuando el máximo está definido).
  - `pos`: `{ "x": i64, "y": i64 }` (posicionamiento absoluto respecto del frame padre, admite negativos); se omite si no está.
  - `style`: referencia `"$nombre"` a un estilo de `styles`.
  los de **v3**:
  - `letter_spacing` (solo texto): entero `i64` en milésimas de em (-200..1000; `-30` = `-0.03em`, `140` = `0.14em`). Se compila a `letter-spacing: N em` (decimal recortado con `fmt_em`); también vale en estilos.
  - `icon`: nodo de tipo `icon` con `src` obligatorio, relativo a `assets/`, sin `..` ni `/` inicial, terminado en `.svg`; el color se toma de `fill` (token o color) y el SVG se pinta como máscara CSS (`mask`/`-webkit-mask` center/contain) en HTML; en SVG exportado se incrusta el contenido del archivo con el `fill` del nodo.
  - `ellipse`: nodo de tipo `ellipse` (círculo/elipse); usa `fill` y borde como `rect`, pero se compila con `border-radius: 50%`.
- **y los de v4:** `path` (ver «Tipos») y `animations` a nivel raíz (ver «Animaciones»).
- **Tipos:** `frame`, `group`, `rect`, `ellipse`, `text`, `image`, `icon` y `path`. Solo `frame` y `group` admiten `children`; `fill` es válido en `frame`, `group`, `rect`, `ellipse`, `icon` y `path`.
  - **`path`:** `d` obligatorio (datos SVG, máx. 4000 bytes; coordenadas en un `viewBox` `0 0 w h`), `w`/`h` > 0. `fill` y `stroke`/`stroke_w` pintan el trazo. En HTML se emite `<svg class="n path" viewBox="..."><path .../></svg>`; en SVG exportado, `<path transform="translate(x y)">`.
- **IDs:** empiezan con letra minúscula y siguen con `a-z`, `0-9` o `_`; únicos en todo el documento (incluidas páginas).
- **Medidas:** números `f64` en píxeles, admiten decimales (`12.5`, `1080.25`); `w: 0` o `h: 0` significa automático; `pos` admite negativos. El JSON canónico quita el `.0` (`96`, no `96.0`) y conserva decimales reales. `letter_spacing` sigue siendo entero en milésimas de em. `fill` acepta `linear-gradient(...)`, `radial-gradient(...)` o `conic-gradient(...)` (también vía token).
- **Layout:** `mode` ∈ `"none" | "stack" | "grid"`; `dir` ∈ `"col" | "row"`; `gap`, `pad`, `pad_x`, `pad_y` en px (0..2000; `pad_x/pad_y` pisan `pad` por eje); `cols` (1..24) obligatorio en `grid` y prohibido si el modo no es grid; `align` ∈ `start | center | end | stretch`; `justify` ∈ `start | center | end | between`; `wrap` booleano. `stack` compila a flexbox; `grid` a `display: grid; grid-template-columns: repeat(cols, 1fr)`; `grow` agrega `flex: 1 1 0%`.
- **Imágenes:** `src` relativo a `assets/`, sin rutas absolutas ni `..`; `fit` ∈ `cover | contain | fill`.
- **Texto:** `size` > 0 y `color` obligatorios (también si vienen de un estilo); `align` ∈ `left | center | right`. El compilador fija `font-optical-sizing: none` en todos los textos para usar los ejes por defecto de la fuente (ver decisiones de F4).
- **Animaciones (`animations`):** lista de tracks `{ "node": ID, "property": "opacity|x|y|scale|rotate", "keys": [n0, n1, ...], "start": s, "duration": d, "ease": "linear|in|out|in_out" }`.
  - `keys` tiene ≥ 2 números finitos equiespaciados; `opacity` en 0..1. `start >= 0`, `duration > 0`, fin ≤ 3600 s; `ease` por defecto `"out"`, `start` por defecto `0`, `duration` por defecto `1`. No puede haber dos tracks del mismo `node`+`property`. Los tiempos son relativos al clip de la página del nodo. `diff` reporta `animation_added/removed/changed`. `export --film/--video` extiende la duración de los clips a `max(duration, ceil(fin))` si hace falta.
- **JSON canónico:** claves en orden fijo:
  - raíz: `version, name, tokens, fonts, styles, animations, pages`; `tokens` ordenados por nombre; `fonts` por `family|style|weight|src`; `styles` por nombre; valores por defecto omitidos.
  - nodos: `id, type, name, w, h, text, font, fill, radius, grow, stroke, stroke_w, shadow, italic, min_w, max_w, min_h, max_h, pos, style, d, size, weight, color, line_height, letter_spacing, align, src, fit, layout, children`.
  - layout: `mode, dir, gap, pad, pad_x, pad_y, cols, align, justify, wrap`.
  - fuente: `family, src, weight` (si ≠ `"400"`), `style` (si ≠ `"normal"`).
  - animación: `node, property, keys, start` (si ≠ 0), `duration` (si ≠ 1), `ease` (si ≠ `"out"`).
  - 2 espacios de sangría, UTF-8, `\n` final. El orden de entrada de claves no importa al parsear. `node update` sin cambios no altera el hash.

## Módulos (Blood 0.0.25)

| Archivo | Responsabilidad |
|---|---|
| `src/model.blood` | Tipos, parseo (v1–v4→v4), validación, emisión canónica, consultas y edición de árbol (copy-on-write), documento `blank`, tokens, fuentes (`check_font`), estilos (`find_style`, `has_style`, `merge_style`, `apply_style`, `resolve_tree`), `validate_tree`, validación de `path` y `animations`, `fmt_num`, `ceil_f64`, `animations_end`. |
| `src/html.blood` | Compilador documento → HTML/CSS autónomo: `data-id`/`data-type`/`data-src`, tokens `:root`, `@font-face`, resolución de estilos, estilos inline con decimales (borde, sombra, min/max, posición absoluta, grid, padding asimétrico, itálica, `font-optical-sizing: none`, `letter-spacing`, `ellipse` con `border-radius: 50%`, `icon` con máscara, `path` como SVG inline, gradientes como `background`), prefijo de assets parametrizable (`compile_with_prefix`; `compile` usa `../../assets/`), `fmt_em` y `compile_film` (composición HyperFrames-style + timeline JS determinista `window.__timelines.main.totalTime(t)`). |
| `src/backend.blood` | Interfaz con el renderizador: `screenshot`, `eval_json`, `inspect_script`, `svg_script` (mide cajas, líneas, caracteres, clips, estilos, `backgroundImage` y paths para exportar) y `pdf` (`blood-browser pdf`). Usa `blood-browser` como subproceso (timeout 120 s) o, si `BLOODFRAME_RENDERER` está definido, el servicio HTTP de `blood-browser serve` con assets inlineados como data URIs. |
| `src/pool.blood` | Cliente HTTP/1.1 mínimo (`std.sys.Net`) para POST JSON contra `blood-browser serve`: `/v1/screenshot` (PNG binario) y `/v1/evaluate` (JSON); parsea `BLOODFRAME_RENDERER` (solo `http://127.0.0.1:<puerto>` o `localhost`). |
| `src/svg.blood` | Exportador SVG nativo: parsea la medición de `svg_script` y emite `<svg>` con `@font-face`, fondo, nodos en orden DOM, textos por línea (`<tspan>` con baseline), `letter-spacing`, imágenes `<image>`, iconos inline, clips por frames ancestros, sombras (`feDropShadow`), rects/ellipses con borde inset; `page_dims` expone las medidas para PDF y film. |
| `src/templates.blood` | Catálogo de plantillas con categoría (`kind`) y cantidad de páginas: `blank` (base), `landing` (web), `slide` y `deck` (presentación; deck tiene 3 páginas), `poster`, `social` y `a4` (cartel/redes/impresión A4 150 ppp). `list` devuelve metadatos y `build` arma el `Doc`. |
| `src/cli.blood` | Comandos, parseo de opciones, lectura/escritura atómica de `doc.json`, historial, salida JSON y códigos de error. |
| `src/batch.blood` | Lote transaccional: aplica ops sobre una copia y valida al final; si algo falla no guarda nada. |
| `src/history.blood` | Pilas de undo/redo en `.bloodframe/history/{undo,redo}/NNNNNN.json`; cada mutación apila el documento previo y `push_undo` limpia redo. |
| `src/lint.blood` | Lint estático (sin Blood Browser): `empty_text`, `image_missing`, `icon_missing` (icono sin `src` o sin `assets/<src>`), `font_missing` (fuente literal no declarada en `fonts`, solo si el doc declara fuentes) y contraste WCAG (`contrast`) con herencia de fondo, tokens y estilos resueltos. |
| `src/png.blood` | Decodificador/encoder PNG 8-bit (RGB/RGBA/gris, sin entrelazar, filtros 0–4; `paeth` con aritmética `i64`) y `diff_files` con imagen de diferencias opcional. |
| `src/diff.blood` | Diff semántico de documentos: versión, nodos/páginas/tokens, fuentes (`font_added/removed/changed`), estilos (`style_added/removed/changed`, `style_node_changed`), `d` y `letter_spacing` en campos cambiados, y animaciones (`animation_added/removed/changed`). |
| `src/mcp.blood` | Servidor MCP por stdio (JSON-RPC 2.0 por líneas); traduce `tools/call` a la CLI usando `self_path` y devuelve el texto JSON. |
| `src/serve.blood` | Visor/editor HTTP local (`std.sys.Net`): compila el HTML en cada request, inyecta el panel de edición, sirve assets/render, expone `/__state`, `/__doc` y acepta `POST /__edit` (batch transaccional con undo), `/__undo` y `/__redo`. |
| `src/model_tests.blood`, `batch_tests.blood`, `png_tests.blood`, `diff_tests.blood` | Tests unitarios (`blood test`: 27 tests). |
| `tests/integration.sh` | Integración real: build, fixture demo (F1–F3), fixture terrenos con golden (F4), export/plantillas/MCP (F5), F6 (poster v4, animación, video, MCP `export_video`, renderer compartido) y F7 (catálogo con categorías, presentación de 3 páginas, cartel social y afiche A4). |

## Comandos implementados

```
bloodframe init [dir] [--name NOMBRE] [--template NOMBRE]
bloodframe template list
bloodframe doc validate
bloodframe node add <parent_id> '<json>'
bloodframe node update <id> '<json>'
bloodframe node remove <id>
bloodframe token set <nombre> <valor>
bloodframe token remove <nombre>
bloodframe token list
bloodframe batch <archivo.json|->
bloodframe undo | bloodframe redo
bloodframe render [--page ID] [--viewport WxH] [--out DIR] [--node ID | --region X,Y,W,H] [--scale N]
bloodframe inspect [--page ID] [--viewport WxH] [--out DIR]
bloodframe observe [--page ID] [--viewport WxH] [--out DIR]
bloodframe diff <a> <b> [--diff salida.png]
bloodframe lint
bloodframe snapshot <nombre> [--page ID] [--viewport WxH]
bloodframe verify <nombre> [--tolerance N]
bloodframe export --html <dir> [--page ID]
bloodframe export --pdf <dir> [--page ID]
bloodframe export --svg <dir> [--page ID]
bloodframe export --film <dir> [--page ID] [--duration SEGUNDOS]
bloodframe export --video <archivo.mp4> [--page ID] [--duration SEGUNDOS] [--fps N] [--quality Q]
bloodframe mcp
bloodframe serve [--port N]
bloodframe version
bloodframe help
```

Reglas generales:

- `--json` es global y puede ir en cualquier posición; éxito `{"ok":true,...}`, error `{"ok":false,"error":{"kind":"...","message":"..."}}`. Códigos: 0 ok, 1 error de comando / verify distinto, 2 uso.
- **Renderer compartido:** con `BLOODFRAME_RENDERER=http://127.0.0.1:<puerto>` (un `blood-browser serve` ya corriendo), `render`/`inspect`/`observe`/`snapshot`/`verify` y las mediciones de `export` usan HTTP y assets inlineados. Sin la variable, subproceso por comando. Solo aplica a screenshot/evaluate; `export --pdf` sigue llamando a `blood-browser pdf`.
- **Mutaciones e historial:** `node add/update/remove`, `token set/remove` y cada `batch` exitoso apilan una entrada en undo (un batch = un paso). Un `update` sin cambios no altera el archivo.
- `node add`: asigna ID automático si el payload no trae `id`; el padre puede ser una página o un `frame`/`group`. Acepta todos los campos v2 (`style`, `pos`, `shadow`, `layout.grid`, etc.).
- `node update`: combina el JSON sobre el nodo existente; `layout` reemplaza el objeto completo. No se puede cambiar `id` a uno existente.
- `node remove`: quita el nodo y su subárbol; falla si el ID no existe.
- `init [dir] [--name NOMBRE] [--template NOMBRE]`: crea `doc.json` canónico v4, `assets/` y `out/`; falla si ya hay documento. Sin `--template` usa `blank`; `--template landing|slide|deck|poster|social|a4` arma la plantilla, la valida antes de escribir y agrega `"template"` al JSON. `template list` devuelve `{ok,command:"template",templates:[{name,kind,description,width,height,pages}]}` en orden estable (`blank`, `landing`, `slide`, `deck`, `poster`, `social`, `a4`); `kind` ∈ `base|web|presentacion|cartel`.
- **`fonts` y `styles`:** se editan en `doc.json` (no hay comandos dedicados en F4); después se validan con `doc validate`. Los nodos los referencian con `style: "$nombre"` y `font: "Familia"`.
- `render`: compila `<out>/render/index.html` y captura `index.png` + `<page_id>.png` (modo `full`, el de siempre). `--page` limita páginas, `--viewport WxH` pisa el viewport (por defecto ancho de la página más ancha × 900), `--out` cambia la carpeta de salida.
  - `--node ID`: captura solo ese nodo (selector `[data-id="ID"]`) en `<out>/render/<ID>.png` (modo `node`); el ID tiene que existir (y pertenecer a `--page` si se indicó). No captura `index.png` ni las páginas.
  - `--region X,Y,W,H`: captura la base (`index.png`, o `<page>.png` con `--page`), recorta el rectángulo y lo guarda en `<out>/render/region.png` (modo `region`); falla si la región se sale de la imagen. La base intermedia se borra.
  - `--scale N`: escala del dispositivo (0.1..8, admite decimales) que se pasa a Blood Browser; en `--node` y `--region` se usa al capturar y `--region` se mide sobre la imagen ya escalada.
  - `--node` y `--region` no se combinan; el JSON agrega `mode` (`full|node|region`), `node`, `region` y `scale`.
- `inspect`: compila el HTML, evalúa el script en Blood Browser y escribe `<out>/inspect.json`; reporta páginas, nodos y alertas.
- `observe`: hace render + inspect en una sola pasada (mismo HTML, mismas capturas que `render` e `inspect.json` como `inspect`); el JSON trae `html`, `screenshots`, `inspect`, `pages`, `nodes`, `alerts` y `viewport`.

### F2: tokens, batch, historial, lint, diff, snapshots y export

- `token set <nombre> <valor>`: crea o actualiza; output incluye tokens ordenados. `token remove <nombre>`: falla si el token está referenciado; `token list`: lista ordenada con `count`. Si el token no existe, el error es `invalid`.
- `batch <archivo.json|->`: el archivo (o stdin con `-`) es `{"ops":[...]}`. Ops soportadas:
  - `{"op":"add","parent":"id","node":{...}}`
  - `{"op":"update","id":"...","patch":{...}}`
  - `{"op":"remove","id":"..."}`
  - `{"op":"move","id":"...","parent":"id","index":N}`: saca el nodo con su subárbol y lo inserta bajo `parent` (página, frame o group) en `index` (opcional, 0 por defecto; se limita a `0..largo` después de sacarlo). Falla si el nodo se mueve dentro de su propio subárbol o si el padre no admite hijos.
  - `{"op":"duplicate","id":"..."}`: copia el nodo y su subárbol con IDs nuevos (`<id>_1`, `<id>_2`, ...) y lo inserta como hermano justo después del original. No requiere cambios de esquema.
  - `{"op":"token_set","name":"...","value":"..."}`
  - `{"op":"token_remove","name":"..."}`
  Si cualquier op falla no se guarda nada y el error es `{"kind":"batch","message":"...","index":N,"op":"..."}` con `index` en base 1. Éxito: `{"ok":true,"command":"batch","ops":N,"nodes":..,"tokens":..,"file":"doc.json"}`.
- `undo` / `redo`: restauran el documento previo/siguiente desde las pilas; output incluye `nodes`, `undo` y `redo` (profundidades). Si no hay nada que deshacer/rehacer: error `empty` (exit 1).
- `lint`: corre sobre `doc.json` sin navegador. Reporta `empty_text` (texto vacío o solo espacios), `image_missing` (sin `src` o `assets/<src>` inexistente), `font_missing` (fuente literal que no está en `fonts`, solo si el documento declara fuentes) y `contrast` (WCAG: mínimo 4.5:1; 3.0:1 para texto grande ≥24 px o ≥19 px con weight ≥700; resuelve `$tokens`, estilos y hereda `fill` del contenedor, fondo blanco por defecto). Output `{"ok":true,"command":"lint","clean":bool,"count":N,"issues":[{"kind","id","page","message"}]}`; el comando sale 0 aunque haya issues (el agente decide por `clean`/`count`). Los desbordes se siguen detectando con `inspect` (necesitan layout real).
- `diff <a> <b> [--diff salida.png]`: si alguno termina en `.png` compara píxeles de dos PNG iguales en tamaño y devuelve `kind:"png"`, `width`, `height`, `pixels`, `total`, `has_diff`, `bounds` (o `null`) y `diff` (ruta o `null`); `--diff` escribe una imagen marcando diferencias en rojo. Si no, compara dos `doc.json` semánticamente y devuelve `kind:"doc"`, `changed`, `count`, `changes` (`version_changed`, `node_added/node_removed/node_changed`, `page_*`, `token_*`, `font_added/font_removed/font_changed`, `style_added/style_removed/style_changed` con IDs/nombres y campos afectados; en estilos `style_node_changed` si cambia el contenido).
- `snapshot <nombre>`: nombre válido `[A-Za-z0-9._-]+`; borra el snapshot previo de ese nombre y escribe en `out/snapshots/<nombre>/`: `doc.json`, `index.html` (prefijo `../../../assets/`), `index.png`, `<page>.png`, `inspect.json` y `snapshot.json` (`name`, `page`, `viewport_w`, `viewport_h`). El `inspect.json` del snapshot/verify normaliza el prefijo de assets a `assets/` para que sea comparable entre carpetas.
- `verify <nombre> [--tolerance N]`: renderiza el estado actual en `out/verify/` con el page/viewport del snapshot y compara: (1) diff semántico del doc, (2) `inspect.json` exacto, (3) cada PNG por píxeles distintos con umbral `tolerance` (por defecto 0). Devuelve `match`, `doc_changes`, `inspect_match`, `images:[{file,pixels,ok}]`, `differing_pixels`, `tolerance`, `mismatches`; sale 0 si todo coincide y 1 si no.
- `export --html <dir> [--page ID]`: compila el HTML con prefijo `assets/`, lo escribe en `<dir>/index.html`, copia recursivamente `assets/` a `<dir>/assets/` y devuelve `dir`, `html`, `assets`, `page`. Es autocontenido para abrir con un servidor estático o `file://`.
- **F5 suma otros tres destinos de `export`** (mutuamente excluyentes entre sí y con `--html`; ver «F5»): `--pdf <dir>`, `--svg <dir>` y `--film <dir>`. **F6 suma `--video <file.mp4>`** (ver «F6»).

### F3: MCP, visor y export

- **MCP por stdio (`bloodframe mcp`):** JSON-RPC 2.0, un mensaje por línea (sin Content-Length). Métodos: `initialize` (devuelve protocolVersion, `capabilities.tools`, `serverInfo:{name:"bloodframe",version:"0.2.0"}`), `ping`, `tools/list`, `tools/call`; ignora `notifications/*`. Errores JSON-RPC: -32700 JSON inválido, -32600 falta `method`, -32601 método desconocido, -32602 params inválidos; los `tools/call` devuelven `{"content":[{"type":"text","text":"<json o error>"}],"isError":bool}` en vez de error de protocolo. `isError:true` trae el JSON de error de la CLI. Son **24 herramientas**: `get_document` (lee `doc.json` directo), `validate`, `add_node`, `update_node`, `remove_node`, `token_set`, `token_remove`, `list_tokens`, `batch` (acepta `ops` o `file`; con `ops` escribe un temporal `.bloodframe/tmp/batch.json` y lo borra), `undo`, `redo`, `render` (acepta `node`, `region` y `scale`), `inspect`, `observe`, `diff`, `lint`, `snapshot`, `verify`, `export_html`, `export_pdf`, `export_svg`, `export_film` (acepta `duration`), `export_video` (F6: `file`, `page`, `duration`, `fps`, `quality`) y `list_templates` (F5). Cada herramienta reutiliza la CLI ejecutando el propio binario (`self_path`) con `--json` y timeout de 180 s; el proceso MCP no duplica lógica.
- **Visor (`bloodframe serve [--port N]`):** por defecto puerto 4173 (1..65535 validado); valida `doc.json` antes de arrancar y escucha en `127.0.0.1`. HTTP/1.1 mínimo, una conexión a la vez (aceptación bloqueante), `Connection: close` y `Cache-Control: no-store`.
  - `GET /` (o `/index.html`): compila `doc.json` en cada request con prefijo `/assets/` e inyecta al final el panel/editor (CSS + HTML + JS) y el polling cada 600 ms a `/__state` que hace `location.reload()` cuando cambia la revisión. El click sobre un nodo `[data-id]` lo resalta y abre el panel lateral; los cambios se envían como un batch de una operación `update` (o `token_set`) a `/__edit`, con números/checkbox/select/textarea según el tipo de nodo (text, image/icon, path, frame/group/rect/ellipse) y campos de auto-layout. **Arrastre directo:** pointer events sobre nodos `[data-id]` (no páginas ni panel), umbral de 4 px, `transform: translate` durante el arrastre y al soltar un `update` con `{"pos":{"x":x,"y":y}}` calculado desde `offsetLeft/offsetTop` (el nodo queda con posición absoluta en su contenedor); se suprime el click posterior al arrastre. **Capas:** árbol `#bf-layers` con páginas y nodos indentados, click para seleccionar, y botones Subir/Bajar/Duplicar/Borrar que envían `move`, `duplicate` o `remove` a `/__edit` (habilitados según posición y selección) y recargan el documento. La selección se guarda en `sessionStorage` para sobrevivir al reload; hay botones y atajos `Ctrl+Z`/`Ctrl+Shift+Z`.
  - `GET /__state`: `{"rev":"<fnv1a-64 en hex de 16 dígitos>","undo":N,"redo":M}` calculado sobre el texto de `doc.json` y las pilas de historial.
  - `GET /__doc`: texto crudo de `doc.json` (el editor lo usa para populatear el panel).
  - `POST /__edit`: cuerpo `{"ops":[...]}` (formato de `batch`); aplica con `batch.apply_text`, valida, pushea undo y guarda atómicamente `doc.json`; responde `{"ok":true,"ops":N}` o error JSON 400/500.
  - `POST /__undo` y `POST /__redo`: usan `history.undo/redo` y guardan el documento restaurado; 200 con profundidades o 409 si no hay pasos.
  - Cuerpo POST acotado a 1 MiB vía `Content-Length`; una conexión a la vez; el cliente puede mandar headers y body en paquetes separados.
  - `GET /assets/<rel>`: sirve `assets/<rel>`; `GET /render/<rel>`: sirve `out/render/<rel>`.
  - `Content-Type` por extensión (html, css, js, json, png, jpeg, gif, webp, svg, ico, woff/woff2/ttf, txt; si no, `application/octet-stream`).
  - Rechaza `..`, `\` y rutas absolutas relativas (`403 Forbidden`) antes de tocar el disco; 404 para el resto; 405 para métodos distintos de GET/POST; POST solo en `/__edit`, `/__undo`, `/__redo`.
  - Con `--json` imprime `{"ok":true,"command":"serve","port":N,"url":"http://127.0.0.1:N/"}` antes de quedar escuchando.

### F4: esquema v2, fuentes, estilos, grid y fixture terrenos

- **Documento v2 (histórico; F5 lo migró a v3):** al cerrar F4, `parse` aceptaba v1 y guardaba como v2 y `validate` exigía v2. Los tests cubren ida y vuelta canónica, resolución de estilos y validaciones de fuentes/estilos/grid (hoy sobre v3).
- **Compilador:** `@font-face` por cada fuente declarada (con `font-display: block` para que la captura espere la carga); estilos resueltos recursivamente antes de emitir; grid (`display: grid` + `grid-template-columns: repeat(cols, 1fr)`), `border`, `box-shadow`, `min/max-width/height`, `position: absolute; left; top` para `pos`, `font-style: italic`, `padding: py px` cuando hay `pad_x`/`pad_y`, y `font-optical-sizing: none` en texto.
- **Lint y diff:** `font_missing` (lint), resolución de estilos antes de analizar; diff con versión, fuentes y estilos.
- **Fixture `fixtures/terrenos/`:** recorte real del diseño de terrenos (header + hero + cinta, página 1440×950, **57 nodos** —56 al cerrar F4, 57 desde F5—, 11 tokens, 3 fuentes variables reales, 6 estilos, 2 iconos SVG con licencia Apache 2.0; hoy en v4) con `assets/{fotos,fonts,icons}` y `golden/{index.html, inspect.json, p_desktop.png}`. La integración verifica: validate (57 nodos), lint = 24 `contrast` esperados, inspect con la única alerta esperada `overflow_x` en `cinta` (ticker recortado), comparación exacta de HTML/inspect/PNG con el golden, `snapshot`/`verify` y determinismo de `doc.json`.
- **Comparación con Lunacy y desvíos:** documento completo en `docs/notas/F4-terrenos.md` (con banner de los cambios de F5). Medido: H1 643 px vs 642 del preview, marca 134 vs 134, tarjeta 271 vs 270 (con `opsz` automático el H1 daba 536). Desvíos anotados en F4: sin ícono de WhatsApp, sin `letter-spacing`, medidas decimales redondeadas, flechas como texto `↗`; F5 resolvió el ícono de WhatsApp, las flechas (ahora iconos SVG) y el `letter-spacing`.

### F5: esquema v3, export SVG/PDF/film, plantillas e iconos

- **Documento v3:** `letter_spacing` (texto y estilos, milésimas de em, -200..1000), tipos de nodo `ellipse` (border-radius 50 %) e `icon` (SVG en `assets/`, tintado con `fill`). `parse` lee v1, v2 y v3 y normaliza a 3; `validate` exige 3. Lint suma `icon_missing`; diff suma `letter_spacing`.
- **HTML:** `ellipse` emite `border-radius: 50%`; `icon` emite `mask`/`-webkit-mask` con `url("<assets><src>") center / contain no-repeat`, `background-color` del `fill` y `data-src`; los textos emiten `letter-spacing: <em>em` con `fmt_em`.
- **`export --svg <dir> [--page ID]`:** exporta cada página a `<dir>/<page_id>.svg` y copia `assets/` a `<dir>/assets/`. Mide la página con `svg_script` sobre un HTML temporal `.bloodframe/tmp/export.html` (prefijo `../../assets/`, se borra al terminar) y `src/svg.blood` emite SVG nativo: `@font-face`, fondo `#dfe1e6`, nodos en orden DOM, `<text><tspan>` por línea con baseline, `letter-spacing` en px, `<image>`, iconos inline (contenido SVG del asset + `fill` del nodo), `clipPath` por frames ancestros, sombras con `feDropShadow` y rects/elipses con borde inset. JSON: `{ok,command,target:"svg",dir,page,files:[...]}`.
- **`export --pdf <dir> [--page ID]`:** compila cada página a un HTML temporal, lo mide con `svg_script` y llama a `blood-browser pdf --viewport WxH --paper "Wpx Hpx" --margin 0 --print-background`; escribe `<dir>/<page_id>.pdf` (sin copiar assets). JSON: `{ok,command,target:"pdf",dir,page,files:[...]}`.
- **`export --film <dir> [--page ID] [--duration SEGUNDOS]`:** `--duration` es entero > 0 por página (por defecto 2). Escribe `<dir>/index.html` con una composición `#root data-composition-id="main" data-start="0" data-width data-height data-duration` y un `.clip` por página (`data-start = índice × duración`, `data-track-index="0"`), y copia `assets/`. JSON: `{ok,command,target:"film",dir,html,assets,page,duration,files:[html]}`. El HTML resultante se puede pasar a `bloodmotion` (`bloodmotion check` acepta los films de `slide`/`landing` con el aviso `sweep_static`; el del fixture terrenos hereda sus issues de contraste/overflow).
- **Plantillas (`template list` + `init --template NOMBRE`):** `blank` (documento mínimo), `landing` (1440×900, tokens/estilos, hero, grid de 3 tarjetas, `ellipse`, `letter_spacing`) y `slide` (1920×1080, `ellipse`, kicker 220 y título -30 en `letter_spacing`, barra). `init --template` valida el documento antes de escribir y agrega `"template"` al JSON.
- **MCP:** suma `export_pdf`, `export_svg`, `export_film` (acepta `duration`) y `list_templates` → **23 herramientas**.
- **Fixture terrenos v3:** migrado a versión 3 con iconos reales Material Icons (`assets/icons/wa.svg` en `cta_icon` y `ne.svg` en `link_arrow`/`card_arrow`); 57 nodos, 24 `contrast` (bajaron 2 al reemplazar las flechas de texto), 3 iconos inline en el SVG exportado y 1 imagen. Golden regenerado (HTML/inspect/PNG) y determinista.

### F6: esquema v4, fidelidad, animación, video y renderer compartido

- **Documento v4:** medidas f64 (JSON canónico compacto), `fill` con gradientes CSS, nodo `path` (`d` SVG + fill/stroke), `animations` (tracks por nodo/propiedad con keys, start, duration, ease). `parse` lee v1–v4 y normaliza a 4; `validate` exige 4.
- **HTML:** decimales (`fmt_num`), gradientes como `background: ...` (también vía token), `path` inline `<svg><path>`, y `compile_film` con timeline JS determinista (`window.__timelines.main.totalTime(t)`) que combina translates/scale/rotate/opacity por nodo y resta el `data-start` del clip; sin GSAP.
- **SVG/PDF/film:** SVG convierte gradientes medidos (`backgroundImage`) a `<linearGradient>`/`<radialGradient>` con stops y paths con `translate`; PDF sin cambios; film incluye timeline y alarga la duración al finish de animaciones. `--svg/--film` copian assets, `--pdf` no.
- **`export --video <file.mp4> [--page] [--duration N] [--fps N] [--quality Q]`:** compila el film en `.bloodframe/tmp/video`, copia assets, ejecuta `bloodmotion render <dir> -o <abs> --fps N --quality Q` (timeout 600 s), borra el temporal y devuelve `{target:"video",file,page,duration,fps,quality,width,height}`. `--fps` 1..120 (30), `--quality` `draft|looks|standard|high|delivery` (`standard`). Si `bloodmotion` no está, error `export`.
- **Plantilla `poster`:** 1080×1350, 8 nodos (ellipse con gradiente, `path`, textos decimales, pill frame), 5 tracks de animación; lint limpio y `bloodmotion check` sin avisos.
- **Renderer compartido (`src/pool.blood`):** `BLOODFRAME_RENDERER` + inline de `url("...")`/`src="..."` como data URIs y POST a `/v1/screenshot` o `/v1/evaluate`. Verificado idéntico al subproceso; recomendado para documentos livianos / comandos encadenados, no para assets pesados.

### F7: alcance general y catálogo de plantillas

- **Alcance oficial:** Blood Frame es un editor de diseño general (como Figma en ese sentido), no solo de páginas web: el mismo documento sirve para **web/apps**, **presentaciones**, **carteles**, **piezas para redes** e **impresión**. No cambia el esquema (sigue v4): el tamaño de página, la cantidad de páginas y los nodos ya alcanzan; las plantillas y la documentación hacen explícito el soporte.
- **Catálogo (`template list`):** cada plantilla informa `name`, `kind`, `description`, `width`, `height` y `pages`.

  | `name` | `kind` | Tamaño | Páginas | Uso y salidas recomendadas |
  |---|---|---|---|---|
  | `blank` | `base` | 1440×900 | 1 | Punto de partida libre. |
  | `landing` | `web` | 1440×900 | 1 | Página web/app: HTML, PNG, SVG, PDF. |
  | `slide` | `presentacion` | 1920×1080 | 1 | Diapositiva individual: SVG/PDF/film. |
  | `deck` | `presentacion` | 1920×1080 | 3 | Presentación multipágina (portada, desarrollo, cierre): SVG/PDF por página, film o video. |
  | `poster` | `cartel` | 1080×1350 | 1 | Cartel vertical animado: PNG, SVG, PDF, film o video. |
  | `social` | `cartel` | 1080×1080 | 1 | Pieza cuadrada para redes: PNG, SVG, PDF. |
  | `a4` | `cartel` | 1240×1754 | 1 | Afiche impreso A4 vertical (≈150 ppp): PDF y SVG. |

- **Formatos y salidas:** la página define el tamaño en px (un A4 a 150 ppp mide 1240×1754); `export --pdf` imprime cada página a ese tamaño (`--paper Wpx Hpx`), `export --svg` produce un SVG por página, `export --film` arma un clip por página y `export --video` renderiza el film con `bloodmotion`. Las animaciones de `animations` se aplican por página/clip.
- **Plantillas nuevas:** `deck` (3 páginas con tokens y estilos compartidos, grilla de 3 tarjetas en la página 2), `social` (gradiente decorativo, título, cuerpo y llamada a la acción) y `a4` (título grande, curva `path`, bloque de cierre). Las tres validan y tienen `lint` limpio e `inspect` sin alertas.
- **Sin cambios de esquema:** `VERSION` sigue en 4 y los fixtures no cambian. `template list` suma campos (`kind`, `pages`) de forma aditiva; `init --template` acepta los nombres nuevos.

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
- Historial en archivos numerados dentro de `.bloodframe/history/{undo,redo}` (sin base de datos); un `batch` es un solo paso de undo.
- `snapshot` guarda todo lo necesario para comparar sin el backend (doc, HTML, PNG, inspect, metadata); `verify` re-renderiza en `out/verify/` y exige doc + inspect + PNG iguales (con tolerancia opcional de píxeles). Los prefijos de assets en mensajes de `inspect` se normalizan para que snapshot y verify sean comparables.
- MCP reutiliza la CLI (no hay lógica duplicada) y habla JSON-RPC por líneas; `batch` con `ops` pasa por `.bloodframe/tmp/batch.json`.
- Visor con polling a `/__state` (cada 600 ms) en vez de SSE: menos código y más robusto para un servidor de un solo hilo; el HTML se recompila en cada request, así que no hay caché que invalidar.
- `export --html` produce una carpeta autocontenida con prefijo `assets/`, apta para hosting estático o `file://`.
- `observe` es un comando propio (no encadena procesos): compila una vez y reutiliza el mismo HTML para capturas e inspección. `--region` recorta el PNG localmente con `bloodframe.png` en vez de depender de opciones extra del navegador.

## Decisiones cerradas en F4

- **Versión del formato 1 → 2.** La subida agrega `fonts`, `styles` y los campos de nodo nuevos; es un cambio incompatible hacia adelante. Para no romper documentos existentes, `parse` lee v1 y lo normaliza a v2 (al guardar se escribe v2). `validate` exige `version == 2`; cualquier otra versión falla con `unsupported version N (expected 2)`.
- **Semántica de estilos:** un estilo es un subconjunto de campos de nodo; el nodo hereda los campos que dejó en su valor por defecto y pisa con cualquier otro. Sin cascada ni herencia padre→hijo (solo estilo→nodo); la herencia de fondo para contraste en lint sigue el árbol como en F2.
- **`font-optical-sizing: none` en textos:** los diseños se comparan contra los previews de Lunacy, que usan los ejes por defecto de la variable (Fraunces opsz 9) y no el `auto` del CSS web. Además evita que el render cambie según el tamaño de fuente. Medido: reproduce el H1 del preview con ±1 px.
- **Validación de fuentes:** se exigen `family`, `src` relativo a `assets/` sin escape y `weight`/`style` válidos antes de emitir `@font-face`, para no inyectar CSS. El compilador agrega los valores por defecto al emitir y ordena `fonts` por `family|style|weight|src`.
- **Golden por fixture:** el golden se guarda como archivos (`index.html`, `inspect.json`, `p_desktop.png`) en `fixtures/terrenos/golden/`, no como hash opaco; así el diff en git es legible (HTML/JSON) y el PNG se compara byte a byte (o con `diff --json` = 0 píxeles). El render y el inspect son deterministas byte a byte en este equipo.
- **Lint del fixture:** los `contrast` (3.92:1, color de marca `terra` sobre `bone`) son un hallazgo real de la paleta del diseño; la integración los tolera explícitamente (cuenta exacta y tipo; 26 al cerrar F4, 24 desde los iconos de F5) para que cualquier issue nuevo falle.
- **Bug de PNG corregido:** `paeth` usaba `u64` y desbordaba con predictor negativo al comparar PNGs ajenos (p. ej. el preview de Lunacy); ahora usa `i64` con test de regresión.

## Decisiones cerradas en F5

- **Versión del formato 2 → 3.** Agrega nodos `icon`/`ellipse`, `letter_spacing` y validaciones nuevas; incompatible hacia adelante. `parse` acepta v1, v2 y v3 y normaliza a v3; `validate` exige `version == 3` (error `unsupported version N (expected 3)`). `fixtures/demo/doc.json` y `fixtures/terrenos/doc.json` quedaron en v3.
- **Iconos como máscara CSS:** en HTML el SVG se usa como `mask` con `background-color` igual al `fill`, así cualquier SVG monocromo se tiñe con tokens sin duplicar archivos ni rasterizar; en SVG exportado se inyecta el contenido del archivo y el `fill` del nodo. Los iconos del fixture son trazos de Google Material Icons (Apache 2.0) con `NOTICE.md` y `LICENSE-Apache-2.0.txt` en `fixtures/terrenos/assets/icons/`.
- **`letter_spacing` en milésimas de em:** entero con signo para evitar decimales en JSON (-200..1000); HTML emite `em` y SVG emite px calculados por el navegador. Se hereda de estilos como los demás campos de texto.
- **SVG nativo sin motor extra:** el SVG no se rasteriza ni se pide a una librería: se mide con Blood Browser (cajas, líneas, caracteres, clips, estilos) y `src/svg.blood` reconstruye el árbol vectorial con textos por línea, imágenes e iconos inline. PDF sí usa `blood-browser pdf`. Film es HTML estático compatible con `bloodmotion`.
- **Export con temporales bajo `.bloodframe/tmp/`:** el HTML de medición se escribe ahí con prefijo `../../assets/` y se borra al terminar; las salidas `--svg`/`--film` copian `assets/`, `--pdf` no (el PDF ya queda autocontenido).
- **Plantillas validadas antes de escribir:** `init --template` arma el `Doc`, lo valida y recién ahí escribe, para que una plantilla rota nunca deje un `doc.json` inválido.

## Decisiones cerradas en F7

- **Alcance general:** se decide oficialmente que Blood Frame cubre web, presentaciones, carteles/redes e impresión; no se agrega un campo de formato al documento porque el tamaño y las páginas ya lo expresan.
- **Metadatos de plantilla:** `template list` suma `kind` (`base`, `web`, `presentacion`, `cartel`) y `pages` para que un agente elija la plantilla sin abrir el documento; los campos viejos se conservan.
- **Plantillas nuevas por formato real:** `deck` (1920×1080 × 3), `social` (1080×1080) y `a4` (1240×1754, A4 a 150 ppp), además de las existentes.

## Pendiente / ideas (post F7)

- Definir nombre definitivo y si el repo tendrá remoto en GitHub.
- Compatibilidad estricta hacia atrás recién cuando el usuario cierre todo lo planeado (hoy se lee v1–v4 y se guarda v4).
- Edición de nodos Bézier/booleanas, gradientes cónicos en SVG y renderer compartido sin base64 para assets pesados si el uso real lo pide.
