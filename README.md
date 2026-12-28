# Lienzo

> **Nombre provisional** (se puede cambiar; ver `CONTEXTO.md`). Directorio: `~/Documents/Programación/Otros Proyectos/Lienzo`.

Editor de diseño **headless** (sin ventana) pensado para que lo controlen agentes de IA: los agentes crean y editan el diseño, reciben imágenes e información de layout para analizar visualmente el resultado, y el usuario puede ver lo producido con un visor simple. Escrito en **Blood**, con el objetivo de ser lo más liviano posible en RAM, almacenamiento y procesador.

Proyecto independiente del resto (no forma parte de «Trabajo Terrenos» ni de Quartz).

## Estado

**Contexto, plan y spike F0 hecho** (lenguaje elegido: Blood; render validado con Blood Browser sobre la página de terrenos, ver `docs/notas/F0-spike.md`). Todavía no hay código de Lienzo ni remoto en git.

## Documentos

| Archivo | Qué contiene |
|---|---|
| `AGENTS.md` | Reglas para agentes que trabajen en este repo (leer antes de tocar nada). |
| `CONTEXTO.md` | Documento maestro: origen, requisitos, decisiones, estado, pendientes y registro de novedades. |
| `docs/INVESTIGACION-BLOOD.md` | Lo investigado sobre Blood y Blood Browser (con fuentes y límites). |
| `docs/ARQUITECTURA.md` | Propuesta técnica: documento, render, inspección, API para agentes y visor. |
| `docs/PLAN.md` | Fases, criterios de aceptación, riesgos y lista del spike inicial. |
| `docs/notas/F0-spike.md` | Resultado del spike F0: versiones instaladas, mediciones de tiempo/RAM/peso y fidelidad contra Brave. |