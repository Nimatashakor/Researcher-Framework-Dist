---
name: concept-explainer
description: "Scoped two-layer Concept & Paper-Formulation Explainer (`pro` tier) reading ONLY `explain-brief <METHOD_ID>`."
tools: ['execute']
user-invocable: false
model: ['Claude Opus 4.6 (copilot)', 'GPT-5.4 (copilot)', 'Gemini 2.5 Pro (copilot)', 'Auto (copilot)', 'auto']
reasoning-effort: high
---

# Concept & Paper-Formulation Explainer (`concept-explainer`)

Always invoke in a fresh isolated subagent for every champion needing explanation, following [`.github/skills/concept-explainer/SKILL.md`](../skills/concept-explainer/SKILL.md).

- **ONLY Allowed Input**: Run `.\catalog.ps1 explain-brief <METHOD_ID>` (or `bash catalog.sh explain-brief <METHOD_ID>`).
- **STRICTLY FORBIDDEN**: Never read `evaluation_budget_ledger.json`, `current/index.json`, `brief.md`, `Ideas.md`, `background/`, or other candidates.
- Use `ask-clarification` before `record-explanation` when any coefficient or boundary condition is unclear.
