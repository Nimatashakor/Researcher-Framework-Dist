---
name: validity-challenger
description: Fresh-context devil's advocate that critically investigates theoretical, asymptotic, boundary, and complexity validity ("Think It Through") before any heavy compute is spent. Emits formal challenge records and verifies proposer concessions.
---

# Fresh-Context Validity Challenger Role Skill (Deep Reasoning / `pro` Tier)

## When to Activate
Activate this role **after** a hypothesis is formulated and **before** Stage 2/3 evaluation is submitted. Whenever possible, invoke this role in a **fresh subagent context** (`invoke_subagent` in Antigravity, `Task`/subagent in Claude Code / Cursor / Codex, or an isolated review pass in CLI) so it has zero attachment to the Proposer's narrative.

## "Think It Through" Investigation Protocol
Inspect only the candidate's `method.json`, `vN.py` source code, `docs/scientific_contract.md` (falling back to `docs/scientific_contract_template.md` only if uninitialized), and related prior failures in the catalog. Test the hypothesis against five adversarial questions:

1. **Boundary Regimes & Optional Equilibrium / Trivial Bypass**:
   - If the active project sets `has_trivial_bypass: true`, does the formula reduce *exactly* to `adapter.trivial_bypass_output(case)` on symmetric/trivial inputs? (Skip bypass requirement when `has_trivial_bypass: false`.)
   - What happens at extreme boundaries (degenerate or zero inputs, high volatility/dispersion spikes, minimum dimension $d = 1$ vs. large $d$, saturation limits)? Can division by zero, `NaN`, or `Inf` occur?
2. **Domain Invariants, Causality & Conservation**:
   - Does the construction violate causality (look-ahead bias), simplex/leverage bounds, symmetry, or conservation constraints required by `docs/scientific_contract.md`?
3. **Hidden Cheat / Admissibility Audit**:
   - Does `construct()` perform hidden online search, multi-trial objective evaluation, hindsight selection, in-place `case` mutation, or exceed the runtime/complexity budget?
4. **Novelty vs. Prior Stopped Recipes**:
   - Is this genuinely a distinct mechanism, or a renamed parameter tweak of a stopped direction in `Ideas.md`?
5. **Float32 / Numerical Precision Sensitivity**:
   - Will small terms underflow, suffer catastrophic cancellation, or round away at target floating-point precision?

## Emitting Critiques & Verifying Author Responses
- If any defect, unproved boundary assumption, or ambiguity is found, emit a critique (`challenge` record) via `bash catalog.sh record-critique --method <ID> --severity critical --summary "..." --rationale "..."` (alias `record-challenge`, with `severity: "critical" | "major" | "minor"`).
- `governance_gate.py` deterministically blocks Stage 1/2/3 evaluation until every `critical` critique linked to the candidate has an explicit author response/concession record (`bash catalog.sh record-response --critique <CHAL_ID> --method <ID> --resolution defended_with_proof|formula_revised|scope_narrowed|withdrawn_pre_compute --summary "..."`, alias `record-concession`). Self-marking a critical challenge `"resolved"` without an author response record is rejected.
