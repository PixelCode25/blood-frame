# Prompts for Nano Banana 3 — Blood Frame icon

The repo's current icon (`assets/icon/bloodframe-icon.svg`, PNGs in `assets/icon/`) serves as the brand reference: warm black background, a frame with crop marks and a red droplet. If you want a version generated with Nano Banana 3, use these prompts and then crop/clean the result to 1024×1024.

## Tips before using it

- Generate at **1:1** and at the highest available resolution (ideally 1024×1024 or 2048×2048).
- Ask for a **solid background** (not transparent) so the model doesn't invent textures; afterwards it can be cropped to a circle/square with rounded edges.
- Avoid text: an icon with no letters works better at 64 px. If you want a monogram, use the `BF` variant.
- Generate **4 variants** with the same prompt, changing only the *Variation* line, and pick the most legible at small size.
- Save the final file as `assets/icon/bloodframe-icon-1024.png` and regenerate the small PNGs.

## Main prompt (English, recommended)

```text
Design a modern, minimalist app icon for "Blood Frame", a lightweight headless design tool for AI agents. Square 1:1 icon, 1024x1024, flat vector style, crisp geometric shapes, no text, no letters, no gradients, no 3D, no shadows, no photographic elements, no watermark.

Concept: a bold cream-colored square frame outline (#F2EFE6) centered on a near-black background (#0B0B10), surrounded by four thin cream crop-mark corners like print registration marks. Inside the frame, a single vivid blood-red droplet (#E23B3B) with a clean teardrop silhouette, slightly breaking through the bottom edge of the frame as if the ink bleeds past the trim line. One small soft pink highlight stroke on the droplet for depth. Generous padding, evenly balanced negative space, strong silhouette that stays readable at 32px. Professional developer-tool branding, similar quality to Figma, Linear or Vercel app icons, but warmer and print-inspired.

Variation: centered composition with the droplet overlapping the bottom frame border. Rounded-square icon tile with deep black background. Ultra-clean edges, vector-like finish.
```

## Prompt variants (change only the *Variation* line)

1. **Bleeding droplet (current):**
   `Variation: centered composition with the droplet overlapping the bottom frame border, rounded-square icon tile.`
2. **Frame with a bleeding corner:**
   `Variation: no droplet; a bold cream square frame with one bottom-right corner melting into a blood-red blob that spills outside the frame like wet ink, crop marks in the corners, asymmetric and bold.`
3. **Geometric BF monogram:**
   `Variation: minimal geometric monogram made of a cream frame and a blood-red letter F built from two straight bars, negative space forming a subtle B, flat and iconic, no other text.`
4. **Print-shop stamp:**
   `Variation: a circular print-registration target with crosshair marks, a cream ring and a single red ink drop in the center, like a stamp for a print shop, flat vector, bold shapes.`

## Negative prompt / what to avoid

Add at the end (or as a negative prompt if your interface supports it):

```text
Avoid: text, letters, numbers, logos, watermarks, photorealism, 3D render, bevels, glassmorphism, complex gradients, drop shadows, busy textures, thin hairlines that disappear at small sizes, multiple colors beyond black/cream/red, cluttered background, mockup frames, device screens.
```

## How to adapt the result to the repo

1. Pick the most legible variant at 32×32 and 64×64.
2. Export it as a 1024×1024 square PNG with `#0B0B10` background and rounded corners (~22% radius).
3. Replace `assets/icon/bloodframe-icon-1024.png` and generate the sizes:
   ```bash
   magick assets/icon/bloodframe-icon-1024.png -resize 512x512 assets/icon/bloodframe-icon-512.png
   magick assets/icon/bloodframe-icon-1024.png -resize 256x256 assets/icon/bloodframe-icon-256.png
   magick assets/icon/bloodframe-icon-1024.png -resize 128x128 assets/icon/bloodframe-icon-128.png
   magick assets/icon/bloodframe-icon-1024.png -resize 64x64   assets/icon/bloodframe-icon-64.png
   ```
4. `docs/social-preview.png` and `docs/demo.gif` use the 512 version; regenerate them if the icon changes a lot.

## Prompt v2 (fixes the generated icon)

The first generated image had a good concept but had a white border, thin/misaligned crop marks, the frame's bottom edge peeking out oddly next to the droplet and an overly glossy highlight. This prompt asks for a clean, full-bleed, flat version.

### Main prompt v2 (English)

```text
Design a refined v2 app icon for "Blood Frame", a headless design tool for AI agents. Square 1:1, 1024x1024, flat vector, print-shop inspired, crisp geometric shapes, full-bleed composition.

Background: solid near-black #0B0B10 filling the entire canvas edge to edge. No white border, no outer margin, no rounded white tile, no texture.

Center: a bold cream #F2EFE6 square frame outline, perfectly centered, uniform stroke weight, sharp clean corners. Four identical cream print crop marks aligned precisely with the four corners of the frame, placed outside it with equal gaps; make the crop marks bold, same weight as the frame, not thin hairlines, so they stay visible at small sizes.

Hero element: one vivid blood-red #E23B3B droplet with a clean geometric teardrop silhouette, flat 2D, no gradient, no glossy 3D reflection. The droplet is centered horizontally, sits in front of the frame and bleeds decisively past the bottom edge, extending clearly below it by about 15-20% of the frame height. The cream frame's bottom edge stops cleanly behind the droplet; no cream fragments, slivers or stray shapes appear beside the droplet. Add one small flat lighter-red highlight shape on the upper-left of the droplet (simple geometric shape, no blur, no gloss), or omit the highlight entirely.

Balance: even padding around the frame, centered composition, strong silhouette that reads clearly at 32px, precise alignment, clean vector-like edges.

Style: modern developer-tool branding like Figma, Linear or Vercel, but with a print-shop soul. No text, no letters, no numbers, no background patterns, no extra colors beyond near-black #0B0B10, cream #F2EFE6, blood-red #E23B3B and an optional lighter red highlight.
```

### Negative prompt v2

```text
Avoid: white background, white border, outer margin, white rounded square, sticker outline, mockup, photo, 3D render, bevel, drop shadow, glossy liquid reflection, gradients, glassmorphism, neon, purple, thin hairline crop marks, misaligned crop marks, stray cream fragments beside the droplet, broken frame pieces, extra droplets, text, letters, numbers, watermark, signature, busy texture, anti-aliased fuzz.
```

### Variant B (more distinctive concept: bleeding corner)

Replace only the *Hero element* paragraph with this:

```text
Hero element: the bottom-right corner of the cream square frame breaks open and melts into a single vivid blood-red #E23B3B ink blob that spills diagonally outside the frame, as if wet ink bleeds past the trim line. The frame lines stop cleanly at the red blob, with no stray cream fragments. Flat 2D vector, no gradient, no gloss, no 3D.
```

### If a white margin still appears

This is the most common issue in Nano Banana: ask it explicitly for *"full-bleed, the black background must touch all four edges, zero outer margin"* and, if it still shows up, crop the content and round the corners in code:

```bash
# crop the tile and leave transparent corners (adjust 822 if the content changes)
magick input.webp -fuzz 8% -trim +repage -resize 1024x1024 \
  \( +clone -alpha extract -draw "fill black polygon 0,0 0,1024 1024,1024 1024,0 fill white circle 1024,1024 1024,0" \
     \( +clone -flip \) -compose Multiply -composite \( +clone -flop \) -compose Multiply -composite \) \
  -alpha off -compose CopyOpacity -composite -background none assets/icon/bloodframe-icon-1024.png
```

Then generate 512, 256, 128, 64 as in the previous section.

## Prompt v3 — real redesign (aiming for 9/10)

v1/v2 kept the same symmetric "square with droplet inside" composition, which is correct but generic and makes Nano Banana draw a droplet with a highlight and odd remnants on the frame. v3 changes the **concept** and gives a stronger art direction: an asymmetric print mark where the frame *bleeds* at the corner.

### Main prompt v3 (English)

```text
Create a strong, original app icon mark for "Blood Frame", a headless design tool for AI agents. 1024x1024, square 1:1, full-bleed solid near-black background #0B0B10 that touches every edge of the canvas. No border, no margin, no rounded white tile, no mockup.

Art direction: 1960s Swiss print-shop mark meets modern developer-tool branding, with the confidence of Paul Rand or Otl Aicher. Two flat inks only: warm cream #F2EFE6 and blood red #E23B3B. Pure flat vector shapes, hard crisp edges, matte opaque ink, confident thick strokes, strong asymmetric balance. Not a clip-art icon, not a sticker.

Composition: a bold cream square frame outline, roughly 58% of the canvas width, shifted slightly toward the upper-left, with a uniform thick stroke and sharp 90-degree corners. Four bold cream crop marks, the same thickness as the frame stroke, perfectly aligned with the four frame corners and placed just outside them with even gaps — substantial marks, not hairlines.

The ownable twist: the frame's bottom-right corner is cleanly open. A single bold blood-red #E23B3B teardrop hangs from that opening and spills outside the frame toward the bottom-right, as if red ink is bleeding past the trim line. The drop is one clean flat shape: pointy top, round bottom, no highlight, no gradient, no gloss, no outline. The cream frame lines end cleanly at the opening — no diagonal bevels, no stray slivers, no extra frame pieces, no overlap clutter. The drop and the frame read as one unified mark.

Balance: generous even negative space, centered overall mass, bold silhouette readable at 24px, no thin details, no text, no letters, no numbers, no extra colors, no textures, no shadows, no 3D.
```

### Negative prompt v3

```text
Avoid: droplet centered inside the frame, symmetric clip-art composition, glossy highlight, specular reflection, gradient, 3D, bevel, drop shadow, white background, white border, white margin, rounded white tile, thin hairline crop marks, misaligned crop marks, diagonal cut frame ends, chamfered wedges, notches, stray cream fragments, multiple droplets, ink splatter, text, letters, numbers, watermark, signature, mockup, photo, texture, neon, purple, extra colors.
```

### Variant v3-B — if you prefer to keep the droplet centered

Replace the *Composition* and *The ownable twist* sections with this, keeping the art direction:

```text
Composition: a bold cream square frame outline centered on the canvas, about 60% of the canvas width, with a uniform thick stroke, sharp 90-degree corners, and four bold cream crop marks aligned with the corners (same bold weight as the frame). The bottom edge of the frame is deliberately interrupted in the middle, leaving a clean flat gap. A single vivid blood-red #E23B3B teardrop sits in that gap and flows down outside the frame, like ink escaping a broken trim line. The drop is a clean flat shape, no highlight, no gradient, no gloss. The frame edges terminate in clean straight cuts at the gap — no diagonal bevels, no stray slivers, no extra fragments. Everything reads as one flat bold mark.

Balance: strong centered symmetry with one asymmetric rupture at the bottom, generous negative space, bold silhouette readable at 24px, no thin details, no text, no letters, no numbers, no extra colors, no textures, no shadows, no 3D.
```

### How to use it with Nano Banana

1. Generate 4 images and compare at 32/64 px; pick the one with the clearest silhouette.
2. If a highlight or gradient appears on the droplet, add: *"matte flat ink, zero specular, zero gradient, solid color only"* and regenerate.
3. If wedges or remnants appear on the frame, ask for *"simplify: remove all frame fragments near the drop, clean straight ends"*.
4. Then run the chosen one through the crop/rounding from the v2 section if needed.
