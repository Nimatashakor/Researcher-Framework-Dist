---
name: concept-explainer
description: "Scoped two-layer Concept & Math Explainer (`pro` tier) that reads ONLY `explain-brief <METHOD_ID>` and records plain-language intuition plus paper-grade LaTeX formulation."
---

# `concept-explainer` Skill (`pro` Tier, Scoped Fresh Context)

Always invoke in a **fresh isolated subagent** for every promoted champion requiring explanation (`explain-now`).

## Strict Scoped Isolation Contract

- **ONLY Allowed Input**: Run `.\catalog.ps1 explain-brief <METHOD_ID>` (or `bash catalog.sh explain-brief <METHOD_ID>`).
- **STRICTLY FORBIDDEN**: Never read `evaluation_budget_ledger.json`, `current/index.json`, `brief.md`, `Ideas.md`, `background/`, or other candidates' source files. Never reference other method IDs, lineage IDs, round numbers, or AST telemetry in explanation text.

## Clarifying Questions & Recording

1. If constants, transformations, or boundary assumptions in the target candidate are ambiguous or suspect:
   `ask-clarification --method <METHOD_ID> --question "..."`
   Wait for `research-driver` to answer via pruned `answer-clarification`.
2. Record a permanent two-layer explanation via `record-explanation --method <METHOD_ID> ...`:
   - **Plain-language layer**: `name`, `idea` (`<= 600` chars), `analogy`, `why_it_won`, `inputs`, `output`, `steps` (2-6), `concept_diagram_mermaid` (`flowchart LR`).
   - **Paper-grade layer**: `mathematical_formulation` (`<= 4800` chars, LaTeX), `equations` (1-5), `caution`.
3. Never overwrite prior champions' explanations; running champions are permanently retained.
