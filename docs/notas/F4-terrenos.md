# F4 — Fixture «terrenos» y fidelidad

> **Actualización F5 (2026-12-28):** el fixture migró a **esquema v3** y ahora tiene
> **57 nodos** (suma 3 nodos `icon`: `cta_icon`, `link_arrow`, `card_arrow`; los dos
> últimos reemplazan las flechas de texto y bajan el lint de 26 a **24 `contrast`**).
> Se agregaron `assets/icons/{ne,wa}.svg` (Material Icons, Apache 2.0 con
> `NOTICE.md` y `LICENSE-Apache-2.0.txt`), se regeneró el **golden**
> (`index.html`, `inspect.json`, `p_desktop.png`) y `doc.json` se canonicalizó con
> `font` ordenado por `family|style|weight|src`. Los desvíos de abajo («sin ícono de
> WhatsApp», «sin letter-spacing», «flechas como texto») quedan como contexto
> histórico de F4; el cierre está en `docs/notas/F5-export.md`.

Nota de cierre de F4 (2026-12-28). Documenta el fixture real armado con parte del
diseño de terrenos, la comparación contra las vistas previas de Lunacy, los
desvíos conocidos, el golden y las mediciones de peso/tiempo/RAM.

## Qué se hizo

- **Esquema v2 del documento** (ver `docs/ARQUITECTURA.md`): `fonts` (@font-face),
  `styles` (estilos con nombre), layout `grid` con `cols`, `pad_x`/`pad_y`,
  `stroke`/`stroke_w`, `shadow`, `italic`, `min/max`, `pos {x,y}` y `style: "$nombre"`.
  `parse` acepta documentos v1 y los normaliza a v2; `validate` exige `version == 2`.
- **Compilador HTML** (`src/html.blood`): emite `@font-face`, resuelve estilos
  (`resolve_tree`), genera grid, bordes, sombras, min/max, posicionamiento absoluto,
  padding asimétrico e itálica; fija `font-optical-sizing: none` en los textos.
- **Lint** (`src/lint.blood`): aplica estilos antes de analizar y agrega el issue
  `font_missing` (fuente literal no declarada en `fonts`, solo si el doc declara fuentes).
- **Diff** (`src/diff.blood`): detecta cambios de versión, fuentes
  (`font_added/removed/changed`), estilos (`style_added/removed/changed` con
  `style_node_changed`) y los campos nuevos en nodos/layout.
- **Bug corregido** en `src/png.blood`: el predictor `paeth` hacía `a + b - c` en
  `u64` y desbordaba cuando `p` es negativo (lo disparó el PNG del preview). Ahora
  usa `i64`; test de regresión en `src/png_tests.blood`.

## Fixture `fixtures/terrenos/`

Página `p_desktop` de **1440×950** (header 92 + hero 794 + cinta 64), **56 nodos**,
11 tokens de paleta, 3 `@font-face` y 6 estilos (`card`, `eyebrow`, `h1`,
`stat_value`, `stat_label`, `cinta_item`).

- `doc.json` — documento v2 canónico. Es un recorte fiel del **header + hero + cinta**
  de `diseno/fuente/SPEC.md`; las coordenadas se derivaron de las medidas reales de
  las fuentes (Inter y Fraunces variables, subset latin) y de la especificación.
- `assets/fotos/t1_04.jpg` — foto del hero (la misma del diseño).
- `assets/fonts/{fraunces.woff2, fraunces-italic.woff2, inter.woff2}` — fuentes
  variables reales usadas por la página (`weight: "100 900"`; Fraunces normal e itálica).
- `golden/{index.html, inspect.json, p_desktop.png}` — salida de referencia
  determinista del fixture (HTML compilado, inspect y captura). El render y el inspect
  son idénticos byte a byte entre corridas; `tests/integration.sh` los compara
  (PNG por bytes y, si no, por `diff --json` con 0 píxeles).
- `out/` — temporal de render (ignorado por git).

Estructura de la página: botones y tarjeta se modelan como `frame` con hijos de texto
(posicionados con `pos`), para que el lint herede el fondo correcto; la página usa
posicionamiento absoluto dentro de frames fijos. La cinta materializa 11 ítems
(«3,5 HECTÁREAS», «CONSTRUCCIÓN INCLUIDA», «3.370 M²», «DE CALLE A CALLE»,
«TODO AMURALLADO», «PAGO A CONVENIR» repetidos) hasta `x ≈ 1739`; el frame la
recorta con `overflow: hidden`.

### Desvíos respecto del diseño original (anotados)

| Tema | Diseño | Blood Frame | Motivo |
|---|---|---|---|
| Medidas decimales | 12.5, 11.5, radio 1.5 | 13, 12, radio 2 | `size`/`radius` son `u64` en el esquema |
| Icono WhatsApp del CTA | botón 182 px con ícono | botón 156 px, solo texto | El esquema v2 no tiene nodos SVG/iconos (F5) |
| Flechas NE | SVG | texto `↗` (U+2197) | Sin nodos icono; se aproxima con glifo de Inter |
| `letter-spacing` | -0.03em en H1, .14em en eyebrow/cinta | no soportado | Campo no incluido en v2 |
| `opsz` de Fraunces | preview de Lunacy (ejes por defecto, opsz 9) | `font-optical-sizing: none` → opsz 9 | Ver abajo |
| `line-height` de la cinta | 46 px de pista (desktop 64) | texto con `line_height: 20` en y=22 | Simplificación de la maqueta |
| Animación de la cinta | scroll infinito CSS | ítems fijos | Blood Frame renderiza estado estático |
| Foto | `aspect-ratio 552/660` | imagen 552×660 `fit: cover` | Equivalente a este tamaño |

**`opsz` y por qué `font-optical-sizing: none`:** Fraunces es una fuente variable con
eje óptico. El CSS del sitio real usa `font-optical-sizing: auto`, con lo que a 96 px
el H1 mide 541 px; pero el **preview de Lunacy** (la referencia de diseño) lo dibuja con
los ejes por defecto (opsz 9): 642 px. Blood Frame prioriza el preview y fija
`font-optical-sizing: none` en todo texto, para que el render no dependa del tamaño de
fuente y sea determinista. Medido en Blood Browser: `none` = opsz 9 exacto
(651 px de avance / 643 px de tinta a 96 px).

## Comparación contra el preview de Lunacy

Medición de ancho de tinta con `magick -trim` sobre `preview-desktop.png` recortado a
1440×950 (`preview_top.png`) y `out/render/p_desktop.png`:

| Elemento | Preview | Blood Frame (opsz auto) | Blood Frame (final, `none`) |
|---|---|---|---|
| H1 «Dos terrenos,» (96 px, Fraunces 700) | 642 px | 536 px | **643 px** |
| H1 «de empezar.» (96 px) | 568 px | 479 px | **569 px** |
| Marca «Terrenos» (30 px, Fraunces 700) | 134 px | 132 px | **134 px** |
| Título de tarjeta «San José de los Arroyos» (26 px) | 270 px | 266 px | **271 px** |

Lo demás coincide en posición y tamaño dentro de ±1–2 px: header (marca en 88,37;
navegación Inter 15/500 en x 668/798/952; CTA 1196,22,156×48), hero (eyebrow, H1 en
y 80/176/272, párrafo 548×120, botón 183×56 en y 554, enlace + flecha, hairline y
datos en y 660/682/720, foto 800,36 552×660, tarjeta 736,574 352×142) y cinta (64 px).
Diferencias visuales restantes: ícono de WhatsApp ausente y `letter-spacing` no
soportado (ver desvíos); sombra y radios levemente distintos; la foto se resamplea
con el motor propio.

Diferencia de píxeles reportada por `bloodframe diff` (exacta, sin tolerancia) entre
preview y render: 303.463 de 1.368.000 píxeles (concentrada en la foto y el
antialias de texto). RMSE normalizado de `magick compare`: 8,67 % global;
11,4 % en la zona de texto, 4,6 % en la foto, 13,6 % en la tarjeta y 11,9 % en la cinta.
No hay diferencias de layout.

## Lint e inspect del fixture

- `lint`: **26 issues, todos `contrast` y todos 3.92:1**, 0 de otros tipos.
  Son un hallazgo real de la paleta del diseño, no un bug: `terra` (#C6532B) sobre
  `bone` (#F4EFE3) da 3.92:1 (por debajo de WCAG AA 4.5:1 para texto chico). Afecta a
  `link_text`, `link_arrow`, `card_label`, `card_arrow` y a los 22 nodos de la cinta
  (11 ítems + 11 separadores «•»). El resto del texto (ink sobre bone, bone sobre
  forest, mute sobre bone) pasa.
- `inspect`: 1 alerta esperada, `overflow_x` en `cinta` (contenido 1739 > 1440),
  recortado por `overflow: hidden`; el resto de las cajas coincide con el diseño.
  La integración acepta exactamente esa alerta.

> Nota: los 26 `contrast` se toleran en la prueba de integración contando 26 y
> verificando que todos sean `contrast`; cualquier issue nuevo o de otro tipo rompe
> el test. El fixture documenta un diseño real con un color de marca que no cumple
> WCAG AA para texto chico.

## Pruebas

- `src/model_tests.blood`: 21 tests unitarios (v1→v2, round-trip v2 con fuentes,
  estilos, grid, pos y estilos resueltos, validaciones de fuente/estilo/grid,
  salida HTML con `@font-face`, grid, borde, sombra, `position`, padding asimétrico
  y `font-optical-sizing: none`; reescritura canónica de estilo `"$nombre"`).
- `tests/integration.sh`: sección nueva **F4** — cuentan `validate`, `lint` (26
  contraste), `inspect` (1 alerta `overflow_x`), comparación con el golden
  (HTML, inspect, PNG), `snapshot`/`verify` y determinismo de `doc.json` v2.
  El resto de la integración (F1–F3) sigue en verde con `fixtures/demo` migrado a v2.

## Mediciones (2026-12-28, este equipo)

| Qué | Valor |
|---|---|
| Binario de la CLI | 1.521.896 bytes (≈ 1,45 MiB; F3 ≈ 1,35 MB) |
| Fixture terrenos | 2,4 MB total (assets 372 KB, golden 648 KB, `doc.json` 24 KB) |
| `doc validate` | ≈ 1,3 ms, pico de RSS hijos ≈ 12 MB |
| `lint` | ≈ 1,4 ms, pico ≈ 12 MB |
| `inspect` (terrenos) | ≈ 29 ms, pico ≈ 31 MB |
| `render` (terrenos, 1440×900 → PNG 1440×950) | ≈ 155 ms, pico ≈ 40 MB |
| `serve` ocioso | VmRSS ≈ 3,3 MB |
| `blood test` | 21/21 |
| `tests/integration.sh` | verde completo (F1–F4) |

Crecimiento del binario respecto de F3: +175 KB (0,42 %) por el esquema v2,
compilador, estilos y diff de fuentes/estilos. Sigue muy por debajo de 2 MB.

## Cómo reproducir

```bash
cd fixtures/terrenos
../../$BIN doc validate --json
../../$BIN lint --json          # 26 contrast
../../$BIN inspect --json       # 1 alerta overflow_x en cinta
../../$BIN render --json
cmp out/render/index.html golden/index.html
cmp out/inspect.json golden/inspect.json
cmp out/render/p_desktop.png golden/p_desktop.png
```

(Con `$BIN` apuntando al binario compilado con `blood build -o`.)
