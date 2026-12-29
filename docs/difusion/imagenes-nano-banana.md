# Más imágenes con Nano Banana 3

Además del icono (ver [icono-nano-banana.md](icono-nano-banana.md)), Nano Banana sirve para armar las piezas visuales de lanzamiento y difusión. **Regla importante:** las capturas del producto deben ser renders reales de Blood Frame (`docs/demo.gif`, `docs/notas/f0/*.png`, renders de plantillas). Nano Banana puede hacer composiciones, fondos, ilustraciones y gráficos; no le pidas que invente una interfaz de la app ni capturas falsas.

## Sistema visual (usalo en todos los prompts)

- **Negro:** `#0B0B10`
- **Crema:** `#F2EFE6`
- **Rojo sangre:** `#E23B3B`
- **Gris texto:** `#A8A6A0`
- **Estilo:** flat vector, geométrico, editorial/imprenta, marcas de corte, tipografía sans bold, mucho aire, sin degradados complicados ni 3D.
- **Tipografía sugerida en el prompt:** "bold geometric sans-serif similar to Inter or DejaVu Sans". Ojo: Nano Banana puede deformar texto; si la pieza lleva frases largas, pedí el arte sin texto y agregá el texto vos (ImageMagick, Figma, Canva) o revisá letra por letra.
- **Prompt negativo base:** `no photorealistic, no 3D render, no glassmorphism, no neon, no cyberpunk, no purple gradients, no stock photos, no cluttered layout, no watermark, no fake app UI, no lorem ipsum`.

## 1. Portada / social preview (1280×640)

Para *Settings → Social preview* de GitHub o para cabecera de post. Tamaño 2:1.

```text
Create a 1280x640 horizontal brand banner for "Blood Frame", a headless design tool for AI agents. Flat vector, editorial print-inspired, near-black background #0B0B10. On the left, a large cream frame outline with four print crop marks and a single blood-red #E23B3B droplet breaking past the bottom edge. On the right, bold cream #F2EFE6 sans-serif title "Blood Frame", a smaller red subheading "Headless design editor for agents", and a small cream line "CLI · MCP · SVG / PDF / video". Generous negative space, precise grid alignment, crisp geometric shapes, no gradients, no 3D, no shadows, no photographic texture. Keep the text short and spelled exactly as given. Modern developer-tool branding like Linear or Vercel, but warm and print-inspired.
```

## 2. Infografía del flujo de trabajo (1600×900)

Para README, blog o LinkedIn. Explica el ciclo agente → diseño → render → export.

```text
Flat vector workflow infographic, 1600x900, dark background #0B0B10, cream #F2EFE6 and red #E23B3B accent colors, print-inspired with subtle crop marks in the corners. Four connected steps arranged left to right with simple geometric icons and large arrows: 1) a JSON document card icon labeled "doc.json", 2) a terminal/CLI + MCP connector icon labeled "CLI / MCP", 3) a screen frame with a target/crosshair icon labeled "render + inspect", 4) four output tiles labeled "HTML", "SVG", "PDF", "MP4". Use bold geometric sans-serif typography, clean grid, generous spacing, no gradients, no 3D, no fake UI screenshots, no photorealism. Short labels only, spelled exactly as written.
```

Si Nano Banana deforma las etiquetas, generá primero **sin texto** y agregá las etiquetas con ImageMagick o en un editor.

## 3. Gráfico de lanzamiento para X / LinkedIn (1600×900)

```text
Launch graphic for "Blood Frame", 1600x900. Dark #0B0B10 background with subtle cream print crop marks in the corners. Center-left: the cream frame + blood-red droplet logo mark. Right: big bold cream headline "Design from the terminal", below it a red line "Headless design editor for agents", and three small cream feature pills stacked: "JSON + CLI --json", "MCP · 24 tools", "HTML · SVG · PDF · MP4". One small red badge in the bottom corner reading "~2 MB · open source". Flat vector, editorial, crisp typography, lots of negative space, no gradients, no 3D, no photos. Spell all text exactly as provided.
```

## 4. Portada de video / demo (1280×720)

Para YouTube o miniatura del video de 30 segundos.

```text
YouTube thumbnail for a coding tool demo, 1280x720. Dark #0B0B10 background, bold cream #F2EFE6 typography, red #E23B3B accents. Left two-thirds: huge cream frame logo with a red droplet bleeding over the bottom edge, and a small terminal prompt "$ bloodframe export --video" in cream monospace. Right third: bold stacked text "HEADLESS DESIGN" in cream and "FOR AGENTS" in red, with a small cream caption "30-second demo". High contrast at small sizes, flat vector, clean geometric shapes, no photos, no clutter, no 3D, no watermark. Spell text exactly as written.
```

## 5. Banner para README de awesome-mcp / listados (1200×300)

```text
Slim horizontal banner 1200x300 for an MCP server listing. Near-black #0B0B10 background, cream #F2EFE6 square frame logo with crop marks and a red #E23B3B droplet on the left. Bold cream title "Blood Frame MCP" and smaller cream subtitle "24 tools · stdio · local · no API keys". Thin red accent line under the title. Flat vector, minimal, editorial, lots of negative space, no gradients, no 3D, no photos. Exact text only, no extra words.
```

## 6. Comparación visual (1600×1000)

Para explicar en qué se diferencia de Penpot, OpenPencil y Figma MCP.

```text
Clean comparison infographic, 1600x1000, near-black #0B0B10 background, cream #F2EFE6 text and lines, red #E23B3B highlight for the first column. A four-column table drawn as minimal flat vector blocks with bold headers: "Blood Frame", "Penpot", "OpenPencil", "Figma MCP". Five row labels on the left in small cream text: "headless", "~2 MB", "JSON in git", "CLI + MCP", "HTML/SVG/PDF/MP4". Use cream check marks and muted gray dashes in the cells matching real capabilities: Blood Frame all checks; Penpot check for HTML/SVG/PDF, dash for headless and ~2 MB; OpenPencil mixed; Figma MCP check for CLI+MCP, dash for ~2 MB. Flat vector chart style, thin rounded outlines, generous spacing, no gradients, no 3D, no photos. Spell all labels exactly as written.
```

## 7. Hoja de variantes del icono (opcional)

```text
Icon exploration sheet, 1536x1024, near-black #0B0B10 background. Four square app-icon variants of the same brand arranged in a 2x2 grid with even margins, each 384x384 with rounded corners: (A) cream frame with four crop marks and a red droplet bleeding past the bottom edge, (B) cream frame with one bottom-right corner melting into a red ink blob, (C) geometric cream "BF" monogram with a red F, (D) circular print-registration target with cream crosshairs and a red ink drop. Flat vector, bold shapes, cream #F2EFE6 and red #E23B3B on black #0B0B10 only. No labels, no text besides the optional BF monogram, no gradients, no 3D, no shadows.
```

## Dónde va cada imagen

| Pieza | Tamaño | Dónde guardarla / usarla |
|---|---|---|
| Icono | 1024×1024 → 512/256/128/64 | `assets/icon/` (ver [icono-nano-banana.md](icono-nano-banana.md)) |
| Portada / social preview | 1280×640 | `docs/social-preview.png` y *Settings → Social preview* |
| Infografía del flujo | 1600×900 | `docs/difusion/flujo.png` y README o post |
| Lanzamiento X/LinkedIn | 1600×900 | Adjuntar en los posts de [posts.md](posts.md) |
| Portada de video | 1280×720 | Miniatura del video del [guion-demo.md](guion-demo.md) |
| Banner de listados | 1200×300 | Cabecera en listados o README alternativo |
| Comparación | 1600×1000 | README o post técnico |
| Variantes del icono | 1536×1024 | `docs/difusion/iconos-variantes.png` (elección interna) |

## Flujo recomendado

1. Generá cada pieza con Nano Banana en la resolución pedida.
2. Revisá que el texto esté bien escrito; si no, regenerá pidiendo **sin texto** y agregalo después.
3. Pasá la imagen por ImageMagick para ajustar tamaño exacto y comprimir:
   ```bash
   magick pieza.png -resize 1280x640^ -gravity center -extent 1280x640 -strip docs/social-preview.png
   ```
4. No reemplaces `docs/demo.gif`: ese debe seguir siendo renders reales de Blood Frame.
