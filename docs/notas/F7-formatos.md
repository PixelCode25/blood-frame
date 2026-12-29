# F7 — Alcance general y catálogo de plantillas

Nota de cierre de F7 (2026-12-28). Define oficialmente a Blood Frame como editor de
diseño **general** —web/apps, presentaciones, carteles, redes e impresión— y
ordena las plantillas por formato. **No cambia el esquema del documento**
(sigue en versión 4) ni los fixtures.

## Decisiones

- **Alcance oficial:** igual que Figma en ese sentido, Blood Frame no se limita a
  páginas web. El tamaño de página, la cantidad de páginas, los nodos y las
  salidas ya cubrían carteles y presentaciones; F7 lo hace explícito en el
  producto (plantillas y metadatos) y en la documentación.
- **Sin campo de formato en `doc.json`:** el tamaño y las páginas del documento
  ya expresan el soporte (un A4 a 150 ppp es 1240×1754 px; una presentación es
  un documento de páginas 1920×1080). No hacía falta subir versión.
- **`template list` suma `kind` y `pages`:** de forma aditiva, con `kind` ∈
  `base | web | presentacion | cartel`, para que un agente elija la plantilla
  sin abrir el archivo. Se mantienen `name`, `description`, `width` y `height`.
  En texto plano se muestran categoría y páginas.
- **Plantillas nuevas:** `deck` (presentación de 3 páginas), `social` (cuadrada
  para redes) y `a4` (afiche A4 vertical a 150 ppp), además de las cuatro que
  ya estaban.

## Catálogo

| `name` | `kind` | Tamaño | Páginas | Uso |
|---|---|---|---|---|
| `blank` | `base` | 1440×900 | 1 | Documento mínimo, punto de partida libre |
| `landing` | `web` | 1440×900 | 1 | Página web/app |
| `slide` | `presentacion` | 1920×1080 | 1 | Diapositiva individual |
| `deck` | `presentacion` | 1920×1080 | 3 | Presentación multipágina (portada, desarrollo, cierre) |
| `poster` | `cartel` | 1080×1350 | 1 | Cartel vertical con gradiente y animación |
| `social` | `cartel` | 1080×1080 | 1 | Pieza cuadrada para redes |
| `a4` | `cartel` | 1240×1754 | 1 | Afiche A4 vertical (≈150 ppp) |

## Formatos y salidas recomendadas

| Formato | Cómo se hace | Salidas útiles |
|---|---|---|
| Web/app | Documento con páginas de ancho libre | `--html`, `render`/`observe` PNG |
| Presentación | Varias páginas, típicamente 1920×1080 | `--svg` y `--pdf` por página, `--film`, `--video` |
| Cartel/redes | Página vertical o cuadrada (p. ej. 1080×1350, 1080×1080) | PNG, `--svg`, `--pdf`, `--film`/`--video` si anima |
| Impresión | Página en px equivalentes al papel (A4 150 ppp = 1240×1754) | `--pdf` (una página por hoja), `--svg` |

`export --pdf` imprime cada página al tamaño exacto de la página
(`blood-browser pdf --viewport WxH --paper WxHpx`). `export --film` arma un
clip por página; `export --video` renderiza ese film con `bloodmotion`.
`export --svg` produce un SVG por página y copia `assets/`.

## Qué se tocó

- `src/templates.blood`: `TemplateInfo` suma `kind` y `pages`; nuevas
  `deck`, `social` y `a4`; `list` y `build` actualizados.
- `src/cli.blood`: `template list --json` emite `kind` y `pages`; el modo texto
  muestra `[kind]` y la cantidad de páginas.
- `tests/integration.sh`: aserciones del catálogo actualizadas y sección **F7**
  (deck: 3 páginas, 27 nodos, SVG/PDF/film de 3 clips; social y a4: lint
  limpio, inspect sin alertas, SVG con medidas correctas y PDF `%PDF-`).
- Documentación: `CONTEXTO.md`, `README.md`, `docs/ARQUITECTURA.md`,
  `docs/PLAN.md` y `AGENTS.md`.

## Verificación y mediciones

- `blood check`: ok. `blood test`: 25/25 (sin cambios en el modelo).
- `tests/integration.sh`: F1–F7 completo en verde.
- Binario de la CLI: **1.917.104 B ≈ 1,92 MB** (F6: 1.865.520 B; **+51.584 B
  ≈ +51,6 KB**, casi todo datos de las plantillas).
- `init --template`: deck ≈ 1,2 ms, social ≈ 1,4 ms, a4 ≈ 1,4 ms.
- `render`: deck ≈ 172 ms (3 páginas), social ≈ 80 ms, a4 ≈ 87 ms.
- `inspect`: deck ≈ 29 ms, social ≈ 28 ms, a4 ≈ 32 ms.
- `export --pdf`: deck ≈ 114 ms (3 PDFs), social ≈ 58 ms, a4 ≈ 63 ms.
- `export --svg`: deck ≈ 38 ms, social ≈ 33 ms, a4 ≈ 36 ms.
- `export --film`: deck ≈ 39 ms, social ≈ 33 ms, a4 ≈ 36 ms.
- Tamaños: deck SVG 2.166 B (p1), PDF 12.026 B (p1), film 9.945 B; social SVG
  2.826 B, PDF 12.414 B, film 3.450 B; a4 SVG 3.142 B, PDF 12.892 B, film
  3.841 B.

Mediciones de este equipo con Blood 0.0.25, Blood Browser 0.1.10 y
bloodmotion 0.2.1.

## Cómo reproducir

```bash
export TMPDIR="$HOME/.cache/bloodframe-tmp"
B="$TMPDIR/bloodframe-f7"
blood build -o "$B"
"$B" template list --json
for t in deck social a4; do
  "$B" init "$TMPDIR/$t" --template "$t" --json
  (cd "$TMPDIR/$t" && "$B" lint --json && "$B" render --json && \
    "$B" inspect --json && "$B" export --svg svg --json && \
    "$B" export --pdf pdf --json && "$B" export --film film --json)
done
```
