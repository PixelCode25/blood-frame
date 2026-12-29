# F6 — Fidelidad, animación real, video y renderer compartido

Nota de cierre de F6 (2026-12-28). Cierra los pendientes técnicos que habían
quedado al terminar F5: medidas decimales, gradientes, curvas, animaciones de
film, integración con video, reutilización del proceso de Blood Browser y una
plantilla de cartel. Sube el formato del documento a **versión 4**.

## Qué se hizo

- **Esquema v4** (ver `docs/ARQUITECTURA.md`):
  - Medidas en **f64** (px con decimales): `w`, `h`, `radius`, `size`,
    `line_height`, `stroke_w`, `min_w/max_w/min_h/max_h`, `pos{x,y}` y
    `gap/pad/pad_x/pad_y`. El JSON canónico recorta el `.0` (`1080`, no
    `1080.0`) y conserva decimales reales (`112.5`, `12.5`, `-180.5`).
  - `fill` acepta gradientes CSS (`linear-gradient(...)`,
    `radial-gradient(...)`, `conic-gradient(...)`) además de colores y tokens;
    se pueden guardar en tokens (`grad.warm`).
  - Nuevo nodo **`path`** con `d` (datos SVG, coordenadas en el `viewBox`
    `0 0 w h`), `fill` y borde opcional (`stroke`/`stroke_w`). Sirve para curvas
    Bézier y formas vectoriales.
  - **Animaciones** a nivel raíz: `animations` con tracks
    `{node, property, keys, start, duration, ease}`. Propiedades: `opacity`,
    `x`, `y`, `scale`, `rotate`; `keys` son valores equiespaciados; `ease` ∈
    `linear|in|out|in_out`; tiempos en segundos relativos al clip de la página.
  - El formato anterior (v1–v3) se sigue leyendo y se normaliza a v4 al
    guardar; `validate` exige v4. La compatibilidad hacia atrás estricta queda
    para cuando termine todo lo planeado.
- **Compilador HTML**: emite decimales con `fmt_num`, gradientes como
  `background`, nodos `path` como `<svg><path>` y, con `compile_film`, un
  script determinista que aplica la timeline en `window.__timelines.main`
  (`totalTime(t)`), sin GSAP ni dependencias externas.
- **SVG nativo**: exporta gradientes lineales/radiales medidos por Blood
  Browser (`<linearGradient>`/`<radialGradient>` con stops), nodos `path`
  (`<path transform="translate(x y)">`) y medidas decimales.
- **Film animado**: `export --film` incluye las animaciones del documento y
  extiende la duración de cada clip si alguna termina más tarde que
  `--duration`. `bloodmotion check` acepta el film de la plantilla `poster`
  sin avisos y el movimiento se ve entre fotogramas.
- **Video directo**: nuevo `export --video <archivo.mp4> [--page ID]
  [--duration N] [--fps N] [--quality Q]`. Compila el film en
  `.bloodframe/tmp/video`, llama a `bloodmotion render`, copia el MP4 al destino y
  limpia el temporal. `--fps` 1..120 (30 por defecto); `--quality` ∈
  `draft|looks|standard|high|delivery`.
- **Renderer compartido opcional**: si `BLOODFRAME_RENDERER=http://127.0.0.1:PORT`
  está definido, `render`/`inspect`/`observe`/`snapshot`/`verify` y las
  mediciones de `export` usan el `blood-browser serve` ya corriendo vía HTTP,
  inlineando los assets del HTML como data URIs. Sin la variable, todo sigue
  usando subprocesos como antes.
- **Plantilla `poster`**: cartel 1080×1350 con gradiente, curva vectorial,
  medidas decimales y timeline animada; `template list` ahora devuelve
  `blank`, `landing`, `slide`, `poster`.
- **MCP**: suma `export_video` (con `file`, `page`, `duration`, `fps`,
  `quality`) → **24 herramientas**.
- **Diff**: incluye `d` en campos de nodo y `animation_added/removed/changed`.
- **Tests**: 25 unitarios (`v4` decimales/gradiente/path/animaciones y
  validaciones) e integración F1–F6 en verde.

## Detalles de las animaciones

- El documento define las pistas una sola vez; cada pista apunta a un nodo
  único (`node`), así que no hace falta repetir la página.
- En el film, `totalTime(t)` recibe el tiempo global de la composición y
  resta el `data-start` del `.clip` que contiene al nodo. La interpolación es
  por tramos equiespaciados entre `keys`, con la curva de `ease`.
- Varias pistas sobre el mismo nodo (por ejemplo `opacity` y `y`) se combinan
  en una sola transformación `translate(...) scale(...) rotate(...)` y
  `opacity`.
- Validación: nodo existente, propiedad conocida, ≥ 2 keys finitas, `opacity`
  en 0..1, `start >= 0`, `duration > 0`, fin ≤ 3600 s, ease conocido y sin
  pistas duplicadas para el mismo nodo+propiedad.
- `export --film/--video` calcula `max(duration, ceil(fin_de_animaciones))`
  para no cortar el movimiento.

## Renderer compartido: cuándo conviene

Implementado en `src/pool.blood` + `src/backend.blood`. El HTML se lee del
`file://` recién compilado y sus `url("...")`/`src="..."` relativos se
reemplazan por data URIs antes de mandarlo al servicio HTTP de Blood Browser.

Mediciones de este equipo (medianas, incluyendo arranque de la CLI):

| Escenario | Subproceso por comando | `serve` reutilizado |
|---|---|---|
| Mini HTML sin assets: screenshot (`blood-browser` directo) | 12,5 ms | 2,8 ms |
| `fixtures/demo` (assets ≈ 5 KB): `render` | 57,0 ms | 39,0 ms |
| `fixtures/demo`: `inspect` | 24,0 ms | 11,7 ms |
| `fixtures/demo`: `observe` | 87,5 ms | 47,4 ms |
| `fixtures/terrenos` (assets ≈ 375 KB): `render` | 158,7 ms | 192,0 ms |
| `fixtures/terrenos`: `inspect` | 29,0 ms | 38,8 ms |

Conclusión: **conviene reutilizar el proceso cuando el documento es liviano
o se encadenan muchas operaciones** (por ejemplo un agente haciendo varios
`render --node`/`inspect` seguidos). Con assets pesados (fuentes variables +
foto) el costo de base64/inline supera el ahorro de arranque, así que el modo
por defecto sigue siendo el subproceso. El modo compartido es opt-in, no
agrega procesos residentes propios y produce PNG e `inspect.json` idénticos
byte a byte (verificado en integración). No se usó `serve --cdp` porque el
servicio HTTP de Blood Browser expone screenshot/evaluate sin implementar
WebSocket en Blood.

## Mediciones (Blood 0.0.25, este equipo)

- Binario de la CLI: **1.865.520 B ≈ 1,87 MB** (F5: 1.678.568 B; +187 KB).
- `doc validate` / `lint`: ≈ 1,1–1,2 ms; `init --template poster`: ≈ 0,9 ms.
- `render` terrenos: ≈ 128 ms; `inspect` terrenos: ≈ 24 ms;
  `export --svg/--pdf/--film` terrenos: ≈ 28 / 64 / 28 ms.
- `export --svg/--film` poster: ≈ 24 / 23 ms; `export --video` poster
  2 s a 10 fps `draft`: ≈ 0,46 s.
- Tamaños: SVG terrenos 22.412 B, PDF terrenos 218.202 B, film terrenos
  23.752 B (sin cambios); poster SVG 3.123 B, film 5.812 B, MP4 2 s/10 fps
  124.803 B.
- `blood test`: 25/25; `tests/integration.sh`: F1–F6 en verde.

## Decisiones y desvíos

- **Medidas f64 en todo el esquema:** los documentos previos con enteros
  siguen siendo válidos (JSON acepta `96` para un campo f64) y el guardado
  canónico no agrega `.0`; los decimales reales se conservan.
- **Gradientes vía CSS:** no se inventó un modelo de stops en JSON; `fill`
  guarda el gradiente CSS y Blood Browser lo resuelve. El SVG exportado
  reconstruye los stops desde el estilo computado (soporta lineal y radial;
  `conic-gradient` se renderiza en HTML/PNG pero el SVG lo degrada sin crash).
- **`path` sin curvas editables:** el nodo guarda el `d` SVG tal cual; no hay
  todavía edición de nodos Bézier ni booleanas.
- **Video acoplado a bloodmotion:** `export --video` requiere `bloodmotion` en
  PATH (ya instalado en este equipo); si falta, devuelve error `export` claro.
  El film sigue siendo HTML puro y se puede renderizar a mano con
  `bloodmotion render`.
- **Renderer compartido con data URIs:** suficiente para documentos livianos;
  para assets pesados no conviene (ver tabla). `export --pdf` sigue lanzando
  `blood-browser pdf` por página.
- **Plantilla `poster`:** cubre el formato cartel con timeline de ejemplo; no
  cambia el alcance del editor (que sigue siendo documento + HTML/CSS/SVG/PDF/
  film/video).

## Cómo reproducir

```bash
export TMPDIR="$HOME/.cache/bloodframe-tmp"
B="$TMPDIR/bloodframe-f6"
blood build -o "$B"
"$B" init "$TMPDIR/cartel" --template poster --json
cd "$TMPDIR/cartel"
"$B" lint --json
"$B" render --json
"$B" export --svg svg --json
"$B" export --film film --json
bloodmotion check film --json
"$B" export --video cartel.mp4 --duration 2 --fps 24 --quality draft --json
```

Renderer compartido:

```bash
blood-browser serve --port 9333 --workers 1 &
BLOODFRAME_RENDERER=http://127.0.0.1:9333 "$B" observe --json
```
