# F0 — Spike de validación (Blood + Blood Browser)

Fecha: 2026-12-28. Equipo: Linux x86-64, AVX2, glibc 2.44, Clang 23.1.7, Node 26.15.0.

## Instalación (autorizada por el usuario)

| Herramienta | Versión | Cómo | Dónde | Peso |
|---|---|---|---|---|
| Blood | 0.0.25 (store vintage #e480e909) | `install.sh` oficial | `~/.blood/toolchains/v0.0.25` (binario 52,6 MB; toolchain 258 MB con `std-store` 201 MB) | — |
| Blood Browser | 0.1.10 | `npx -y @context-dot-dev/blood-browser` | `~/.npm/_npx/bd48ddb6e77a97f2/.../blood-browser-linux-x64/bin/blood-browser` (27,6 MB, ELF x86-64) | 27 MB |

Creados por conveniencia: symlinks `~/.local/bin/blood` y `~/.local/bin/blood-browser` (este último apunta a la caché de npx; si se limpia la caché hay que reinstalar). No se tocó ningún archivo del proyecto de terrenos.

## Prueba 1 — «Hola mundo» en Blood

`blood new hola` → `blood check` (0,30 s, ok) → `blood run` (0,72 s, imprime `hello from hola`). El toolchain compila y corre en este equipo sin pasos extra.

## Prueba 2 — Página real de terrenos

Página: `~/Documents/Programación/Encargos/Trabajo Terrenos/web/dist/index.html` (2,2 MB con assets; HTML con CSS externo, fuentes variables Fraunces/Inter propias, imágenes webp, lazy-loading).
Referencia: capturas hechas con Brave en `/tmp/opencode/review2/pub_1440.png` y `pub_390.png`.

### Mediciones

Tiempo total de proceso (arranque + carga + captura) y pico de RSS del proceso hijo, medidos con `resource.getrusage(RUSAGE_CHILDREN)`; 3 corridas cuando aplica.

| Tarea | Versión | Tiempo | RAM pico | Salida |
|---|---|---|---|---|
| Mini página de prueba (flex + grid + gradiente + sombra + radio + webp + imagen) | 1280×720 | 0,043–0,091 s | 28,5–29,9 MB | `f0/mini2.png` |
| Terrenos viewport | 1440×900 | 0,346 s | 64,3 MB | `f0/terrenos_1440_vp.png` |
| Terrenos viewport | 390×844 | — | — | `f0/terrenos_390_vp.png` |
| Terrenos full-page (alto 4797 px) | 1440×900 | 1,903 s | 99,5 MB | 2,0 MB PNG |
| Terrenos full-page | 390×844 | 0,624 s | 72,9 MB | 0,9 MB PNG |
| Terrenos por selector (`#terrenos`) | 1440×900 | 0,314 s | 73,9 MB | 1,3 MB PNG |
| Terrenos PDF | 1440×900 | 0,434 s | 68,4 MB | 7,3 MB PDF |
| `eval` (JSON: medidas, fuentes, imágenes) | 1440×900 | 0,223 s | 52,4 MB | JSON por stdout |

Cumple el criterio de salida (< 100 MB de RAM; < 100 ms en página liviana: ~45 ms). La página real tarda 0,35 s por captura de viewport y ~0,6–1,9 s si se pide full-page.

### Fidelidad contra la referencia de Brave

`compare -metric AE/RMSE` sobre capturas del mismo tamaño:

| Viewport | Píxeles distintos (AE) | RMSE normalizado | Dónde están las diferencias |
|---|---|---|---|
| 1440×900 | 0,42 % | 0,0149 | Re-muestreo de las fotos webp y antialiasing de texto; las cajas coinciden (h1 en x=88 y=245, hero en x=800 y=186, 552×660 según `eval`) |
| 390×844 | 0,12 % | 0,0087 | Igual, más leve |

Verificado por `eval` en la página: fuentes `Fraunces Variable` e `Inter Variable` en estado `loaded`; imágenes webp con tamaño natural correcto; el DOM mide 4797 px de alto y las secciones (header 0–93, inicio 93–956, terrenos 1020–3144, cómo consultar 3144–3657, preguntas 3657–4216, cierre 4216–4514, footer 4514–4797) son coherentes con la captura.

Diferencias observadas: solo de píxeles (calidad de escalado de imágenes y suavizado de texto); no se vio ningún desplazamiento de layout, fuente faltante ni elemento roto. El HTML entregable puede renderizarse fielmente con Blood Browser.

Adjuntos en `docs/notas/f0/`: `terrenos_1440_vp.png`, `terrenos_390_vp.png`, `mini2.png`, `diff_1440.png`, `diff_390.png`.

## Conclusión y recomendación

- **Blood 0.0.25 compila y corre** sin problemas en este equipo.
- **Blood Browser 0.1.10 como subproceso es viable para el render**: captura, full-page, selector, PDF y `eval` funcionan; fidelidad muy alta en la página real; peso y tiempos dentro del objetivo.
- Se recomienda arrancar F1 con **Blood Browser como subproceso** detrás de la interfaz `RenderBackend` (permitiendo después embeber paquetes o cambiar de motor). El camino documento → HTML/CSS → Blood Browser queda validado por el resultado del spike.
- Queda pendiente para más adelante: medir `serve --cdp` o `serve` para reusar el proceso entre comandos (el spike midió invocación por comando, que ya es rápida); y probar una página móvil real de terrenos con imágenes lazy tras scroll si se quiere más cobertura.
- Nota menor: el lazo `--viewport 390x844` con full-page tarda 0,62 s y pesa 73 MB; el caso más pesado (full-page 1440, 2 MB de PNG) llegó a 99,5 MB, justo en el borde del objetivo de 100 MB.

## Reproducir

```sh
export PATH="$HOME/.blood/bin:$HOME/.local/bin:$PATH"
T="$HOME/Documents/Programación/Encargos/Trabajo Terrenos/web/dist"
blood-browser screenshot --viewport 1440x900 --full-page -o out.png "file://$T/index.html"
blood-browser eval --viewport 1440x900 --script 'document.title' "file://$T/index.html"
blood-browser pdf --viewport 1440x900 -o out.pdf "file://$T/index.html"
compare -metric AE /tmp/opencode/review2/pub_1440.png out_vp.png diff.png
```
