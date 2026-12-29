# Prompts para Nano Banana 3 — icono de Blood Frame

El icono actual del repo (`assets/icon/bloodframe-icon.svg`, PNGs en `assets/icon/`) sirve como referencia de marca: fondo negro cálido, marco con marcas de corte y una gota roja. Si querés una versión generada con Nano Banana 3, usá estos prompts y después recortá/limpiá el resultado a 1024×1024.

## Consejos antes de usarlo

- Generá en **1:1** y a la mayor resolución disponible (ideal 1024×1024 o 2048×2048).
- Pedí **fondo sólido** (no transparente) para que el modelo no invente texturas; después se puede recortar en círculo/cuadrado con bordes redondeados.
- Evitá que incluya texto: un icono sin letras funciona mejor a 64 px. Si querés monograma, usá la variante con `BF`.
- Generá **4 variantes** con el mismo prompt cambiando solo la línea *Variación* y elegí la más legible a tamaño chico.
- Guardá el archivo final como `assets/icon/bloodframe-icon-1024.png` y regenerá los PNG chicos.

## Prompt principal (inglés, recomendado)

```text
Design a modern, minimalist app icon for "Blood Frame", a lightweight headless design tool for AI agents. Square 1:1 icon, 1024x1024, flat vector style, crisp geometric shapes, no text, no letters, no gradients, no 3D, no shadows, no photographic elements, no watermark.

Concept: a bold cream-colored square frame outline (#F2EFE6) centered on a near-black background (#0B0B10), surrounded by four thin cream crop-mark corners like print registration marks. Inside the frame, a single vivid blood-red droplet (#E23B3B) with a clean teardrop silhouette, slightly breaking through the bottom edge of the frame as if the ink bleeds past the trim line. One small soft pink highlight stroke on the droplet for depth. Generous padding, evenly balanced negative space, strong silhouette that stays readable at 32px. Professional developer-tool branding, similar quality to Figma, Linear or Vercel app icons, but warmer and print-inspired.

Variation: centered composition with the droplet overlapping the bottom frame border. Rounded-square icon tile with deep black background. Ultra-clean edges, vector-like finish.
```

## Variantes del prompt (cambiá solo la línea *Variation*)

1. **Gota que sangra (la actual):**
   `Variation: centered composition with the droplet overlapping the bottom frame border, rounded-square icon tile.`
2. **Marco con esquina sangrada:**
   `Variation: no droplet; a bold cream square frame with one bottom-right corner melting into a blood-red blob that spills outside the frame like wet ink, crop marks in the corners, asymmetric and bold.`
3. **Monograma BF geométrico:**
   `Variation: minimal geometric monogram made of a cream frame and a blood-red letter F built from two straight bars, negative space forming a subtle B, flat and iconic, no other text.`
4. **Sello de imprenta:**
   `Variation: a circular print-registration target with crosshair marks, a cream ring and a single red ink drop in the center, like a stamp for a print shop, flat vector, bold shapes.`

## Prompt en español (por si preferís pedirlo en castellano)

```text
Creá un icono de aplicación moderno y minimalista para "Blood Frame", una herramienta de diseño headless y liviana para agentes de IA. Icono cuadrado 1:1, 1024x1024, estilo vectorial plano, formas geométricas nítidas, sin texto, sin letras, sin degradados, sin 3D, sin sombras, sin fotografía, sin marca de agua.

Concepto: un marco cuadrado crema (#F2EFE6) centrado sobre fondo casi negro (#0B0B10), rodeado por cuatro marcas de corte finas en las esquinas como las de imprenta. Dentro del marco, una sola gota roja intensa (#E23B3B) con silueta de lágrima, que se sale un poco por el borde inferior del marco como tinta que sangra más allá del corte. Un pequeño brillo rosa suave en la gota para dar volumen. Buen aire alrededor, espacio negativo equilibrado, silueta fuerte que se lea a 32 px. Marca de herramienta para desarrolladores con calidad tipo Figma, Linear o Vercel, pero con inspiración de imprenta.

Variación: composición centrada, la gota cruza el borde inferior del marco, fondo negro profundo, acabado vectorial limpio.
```

## Prompt negativo / qué evitar

Agregá al final (o como negative prompt si tu interfaz lo permite):

```text
Avoid: text, letters, numbers, logos, watermarks, photorealism, 3D render, bevels, glassmorphism, complex gradients, drop shadows, busy textures, thin hairlines that disappear at small sizes, multiple colors beyond black/cream/red, cluttered background, mockup frames, device screens.
```

## Cómo adaptar el resultado al repo

1. Elegí la variante más legible a 32×32 y 64×64.
2. Exportala como PNG cuadrado de 1024×1024 con fondo `#0B0B10` y esquinas redondeadas (~22% de radio).
3. Reemplazá `assets/icon/bloodframe-icon-1024.png` y generá los tamaños:
   ```bash
   magick assets/icon/bloodframe-icon-1024.png -resize 512x512 assets/icon/bloodframe-icon-512.png
   magick assets/icon/bloodframe-icon-1024.png -resize 256x256 assets/icon/bloodframe-icon-256.png
   magick assets/icon/bloodframe-icon-1024.png -resize 128x128 assets/icon/bloodframe-icon-128.png
   magick assets/icon/bloodframe-icon-1024.png -resize 64x64   assets/icon/bloodframe-icon-64.png
   ```
4. `docs/social-preview.png` y `docs/demo.gif` usan la versión 512; regeneralos si cambia mucho el icono.

## Prompt v2 (corrige el icono generado)

La primera imagen generada estaba bien de concepto pero tenía borde blanco, marcas de corte finas/desalineadas, el borde inferior del marco asomando raro junto a la gota y un brillo demasiado glossy. Este prompt pide una versión limpia, *full-bleed* y plana.

### Prompt principal v2 (inglés)

```text
Design a refined v2 app icon for "Blood Frame", a headless design tool for AI agents. Square 1:1, 1024x1024, flat vector, print-shop inspired, crisp geometric shapes, full-bleed composition.

Background: solid near-black #0B0B10 filling the entire canvas edge to edge. No white border, no outer margin, no rounded white tile, no texture.

Center: a bold cream #F2EFE6 square frame outline, perfectly centered, uniform stroke weight, sharp clean corners. Four identical cream print crop marks aligned precisely with the four corners of the frame, placed outside it with equal gaps; make the crop marks bold, same weight as the frame, not thin hairlines, so they stay visible at small sizes.

Hero element: one vivid blood-red #E23B3B droplet with a clean geometric teardrop silhouette, flat 2D, no gradient, no glossy 3D reflection. The droplet is centered horizontally, sits in front of the frame and bleeds decisively past the bottom edge, extending clearly below it by about 15-20% of the frame height. The cream frame's bottom edge stops cleanly behind the droplet; no cream fragments, slivers or stray shapes appear beside the droplet. Add one small flat lighter-red highlight shape on the upper-left of the droplet (simple geometric shape, no blur, no gloss), or omit the highlight entirely.

Balance: even padding around the frame, centered composition, strong silhouette that reads clearly at 32px, precise alignment, clean vector-like edges.

Style: modern developer-tool branding like Figma, Linear or Vercel, but with a print-shop soul. No text, no letters, no numbers, no background patterns, no extra colors beyond near-black #0B0B10, cream #F2EFE6, blood-red #E23B3B and an optional lighter red highlight.
```

### Prompt negativo v2

```text
Avoid: white background, white border, outer margin, white rounded square, sticker outline, mockup, photo, 3D render, bevel, drop shadow, glossy liquid reflection, gradients, glassmorphism, neon, purple, thin hairline crop marks, misaligned crop marks, stray cream fragments beside the droplet, broken frame pieces, extra droplets, text, letters, numbers, watermark, signature, busy texture, anti-aliased fuzz.
```

### Variante B (concepto más propio: esquina que sangra)

Cambiá solo el párrafo *Hero element* por este:

```text
Hero element: the bottom-right corner of the cream square frame breaks open and melts into a single vivid blood-red #E23B3B ink blob that spills diagonally outside the frame, as if wet ink bleeds past the trim line. The frame lines stop cleanly at the red blob, with no stray cream fragments. Flat 2D vector, no gradient, no gloss, no 3D.
```

### Si igual aparece margen blanco

Es lo más común en Nano Banana: pedile explícitamente *"full-bleed, the black background must touch all four edges, zero outer margin"* y, si sigue apareciendo, recortá el contenido y redondeá las esquinas por código:

```bash
# recortar el tile y dejar esquinas transparentes (ajustar 822 si el contenido cambia)
magick input.webp -fuzz 8% -trim +repage -resize 1024x1024 \
  \( +clone -alpha extract -draw "fill black polygon 0,0 0,1024 1024,1024 1024,0 fill white circle 1024,1024 1024,0" \
     \( +clone -flip \) -compose Multiply -composite \( +clone -flop \) -compose Multiply -composite \) \
  -alpha off -compose CopyOpacity -composite -background none assets/icon/bloodframe-icon-1024.png
```

Después generá 512, 256, 128, 64 como en la sección anterior.
