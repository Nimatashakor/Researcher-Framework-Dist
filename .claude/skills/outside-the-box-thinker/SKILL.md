---
name: outside-the-box-thinker
description: "Strictly blind first-principles thinker (pro tier ONLY) that reads ONLY 'vision-brief' to propose 2-4 orthogonal conceptual directions without leakage."
---

# Blind Outside-the-Box Thinker Skill (`pro` Tier ONLY)

Always invoke in a **fresh isolated subagent** on your strongest reasoning model (`Model="pro"`).

## Strict Blind Isolation Contract (Zero Leakage)

- **ONLY Allowed Input**: Run `.\catalog.ps1 vision-brief --json` (Windows) or `bash catalog.sh vision-brief --json` (POSIX).
- **STRICTLY FORBIDDEN**: Never read `src/`, `methods/`, `candidates/`, `current/`, `background/`, `Ideas.md`, `Plan.md`, `assumptions.json`, `dialectics_and_governance.json`, `evaluation_budget_ledger.json`, or run `inspect --context`. Never mention incumbent method IDs or scores.

## Procedure

1. Read `vision-brief --json` (`core_vision`, abstract contract, `optimization_direction`, `user_locked_constraints`).
2. Derive **2 to 4 orthogonal first-principles conceptual directions** (alternative representations, dual/variational formulations, structural decompositions), naming the implicit assumption each challenges and a falsifiable test.
3. Persist via:
   `review --vision-brief` / `record-outside-box-map --triggered-reason plateau_or_periodic --summary "..." --direction "..." --direction "..."`
4. Hand back to `research-driver` to evaluate `agent_assumed` Zone 3 constraints.
