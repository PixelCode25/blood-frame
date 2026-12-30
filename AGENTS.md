# AGENTS.md — How to work on Blood Frame

1. Read `CONTEXT.md` first, then `docs/BLOOD-RESEARCH.md`, `docs/ARCHITECTURE.md` and `docs/PLAN.md`.
2. Reply in the user's language, with brief messages and no unnecessary jargon.
3. **General scope (F7):** Blood Frame works for web/apps, presentations, posters, social media and print. Any change must preserve that scope (arbitrary sizes/pages, HTML/PNG/SVG/PDF/film/video export).

## Rules

- **The project language is Blood** (decided by the user on 2026-12-28, instead of Rust). Blood is in pre-alpha: pin the compiler version in `package.blood`/`package.lock`, do not assume backward compatibility, and consult `blood guide`, `blood map` and the `skills/blood` skill from the Blood repo before writing code.
- **Do not install tools or dependencies without the user's explicit request** (Blood, Blood Browser, packages, etc.). Propose first and ask permission.
- **Lightweight is a product requirement:** no Chromium/Electron as a base, small binary, low RAM and low disk usage. Measure before/after every change that affects weight and record the numbers.
- **The JSON document is the contract.** If the schema changes, update `docs/ARCHITECTURE.md`, bump the format version and announce it.
- **The renderer sits behind an interface** (see `docs/ARCHITECTURE.md`): do not tie the core to Blood Browser or any other engine.
- **Every output for agents must be deterministic** (same IDs, same order, same hash if nothing changed) and offered in the CLI with `--json` + MCP over stdio.
- **Update `CONTEXT.md`** (status, decisions, changelog) in the same session in which a decision is made or a milestone is completed.
- Never print credentials or ask for secrets in the chat.
- For large tasks, at most 2–3 subagents in parallel.
- Do not copy third-party code without respecting its license (Blood Browser and Blood are MIT; fonts have their own licenses).
