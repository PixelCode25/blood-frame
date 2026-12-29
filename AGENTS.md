# AGENTS.md — Cómo trabajar en Blood Frame

1. Leer primero `CONTEXTO.md`, después `docs/INVESTIGACION-BLOOD.md`, `docs/ARQUITECTURA.md` y `docs/PLAN.md`.
2. Responder en español rioplatense, mensajes breves y sin tecnicismos innecesarios.
3. **Alcance general (F7):** Blood Frame sirve para web/apps, presentaciones, carteles, redes e impresión. Cualquier cambio debe mantener ese alcance (tamaños/páginas arbitrarios, export HTML/PNG/SVG/PDF/film/video).

## Reglas

- **El lenguaje del proyecto es Blood** (decidido por el usuario el 2026-12-28, en lugar de Rust). Blood está en pre-alpha: fijar la versión del compilador en `package.blood`/`package.lock`, no asumir compatibilidad hacia atrás y consultar `blood guide`, `blood map` y la skill `skills/blood` del repo de Blood antes de escribir código.
- **No instalar herramientas ni dependencias sin pedido explícito del usuario** (Blood, Blood Browser, paquetes, etc.). Primero proponer y pedir permiso.
- **Liviano es requisito de producto:** nada de Chromium/Electron como base, binario chico, poca RAM y poco disco. Medir antes/después de cada cambio que afecte el peso y anotar las cifras.
- **El documento JSON es el contrato.** Si cambia el esquema, actualizar `docs/ARQUITECTURA.md`, subir la versión del formato y avisar.
- **El renderizador va detrás de una interfaz** (ver `docs/ARQUITECTURA.md`): no atar el núcleo a Blood Browser ni a ningún otro motor.
- **Todo output para agentes debe ser determinista** (mismos IDs, mismo orden, mismo hash si no cambió nada) y ofrecerse en CLI con `--json` + MCP por stdio.
- **Actualizar `CONTEXTO.md`** (estado, decisiones, registro de novedades) en la misma sesión en que se tome una decisión o se termine un hito.
- Nunca imprimir credenciales ni pedir secretos en el chat.
- Para tareas grandes, como máximo 2–3 subagentes en paralelo.
- No copiar código de terceros sin respetar su licencia (Blood Browser y Blood son MIT; las fuentes tienen sus propias licencias).