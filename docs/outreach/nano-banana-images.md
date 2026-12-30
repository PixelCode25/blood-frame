# More images with Nano Banana 3

Besides the icon (see [nano-banana-icon.md](nano-banana-icon.md)), Nano Banana can build the visual pieces for launch and outreach. **Important rule:** product screenshots must be real Blood Frame renders (`docs/demo.gif`, `docs/preview.png`, template renders). Nano Banana can make compositions, backgrounds, illustrations and graphics; don't ask it to invent an app UI or fake screenshots.

## Visual system (use it in every prompt)

- **Black:** `#0B0B10`
- **Cream:** `#F2EFE6`
- **Blood red:** `#E23B3B`
- **Text gray:** `#A8A6A0`
- **Style:** flat vector, geometric, editorial/print, crop marks, bold sans-serif type, lots of air, no complicated gradients or 3D.
- **Suggested font in the prompt:** "bold geometric sans-serif similar to Inter or DejaVu Sans". Note: Nano Banana can distort text; if the piece has long phrases, ask for the art with no text and add the text yourself (ImageMagick, Figma, Canva) or check it letter by letter.
- **Base negative prompt:** `no photorealistic, no 3D render, no glassmorphism, no neon, no cyberpunk, no purple gradients, no stock photos, no cluttered layout, no watermark, no fake app UI, no lorem ipsum`.

## 1. Cover / social preview (1280×640)

For GitHub's *Settings → Social preview* or a post header. 2:1 size.

```text
Create a 1280x640 horizontal brand banner for "Blood Frame", a headless design tool for AI agents. Flat vector, editorial print-inspired, near-black background #0B0B10. On the left, a large cream frame outline with four print crop marks and a single blood-red #E23B3B droplet breaking past the bottom edge. On the right, bold cream #F2EFE6 sans-serif title "Blood Frame", a smaller red subheading "Headless design editor for agents", and a small cream line "CLI · MCP · SVG / PDF / video". Generous negative space, precise grid alignment, crisp geometric shapes, no gradients, no 3D, no shadows, no photographic texture. Keep the text short and spelled exactly as given. Modern developer-tool branding like Linear or Vercel, but warm and print-inspired.
```

## 2. Workflow infographic (1600×900)

For the README, a blog or LinkedIn. Explains the agent → design → render → export loop.

```text
Flat vector workflow infographic, 1600x900, dark background #0B0B10, cream #F2EFE6 and red #E23B3B accent colors, print-inspired with subtle crop marks in the corners. Four connected steps arranged left to right with simple geometric icons and large arrows: 1) a JSON document card icon labeled "doc.json", 2) a terminal/CLI + MCP connector icon labeled "CLI / MCP", 3) a screen frame with a target/crosshair icon labeled "render + inspect", 4) four output tiles labeled "HTML", "SVG", "PDF", "MP4". Use bold geometric sans-serif typography, clean grid, generous spacing, no gradients, no 3D, no fake UI screenshots, no photorealism. Short labels only, spelled exactly as written.
```

If Nano Banana distorts the labels, generate it first **without text** and add the labels with ImageMagick or in an editor.

## 3. Launch graphic for X / LinkedIn (1600×900)

```text
Launch graphic for "Blood Frame", 1600x900. Dark #0B0B10 background with subtle cream print crop marks in the corners. Center-left: the cream frame + blood-red droplet logo mark. Right: big bold cream headline "Design from the terminal", below it a red line "Headless design editor for agents", and three small cream feature pills stacked: "JSON + CLI --json", "MCP · 24 tools", "HTML · SVG · PDF · MP4". One small red badge in the bottom corner reading "~2 MB · open source". Flat vector, editorial, crisp typography, lots of negative space, no gradients, no 3D, no photos. Spell all text exactly as provided.
```

## 4. Video cover / demo (1280×720)

For YouTube or the thumbnail of the 30-second video.

```text
YouTube thumbnail for a coding tool demo, 1280x720. Dark #0B0B10 background, bold cream #F2EFE6 typography, red #E23B3B accents. Left two-thirds: huge cream frame logo with a red droplet bleeding over the bottom edge, and a small terminal prompt "$ bloodframe export --video" in cream monospace. Right third: bold stacked text "HEADLESS DESIGN" in cream and "FOR AGENTS" in red, with a small cream caption "30-second demo". High contrast at small sizes, flat vector, clean geometric shapes, no photos, no clutter, no 3D, no watermark. Spell text exactly as written.
```

## 5. Banner for the awesome-mcp README / listings (1200×300)

```text
Slim horizontal banner 1200x300 for an MCP server listing. Near-black #0B0B10 background, cream #F2EFE6 square frame logo with crop marks and a red #E23B3B droplet on the left. Bold cream title "Blood Frame MCP" and smaller cream subtitle "24 tools · stdio · local · no API keys". Thin red accent line under the title. Flat vector, minimal, editorial, lots of negative space, no gradients, no 3D, no photos. Exact text only, no extra words.
```

## 6. Visual comparison (1600×1000)

To explain how it differs from Penpot, OpenPencil and Figma MCP.

```text
Clean comparison infographic, 1600x1000, near-black #0B0B10 background, cream #F2EFE6 text and lines, red #E23B3B highlight for the first column. A four-column table drawn as minimal flat vector blocks with bold headers: "Blood Frame", "Penpot", "OpenPencil", "Figma MCP". Five row labels on the left in small cream text: "headless", "~2 MB", "JSON in git", "CLI + MCP", "HTML/SVG/PDF/MP4". Use cream check marks and muted gray dashes in the cells matching real capabilities: Blood Frame all checks; Penpot check for HTML/SVG/PDF, dash for headless and ~2 MB; OpenPencil mixed; Figma MCP check for CLI+MCP, dash for ~2 MB. Flat vector chart style, thin rounded outlines, generous spacing, no gradients, no 3D, no photos. Spell all labels exactly as written.
```

## 7. Icon variant sheet (optional)

```text
Icon exploration sheet, 1536x1024, near-black #0B0B10 background. Four square app-icon variants of the same brand arranged in a 2x2 grid with even margins, each 384x384 with rounded corners: (A) cream frame with four crop marks and a red droplet bleeding past the bottom edge, (B) cream frame with one bottom-right corner melting into a red ink blob, (C) geometric cream "BF" monogram with a red F, (D) circular print-registration target with cream crosshairs and a red ink drop. Flat vector, bold shapes, cream #F2EFE6 and red #E23B3B on black #0B0B10 only. No labels, no text besides the optional BF monogram, no gradients, no 3D, no shadows.
```

## Where each image goes

| Asset | Size | Where to store / use |
|---|---|---|
| Icon | 1024×1024 → 512/256/128/64 | `assets/icon/` (see [nano-banana-icon.md](nano-banana-icon.md)) |
| Cover / social preview | 1280×640 | `docs/social-preview.png` and *Settings → Social preview* |
| Workflow infographic | 1600×900 | `docs/outreach/flow.png` and README or post |
| X/LinkedIn launch | 1600×900 | Attach to the posts in [posts.md](posts.md) |
| Video cover | 1280×720 | Thumbnail for the video in [demo-script.md](demo-script.md) |
| Listings banner | 1200×300 | Header in listings or alternative README |
| Comparison | 1600×1000 | README or technical post |
| Icon variants | 1536×1024 | `docs/outreach/icon-variants.png` (internal choice) |

## Recommended flow

1. Generate each piece with Nano Banana at the requested resolution.
2. Check that the text is spelled correctly; if not, regenerate asking for **no text** and add it afterwards.
3. Run the image through ImageMagick to set the exact size and compress:
   ```bash
   magick piece.png -resize 1280x640^ -gravity center -extent 1280x640 -strip docs/social-preview.png
   ```
4. Don't replace `docs/demo.gif`: it must remain real Blood Frame renders.
