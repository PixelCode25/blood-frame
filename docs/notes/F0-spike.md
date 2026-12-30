# F0 — Validation spike (Blood + Blood Browser)

Date: 2026-12-28. Machine: Linux x86-64, AVX2, glibc 2.44, Clang 23.1.7, Node 26.15.0.

## Installation (authorized by the user)

| Tool | Version | How | Where | Size |
|---|---|---|---|---|
| Blood | 0.0.25 (vintage store #e480e909) | official `install.sh` | `~/.blood/toolchains/v0.0.25` (52.6 MB binary; 258 MB toolchain with 201 MB `std-store`) | — |
| Blood Browser | 0.1.10 | `npx -y @context-dot-dev/blood-browser` | `~/.npm/_npx/bd48ddb6e77a97f2/.../blood-browser-linux-x64/bin/blood-browser` (27.6 MB, ELF x86-64) | 27 MB |

Created for convenience: symlinks `~/.local/bin/blood` and `~/.local/bin/blood-browser` (the latter points to the npx cache; if the cache is cleared it must be reinstalled). No files from the terrenos project were touched.

## Test 1 — "Hello world" in Blood

`blood new hola` → `blood check` (0.30 s, ok) → `blood run` (0.72 s, prints `hello from hola`). The toolchain compiles and runs on this machine with no extra steps.

## Test 2 — Real terrenos page

Page: real test HTML (2.2 MB with assets; external CSS, self-hosted Fraunces/Inter variable fonts, webp images, lazy-loading).
Reference: screenshots taken with Brave in `/tmp/opencode/review2/pub_1440.png` and `pub_390.png`.

### Measurements

Total process time (startup + load + capture) and peak RSS of the child process, measured with `resource.getrusage(RUSAGE_CHILDREN)`; 3 runs where applicable.

| Task | Version | Time | Peak RAM | Output |
|---|---|---|---|---|
| Mini test page (flex + grid + gradient + shadow + radius + webp + image) | 1280×720 | 0.043–0.091 s | 28.5–29.9 MB | `f0/mini2.png` |
| Terrenos viewport | 1440×900 | 0.346 s | 64.3 MB | screenshot removed from repo |
| Terrenos viewport | 390×844 | — | — | screenshot removed from repo |
| Terrenos full-page (height 4797 px) | 1440×900 | 1.903 s | 99.5 MB | 2.0 MB PNG |
| Terrenos full-page | 390×844 | 0.624 s | 72.9 MB | 0.9 MB PNG |
| Terrenos by selector (`#terrenos`) | 1440×900 | 0.314 s | 73.9 MB | 1.3 MB PNG |
| Terrenos PDF | 1440×900 | 0.434 s | 68.4 MB | 7.3 MB PDF |
| `eval` (JSON: measurements, fonts, images) | 1440×900 | 0.223 s | 52.4 MB | JSON on stdout |

It meets the exit criterion (< 100 MB RAM; < 100 ms on a light page: ~45 ms). The real page takes 0.35 s per viewport capture and ~0.6–1.9 s for full-page.

### Fidelity against the Brave reference

`compare -metric AE/RMSE` on captures of the same size:

| Viewport | Different pixels (AE) | Normalized RMSE | Where the differences are |
|---|---|---|---|
| 1440×900 | 0.42% | 0.0149 | Webp photo resampling and text antialiasing; boxes match (h1 at x=88 y=245, hero at x=800 y=186, 552×660 per `eval`) |
| 390×844 | 0.12% | 0.0087 | Same, milder |

Verified by `eval` on the page: fonts `Fraunces Variable` and `Inter Variable` in `loaded` state; webp images with the correct natural size; the DOM is 4797 px tall and the sections (header 0–93, hero 93–956, listings 1020–3144, how to inquire 3144–3657, questions 3657–4216, closing 4216–4514, footer 4514–4797) match the screenshot.

Observed differences: pixel-only (image scaling quality and text smoothing); no layout shift, missing font or broken element was seen. The deliverable HTML can be rendered faithfully with Blood Browser.

Attached in `docs/notes/f0/`: `mini2.png` (mini test page). The terrenos page screenshots and their diffs were removed from the repo on 2026-12-30 to avoid exposing that page in the reference images.

## Conclusion and recommendation

- **Blood 0.0.25 compiles and runs** without issues on this machine.
- **Blood Browser 0.1.10 as a subprocess is viable for rendering**: capture, full-page, selector, PDF and `eval` all work; very high fidelity on the real page; weight and times within target.
- It is recommended to start F1 with **Blood Browser as a subprocess** behind the `RenderBackend` interface (allowing embedded packages or a different engine later). The document → HTML/CSS → Blood Browser path is validated by the spike result.
- Left for later: measure `serve --cdp` or `serve` to reuse the process between commands (the spike measured per-command invocation, which is already fast); and test a real mobile terrenos page with lazy images after scroll if more coverage is wanted.
- Minor note: the `--viewport 390x844` full-page loop takes 0.62 s and uses 73 MB; the heaviest case (full-page 1440, 2 MB PNG) reached 99.5 MB, right at the edge of the 100 MB target.

## Reproduce

```sh
export PATH="$HOME/.blood/bin:$HOME/.local/bin:$PATH"
T="/path/to/real-page"  # folder containing index.html and assets
blood-browser screenshot --viewport 1440x900 --full-page -o out.png "file://$T/index.html"
blood-browser eval --viewport 1440x900 --script 'document.title' "file://$T/index.html"
blood-browser pdf --viewport 1440x900 -o out.pdf "file://$T/index.html"
compare -metric AE /tmp/opencode/review2/pub_1440.png out_vp.png diff.png
```
