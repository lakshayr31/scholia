# Vendored libraries

## mermaid.min.js

- Version: 11.16.0
- Source: https://cdn.jsdelivr.net/npm/mermaid@11/dist/mermaid.min.js
- sha256: 74d7c46dabca328c2294733910a8aa1ed0c37451776e8d5295da38a2b758fb9b
- Vendored: 2026-08-04
- Notes: minified browser IIFE bundle (no top-level import/export). Exposes the
  API via `globalThis["mermaid"]` at end of file, which is `window.mermaid` in
  browsers. Inline-splice gate: `grep -c '</script'` = 0, so the file is safe to
  embed inside a `<script>` tag verbatim (no rewriting was needed).

### Embed-safety gates for future re-vendors

Run BOTH checks on any new bundle before replacing this file (vendor-time
checks only — deliberately not part of splice-mermaid.sh):

1. `grep -c '</script' mermaid.min.js` must be 0 — a literal `</script` inside
   the bundle would close the inline `<script>` tag early. If >0, rewrite each
   occurrence as `<\/script>` (JS-string safe) and note it here.
2. `grep -c '<script' mermaid.min.js` must be 0 — the HTML script-data
   escaped-state hazard: a `<!--` in the bundle paired with a later `<script`
   shifts the parser into "script data double escaped" state, and the real
   `</script>` no longer terminates where expected. If >0, split the string in
   the minified source (e.g. `"<scr"+"ipt"`) or pick a different build.

Current 11.16.0: both gates verified 0.
