---
trigger: always_on
description: Use CodeGraph MCP first to understand symbol relationships, call paths, and impact before editing.
---

# CodeGraph Code Intelligence

This project is indexed with **CodeGraph** (`.codegraph/codegraph.db`) and exposes the `codegraph` MCP server (`codegraph_explore`).

- **Explore First**: Before running multi-file `grep` or `read_file` loops to understand how a feature, class, provider, or flow works — or before editing a symbol — call `codegraph_explore` (`ServerName: "codegraph"`) with the relevant symbol names, file names, or question.
- **Treat Output as Read**: `codegraph_explore` returns verbatim source, call paths, and usage sites; avoid re-reading lines it already returned.
- **Keep Index Fresh**: CodeGraph auto-syncs, or you can run `codegraph sync` via CLI after large refactors if needed.
- **Distinction from Graphify**: CodeGraph (`.codegraph/`) is the approved code intelligence tool for this repo. Do **not** confuse it with Graphify (`graphify-out/`), which remains strictly prohibited by `golden-rules.md`.
