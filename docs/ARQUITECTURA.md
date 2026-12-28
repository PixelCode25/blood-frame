# Arquitectura — Lienzo (F1 implementado)

> Actualizado el 2026-12-28 al cerrar F1. Lo que sigue describe el esquema v1 y los comandos tal como están implementados en `src/`.

## Principios

1. **Headless primero:** todo se maneja por CLI (`--json`); el visor y MCP llegan en F3.
2. **Liviano:** sin Chromium/Electron; render con Blood Browser como subproceso; sin procesos residentes.
3. **El documento es el contrato:** `doc.json` versionado, con IDs estables, diffable y editable por agentes.
4. **Renderizador intercambiable:** la CLI solo llama a `lienzo.backend` (`screenshot`, `eval_json`, `inspect_script`). Cambiar de motor es reemplazar ese módulo.
5. **Determinista:** mismo documento → mismo JSON canónico (orden fijo, 2 espacios, UTF-8, `\n` final), mismos IDs y mismo orden.
6. **Todo output para agentes tiene modo `--json`** y códigos de salida 0 (ok), 1 (error de comando), 2 (uso).

## Estructura del proyecto en disco

```
proyecto/
  doc.json        documento (esquema v1); es la fuente de verdad
  assets/         imágenes referenciadas por src (relativo a esta carpeta)
  out/
    render/index.html   HTML/CSS autónomo generado
    render/index.png    captura de todas las páginas (viewport)
    render/<page_id>.png captura por página (selector de la página)
    inspect.json        análisis de cajas/estilos/alertas
```

## Esquema del documento (versión 1)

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

- **Raíz:** `version` (solo se acepta `1`), `name` (texto), `tokens` (mapa `nombre → valor CSS`), `pages` (al menos una).
- **Página:** `id`, `name` (opcional), `children` (nodos de nivel superior).
- **Nodos:** `id`, `type`, `name`, `w`, `h`, `fill`, `radius`, `grow`, `layout`, `children`, y según el tipo:
  - `text`: `text`, `font`, `size`, `weight`, `color`, `line_height`, `align`.
  - `image`: `src`, `fit`.
- **Tipos:** `frame`, `group`, `rect`, `text`, `image`. Solo `frame` y `group` admiten `children`.
- **IDs:** empiezan con letra minúscula y siguen con `a-z`, `0-9` o `_`; únicos en todo el documento (incluidas páginas).
- **Medidas:** enteros sin signo en píxeles (`u64`); `w: 0` o `h: 0` significa automático.
- **Tokens:** nombre con `a-zA-Z0-9_-.`; valor no vacío y sin `;`, `{`, `}` ni saltos de línea. Se referencian con `$nombre` en `fill`, `font` y `color`; el compilador los emite como variables CSS `:root` (`--color-bg`, `--font-body`).
- **Layout:** `mode` ∈ `"none" | "stack"`; `dir` ∈ `"col" | "row"`; `align` ∈ `start | center | end | stretch`; `justify` ∈ `start | center | end | between`; `gap` y `pad` en px; `wrap` booleano. `stack` compila a flexbox; `grow` agrega `flex: 1 1 0%`.
- **Imágenes:** `src` relativo a `assets/`, sin rutas absolutas ni `..`; `fit` ∈ `cover | contain | fill`.
- **Texto:** `size` > 0 y `color` obligatorios; `align` ∈ `left | center | right`.
- **JSON canónico:** claves en orden fijo (`version, name, tokens, pages`; en nodos `id, type, name, w, h, text, font, fill, radius, grow, size, weight, color, line_height, align, src, fit, layout, children`), 2 espacios de sangría, tokens ordenados por nombre, valores por defecto omitidos y `\n` final. El orden de entrada de claves no importa al parsear.

## Módulos (Blood 0.0.25)

| Archivo | Responsabilidad |
|---|---|
| `src/model.blood` | Tipos, parseo, validación, emisión canónica, consultas y edición de árbol (copy-on-write), documento `blank`. |
| `src/html.blood` | Compilador documento → HTML/CSS autónomo: `data-id`/`data-type` en cada nodo, tokens `:root`, estilos inline, imágenes referenciadas como `../../assets/<src>`. |
| `src/backend.blood` | Interfaz con el renderizador: `screenshot`, `eval_json` e `inspect_script` sobre `blood-browser` como subproceso (timeout 120 s). |
| `src/cli.blood` | Comandos, parseo de opciones, lectura/escritura atómica de `doc.json` (`doc.json.tmp` + rename), salida JSON y códigos de error. |
| `src/model_tests.blood` | Tests unitarios de modelo y escape HTML. |
| `tests/integration.sh` | Prueba de integración real: compila, corre `fixtures/demo`, verifica cajas, PNG, alertas y determinismo. |

## Comandos implementados

```
lienzo init [dir] [--name NOMBRE]
lienzo doc validate
lienzo node add <parent_id> '<json>'
lienzo node update <id> '<json>'
lienzo node remove <id>
lienzo render [--page ID] [--viewport WxH] [--out DIR]
lienzo inspect [--page ID] [--viewport WxH] [--out DIR]
lienzo version
lienzo help
```

- `--json` es global y puede ir en cualquier posición; el resultado de éxito es `{"ok":true,...}` y los errores `{"ok":false,"error":{"kind":"...","message":"..."}}`.
- `node add`: asigna un ID automático si el payload no trae `id`; el padre puede ser una página o un `frame`/`group`.
- `node update`: combina el JSON sobre el nodo existente; `layout` reemplaza el objeto completo. No se puede cambiar `id` a uno ya existente.
- `node remove`: quita el nodo y su subárbol; falla si el ID no existe.
- `init`: crea `doc.json` canónico, `assets/` y `out/`; falla si ya hay un documento.
- `render`: compila `<out>/render/index.html` (todas las páginas o solo `--page`), captura `index.png` en el viewport y `<page_id>.png` por página con ancho igual al máximo `w` de los hijos de nivel superior (o el viewport por defecto). Viewport por defecto: ancho de la página más ancha, alto 900; `--viewport WxH` lo pisa; `--out` cambia la carpeta de salida (por defecto `out`).
- `inspect`: compila el HTML, evalúa el script de inspección en Blood Browser y escribe `<out>/inspect.json`. No ata el núcleo al motor: la CLI solo usa `lienzo.backend`.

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

## Decisiones cerradas en F1

- Documento: carpeta con `doc.json` + `assets/` + `out/` (no archivo único con extensión propia).
- Render: documento → HTML/CSS → Blood Browser como subproceso (validado en F0).
- El backend se registra por módulo `lienzo.backend`; no hay dependencias del núcleo hacia `blood-browser` fuera de ese archivo.
- Los tokens no se editan todavía por CLI (próximamente en F2/F3); se editan en `doc.json`.

## Pendiente (fuera de F1)

- `batch` transaccional, undo/historial, `diff`, `snapshot`/`verify`, `lint`, MCP por stdio, visor `serve`, export SVG/PDF, edición de tokens, comandos de páginas y estilos reutilizables. Ver `docs/PLAN.md`.
