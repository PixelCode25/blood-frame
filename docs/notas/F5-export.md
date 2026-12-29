# F5 — Esquema v3, export SVG/PDF/film, plantillas e iconos

Nota de cierre de F5 (2026-12-28). Documenta lo agregado sobre F4, las decisiones
tomadas, los formatos de salida, los cambios del fixture «terrenos» y las mediciones.

## Qué se hizo

- **Esquema v3 del documento** (ver `docs/ARQUITECTURA.md`): nodos `icon` y
  `ellipse`, `letter_spacing` en texto y estilos. `parse` acepta v1, v2 y v3 y
  normaliza a 3; `validate` exige `version == 3`.
- **Compilador HTML** (`src/html.blood`): `ellipse` con `border-radius: 50%`;
  `icon` con `mask`/`-webkit-mask` (`url("<assets><src>") center / contain no-repeat`)
  y `background-color` del `fill`, más `data-src`; `letter-spacing` en `em` con
  `fmt_em`; `compile_film` para el film.
- **Backend** (`src/backend.blood`): `svg_script()` mide cajas, líneas, caracteres
  (por code point), baseline, clips y estilos; `pdf()` llama a `blood-browser pdf`.
- **SVG nativo** (`src/svg.blood`, nuevo): emite SVG por página sin motor extra
  (textos por línea con `<tspan>`, `letter-spacing` en px, `<image>`, iconos inline,
  `clipPath` por frames ancestros, `feDropShadow`, bordes inset, fondo `#dfe1e6`).
- **Plantillas** (`src/templates.blood`, nuevo): `blank`, `landing` y `slide`.
- **CLI**: `export` con `--html|--pdf|--svg|--film` (mutuamente excluyentes),
  `--page` y `--duration`; `template list`; `init --template NOMBRE`.
- **MCP**: 19 → **23 herramientas** (suma `export_pdf`, `export_svg`,
  `export_film` con `duration`, y `list_templates`).
- **Lint y diff**: lint suma `icon_missing` (icono sin `src` o con `assets/<src>`
  inexistente); diff incluye `letter_spacing` en `changed_fields` y
  `style_node_changed`.
- **Fixture terrenos v3** con iconos Material Icons (Apache 2.0), 57 nodos, 24
  `contrast` y golden regenerado. `fixtures/demo/doc.json` también pasó a v3.

## Esquema v3 en una línea cada cosa

- `letter_spacing`: entero `i64` en milésimas de em (-200..1000; `-30` = `-0.03em`,
  `140` = `0.14em`). Vale en nodos de texto y en estilos; `merge_style` lo hereda.
  HTML emite `letter-spacing: <em>em`; el SVG exportado emite los px que calculó el
  navegador al medir (p. ej. slide: 220/22 px → `letter-spacing="4.84"` y
  -30/84 px → `letter-spacing="-2.52"`).
- `ellipse`: mismo modelo que `rect` (`fill`, borde, sombra, `pos`, `style`), sin
  `children`; HTML usa `border-radius: 50%`; SVG exporta `<ellipse>`.
- `icon`: `src` obligatorio, relativo a `assets/`, sin `/` inicial ni `..`, y con
  extensión `.svg`; `fill` (color o `$token`) tiñe el icono. En HTML es una máscara
  CSS (liviano, sin rasterizar); en SVG exportado se inyecta el contenido del archivo
  con el `fill` del nodo.

## Export

Los cuatro destinos son excluyentes entre sí; `--page ID` limita a una página.

| Destino | Archivos que escribe | JSON |
|---|---|---|
| `--html <dir>` (F2) | `index.html` + `assets/` | conserva las claves previas |
| `--svg <dir>` | `<page_id>.svg` por página + `assets/` | `{ok,command:"export",target:"svg",dir,page,files:[...]}` |
| `--pdf <dir>` | `<page_id>.pdf` por página (sin assets) | `{...,target:"pdf",dir,page,files:[...]}` |
| `--film <dir>` | `index.html` + `assets/` | `{...,target:"film",dir,html,assets,page,duration,files:[html]}` |

Detalles de implementación:

- **Medición:** SVG y PDF escriben un HTML temporal en `.bloodframe/tmp/export.html`
  (prefijo `../../assets/`), lo miden con Blood Browser (`svg_script`) y lo borran al
  terminar. `--pdf` compila una página por PDF y llama a
  `blood-browser pdf --viewport WxH --paper "Wpx Hpx" --margin 0 --print-background -o`.
- **SVG:** nombres `<page_id>.svg`; incluye defs con `@font-face`, textos por línea
  con baseline, imagen con `preserveAspectRatio`, iconos inline con su `viewBox`,
  clips por frames ancestros, `feDropShadow` para sombras y borde inset.
- **Film:** `--duration` es entero > 0 por página (por defecto 2 segundos). Genera
  `#root data-composition-id="main" data-start="0" data-width data-height data-duration`
  con un `.clip` por página (`data-start = índice × duración`,
  `data-track-index="0"`) y copia `assets/`.
  `bloodmotion check` acepta los films de `landing` y `slide` (con aviso
  `sweep_static: Nothing on screen moved under seek`, esperado porque son estáticos);
  el film del fixture terrenos hereda los issues propios del documento (contraste y
  overflow de la cinta).

## Plantillas

`template list` devuelve `{ok,command:"template",templates:[{name,description,width,height}]}`
en orden estable:

1. `blank` — documento mínimo (1440×900), igual a `init` sin plantilla.
2. `landing` — 1440×900, 21 nodos: tokens, estilos, hero y grid de 3 tarjetas,
   `ellipse` y `letter_spacing`.
3. `slide` — 1920×1080, 6 nodos: `ellipse`, kicker con `letter_spacing: 220`, título
   con `letter_spacing: -30` y barra.

`init <dir> --template NOMBRE` valida el documento antes de escribir; si la plantilla
no existe falla con error de uso. El JSON de `init` agrega `"template":"<nombre>"`.
Ambas plantillas dan `lint` limpio y exportan SVG/PDF sin errores.

## Iconos y licencia

`fixtures/terrenos/assets/icons/` contiene:

- `ne.svg` (noreste) y `wa.svg` (WhatsApp): trazos de Google Material Icons
  (https://github.com/google/material-design-icons), Apache License 2.0, sin `fill`
  propio para poder teñirlos con tokens.
- `NOTICE.md` con la atribución y `LICENSE-Apache-2.0.txt` (texto oficial descargado
  de apache.org).

Se usan en `cta_icon` (WhatsApp, `$color.bone`, 24×24) y en `link_arrow` y
`card_arrow` (noreste, `$color.terra`), reemplazando las flechas de texto `↗` de F4.

## Fixture terrenos v3

- `doc.json` migrado a `version: 3` y canonicalizado con `node update brand_dot '{}'`
  (hash estable `231c4eeb…`; `fonts` ordenadas por `family|style|weight|src`, es decir
  Fraunces italic antes que Fraunces normal).
- **57 nodos** (eran 56; +3 iconos, -2 textos de flechas).
- Lint: **24 `contrast`** (bajaron 2 al quitar los dos textos de flecha); inspect:
  1 alerta esperada `overflow_x` en `cinta`.
- Golden regenerado: `golden/index.html`, `golden/inspect.json`,
  `golden/p_desktop.png`; comparación exacta en la integración.
- Export del fixture: SVG 22.412 B con 43 `<text>`, 46 `<tspan>`, 1 `<image>`,
  3 iconos inline, clip de cinta y filtro de sombra; PDF de 1 página 1440×950
  (218.202 B); film HTML de 23.752 B.

## Tests y verificación

```bash
export TMPDIR="$HOME/.cache/bloodframe-tmp"
blood check
blood test                                   # 23/23
blood build -o "$TMPDIR/bloodframe-f5"
bash tests/integration.sh                    # F1–F5 en verde
```

La integración F5 cubre: `template list`; export SVG del fixture (medidas, textos
por línea, imagen, iconos inline, clip, sombra y contenido); export PDF (cabecera
`%PDF-`, > 10 KB, archivo esperado); export film (composición, un clip, duración 3);
`init --template slide`/`landing` (validate, lint limpio, SVG con `<ellipse>` y
letter-spacing, PDF, film aceptado por `bloodmotion check`); MCP con las 4 tools
nuevas y las 23 totales. Tests unitarios nuevos en `src/model_tests.blood` para el
parseo v3, ida y vuelta canónica, máscara/letter-spacing en HTML y validaciones de
iconos y rangos.

## Mediciones (Blood 0.0.25, este equipo)

- Binario de la CLI: **1.678.568 B ≈ 1,68 MB** (F4: 1.521.896 B ≈ 1,45 MiB).
- `validate`: ≈ 1 ms; `lint`: ≈ 1 ms; `template list`: ≈ 1 ms; `init --template`: ≈ 4 ms.
- `export --svg` del fixture: ≈ 34 ms, pico ≈ 31 MB.
- `export --pdf` del fixture: ≈ 68 ms, pico ≈ 31 MB.
- `export --film` del fixture: ≈ 40 ms, pico ≈ 32 MB.
- `export --svg` de `slide`: ≈ 40 ms / pico ≈ 40 MB; `--pdf` de `slide`: ≈ 140 ms / pico ≈ 40 MB.
- Tamaños: SVG terrenos 22.412 B; PDF terrenos 218.202 B; film terrenos 23.752 B;
  SVG slide 2.073 B; PDF slide 11.575 B.
- (Referencia F4: `render` ≈ 155 ms / 40 MB; `inspect` ≈ 29 ms / 31 MB; `serve` ocioso ≈ 3,3 MB RSS.)

## Decisiones y desvíos

- **Formato 2 → 3:** incompatible hacia adelante; `parse` normaliza v1/v2 a v3 y
  `validate` exige 3 (`unsupported version N (expected 3)`). Avisar a quien tenga
  documentos v2: al guardar quedan en v3.
- **SVG sin librería extra:** se reconstruye el vectorial a partir de la medición de
  Blood Browser, así no se suma peso ni un motor nuevo; PDF sí delega en
  `blood-browser pdf`.
- **Film estático:** los clips no animan; sirven para pasar a `bloodmotion` como base
  (por eso el aviso `sweep_static`). Timeline real queda como pendiente.
- **Iconos SVG monocromos:** se asume `fill` único del nodo (trazos sin color propio);
  iconos multicolor necesitarían otro tipo o un SVG como imagen.

## Cómo reproducir a mano

```bash
export TMPDIR="$HOME/.cache/bloodframe-tmp"
B="$TMPDIR/bloodframe-f5"
cd fixtures/terrenos
"$B" export --svg "$TMPDIR/ter-svg" --json
"$B" export --pdf "$TMPDIR/ter-pdf" --json
"$B" export --film "$TMPDIR/ter-film" --page p_desktop --duration 4 --json
"$B" template list --json
"$B" init "$TMPDIR/slide" --template slide --json
cd "$TMPDIR/slide" && "$B" export --svg "$TMPDIR/slide-svg" --json
```
