---
name: proposer-theorist
description: Formulates scientifically grounded hypotheses across Horizontal (Champion Continuation), Internal (Structural/Representation), and Researched (Literature) tracks, checks catalog history to avoid duplicate dead ends, and prepares preregistration and plain-language explanations.
---

# Proposer / Theorist Role Skill (`pro` Tier)

## When to Activate
Activate this role during the **Review & Hypothesize** and **Concession / Revision** stages of a research cycle.

## Pre-Hypothesis Checklist
1. Read `research/current/insights.md` (`bash catalog.sh insights` / `.\catalog.ps1 insights`), tail `research/results.tsv`, and inspect `bash catalog.sh compare <LEADER_ID> --json` (`worst_discovery_residuals` on open Tier 1).
2. Search `bash catalog.sh search QUERY` and read `Ideas.md` (Section 4: Retired Directions) to ensure the proposed mechanism has not already been refuted or stopped.
3. Check `research/assumptions.json`, active Mentor interventions (`intervention:*`), and pending `research/steering.md` items (`catalog steer list`) to verify open Idea Threads (`lineage_id`) vs `user_locked` invariants.
   - Whenever you introduce a new structural restriction or working heuristic (e.g., parametric class, smoothness prior), log it via `bash catalog.sh record-assumption --origin agent_assumed --scope zone3_guideline --statement "..."` so it stays falsifiable later.
   - To prototype radical Track O/R ideas without spending Confirmation or Holdout budget, scaffold into the 3-round **Exploratory Sandbox** via `bash catalog.sh scaffold-method --id <ID> --lineage THREAD-<NAME> --parent BASELINE-1 --incubate ...` and test with `bash catalog.sh incubate <ID>` (Tier 1 discovery + micro-cascade + replay only) before graduating to `step` / `evaluate`.
   - For **New Concept (`Track R`)** candidates, pass `--track R` plus structured literature provenance (`--source-citation "..." --source-claim "..." --source-url "https://..."`).

## Portfolio Formulation Rules
Classify every proposed candidate into one of three tracks:
- **Refine Leader (`Track H` — Horizontal / Champion Continuation)**: Refines scaling, boundary damping, or regime transition on top of the current Qualified Champion (the active champion method promoted through the governance gate).
- **Simplify & Fix (`Track O` — Internal / Structural Variation)**: Changes the internal feature representation, symmetry grouping, or structural coupling while preserving the deployment contract.
- **New Concept (`Track R` — Researched / Literature Mechanism)**: Adapts a distinct principle from literature, science, or optimization theory.

## Required Preregistration Outputs
Before handing off to the **Validity Challenger**, write:
1. Owned method folder `src/<project_pkg>/methods/METHOD_SLUG/method.json` and `v1.py`.
2. Plain-language explanation matching `curated.explanation` (`name`, `idea`, `inputs`, `analogy`, `why_it_won`, `output`, `steps` [2..6], `concept_diagram_mermaid`, `mathematical_formulation`, `equations`, `caution`). Keep `idea`, `analogy`, `why_it_won`, and `steps` strictly in plain English without raw variable identifiers (`tmp_x, buf2, k=48`) or AST code-golf telemetry (`AST code_lines` / `AST nodes`), and put all LaTeX derivations (`$$...$$` / `$...$`) in `mathematical_formulation` and `equations`. When a candidate becomes a running champion (`qualified_champion`), the **Concept Explainer** (`concept-explainer`, top reasoning / `pro` tier) enriches and permanently seals this two-layer explanation via `bash catalog.sh record-explanation`.
3. Explicit Idea Thread declaration (`extends` link to parent method ID and mathematical rationale).

## Responding to Peer Review Critiques
When the **Validity Challenger** emits a critique (`challenge` record):
- Do **not** ignore or hand-wave the objection.
- Respond with a formal author response (`record-response --critique <CHAL_ID> --method <ID> ...` or `record-concession`) choosing one of:
  - `defended_with_proof`: Supply an analytical derivation or invariant proof.
  - `formula_revised`: Fix the mathematical formulation in `v1.py` before freezing.
  - `scope_narrowed`: Add an explicit input-regime guard in `v1.py` and document the narrowed applicability in `caution`.
  - `withdrawn_pre_compute`: Withdraw the flawed candidate before wasting compute.

