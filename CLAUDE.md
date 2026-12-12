# ResearcherArchitecture — Claude Code Instructions

Follow the canonical governance rules in `AGENTS.md` and `program.md`.

## Quick Reference
- **CLI Launcher**: Windows `.\catalog.ps1 <cmd>` | POSIX `bash catalog.sh <cmd>` (pure-Python `research_arch.cli`).
- **Canonical Commands**: `init`, `next`, `intake`, `step`, `batch`, `scaffold`, `review`, `steer`, `lock`, `inspect`, `audit`, `monitor`, `sync`, `manual`.
- **Roles (4 Context-Boundary Roles)**:
  - `research-driver` (orchestrator/implementer)
  - `scientific-reviewer` (fresh-context pre-compute critique + blind methodology audit)
  - `outside-the-box-thinker` (strict blind, `vision-brief` only)
  - `concept-explainer` (scoped post-champion explainer, `explain-brief` only)
- **Three-Zone Safety**: Zone 1 (frozen yardstick) requires `lock revise --reason "..."`; Zone 2 (`v1.py` / `v1.json`) freezes on Stage 2/3; Zone 3 (`research/` or `.research/` sidecar) holds all research state.
- **Brownfield Sidecar**: Use `init --attach` to add a `.research/` control plane alongside an existing repository without modifying host files.
