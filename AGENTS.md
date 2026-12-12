# Researcher Framework Dist — Agent Operating Instructions

These instructions govern all AI coding and research agents operating in this compiled starter workspace.

## 1. Cold-Start Intake, Onboarding & Overnight Loops

1. **Always begin every round with**:
   ```bash
   bash catalog.sh next --json
   ```
   *(Or `bash catalog.sh intake --compact --json`; on Windows PowerShell use `.\catalog.ps1 next --json`; inspect `bash catalog.sh insights` for persistent cross-round memory.)*
2. **If `state == "awaiting_onboarding"`**: Do NOT run `gate-check`, `evaluate`, or `scaffold-method` yet. Activate [`init-research-project`](.agents/skills/init-research-project/SKILL.md), align with the researcher on splits, constraints, and baseline, and run `bash catalog.sh new-app ... --preset <auto|simulation_control|timeseries_walkforward|ml_empirical|empirical_cohort_cv>`.
3. **Unattended Overnight Loop (`program.md`)**: After onboarding and `gate-check`, consult `program.md` (`bash catalog.sh charter`) and activate [`overnight-ratchet`](.agents/skills/overnight-ratchet/SKILL.md). Continue autonomously until `stop-check` reports `"should_stop": true`.
4. **Token Hygiene**: Never read `.venv/`, `vendor/`, `research/browser/`, `~/.research_arch/vaults/`, or raw `research/current/index.json` directly. Prefer `intake --compact --json` (and `intake --compact --since <CURSOR> --json` on subsequent rounds) with on-demand `compare <ID> --json` and `show <ID> --json` over repeated full snapshots; keep `vision-brief` and `explain-brief <ID>` strictly isolated from general intake.

## 2. Three-Zone Immutability, Splits & Scientific Authority

- **Zone 1 (Frozen Yardstick)**: Compiled `research_arch` core engine + user domain adapter package `src/<project_pkg>/adapters/` + `research/dataset_manifest.json` + `docs/scientific_contract.md`, cryptographically sealed in `research/pipeline_lock.json`. Never edit Zone 1 during research; upgrades require `benchmark-version revise --reason "..."`. Never create a workspace `src/research_arch/` directory (that would shadow the compiled engine).
- **Zone 2 (Version Immutability)**: Each candidate method lives under `src/<project_pkg>/methods/<slug>/`. Once `vN.py` enters Stage 2/3 evaluation (`confirmation`/`holdout`), never overwrite it in place — increment bug fixes to `v2.py` with `recovery_of`, or scaffold a new method ID for formula changes.
- **Zone 3 (Mutable Sandbox)**: Prototype hypotheses with `scaffold-method [--incubate]` and `incubate <ID>` (Tier 1 discovery + replay only; 0 Confirmation/Holdout cost).
- **3-Tier Capability-Sealed Splits & Constraints**:
  - `discovery` (Tier 1 open), `confirmation` (Tier 2 sealed), `fixed` + `external` (Tier 3 holdout vault with salted `case_id`). Seal external datasets with `bash catalog.sh seal-data <FILE> --tier <discovery|confirmation|holdout|external>` before `benchmark-version freeze`.
  - Promotion is decided 100% deterministically by the Frozen Executable Gate: hard `feasible` / `max_violation` enforcement, separate `evaluate_case_reference_replay` equivalence (`research_arch.metrics_ref`), regression limits, deterministic paired bootstrap 95% CI, fixed `walltime_seconds_per_run`, and Occam AST complexity gating.

## 3. Dialectical Multi-Agent Peer Review & Isolation Rules

Consult [`configs/agent_teams/topologies.json`](configs/agent_teams/topologies.json) and [`configs/agent_teams/model_routing.yaml`](configs/agent_teams/model_routing.yaml):
- [`proposer-theorist`](.agents/skills/proposer-theorist/SKILL.md) (`pro`): Balanced H (refine leader), O (simplify/fix), and R (new concept) formulations; author responses (`record-response`).
- [`validity-challenger`](.agents/skills/validity-challenger/SKILL.md) (`pro`, fresh context): Pre-compute validity/boundary critiques (`record-critique`). Critical critiques block `preflight`/`evaluate` until resolved.
- [`blind-overseer`](.agents/skills/blind-overseer/SKILL.md) (`pro`, fresh context): Post-gate subgroup/tail/claim audit (`record-blind-audit`).
- [`mentor-supervisor`](.agents/skills/mentor-supervisor/SKILL.md) (`pro`): Stagnation triage, `set-aside-assumption` for stale `agent_assumed` `zone3_guideline` heuristics, `incubate` seeding, `escalate-constraint` for `user_locked` blockers.
- [`outside-the-box-thinker`](.agents/skills/outside-the-box-thinker/SKILL.md) (`pro`, **STRICT BLIND ISOLATION**): Reads **only** `bash catalog.sh vision-brief` (never methods, scores, critiques, `Ideas.md`, or `assumptions.json`) when `stop-check` flags `outside_box_review_due`.
- [`concept-explainer`](.agents/skills/concept-explainer/SKILL.md) (`pro`, **STRICT SCOPED ISOLATION**): Reads **only** `bash catalog.sh explain-brief <ID>` (plus `ask-clarification`) for each `qualified_champion` and records two-layer plain-language + LaTeX math explanations (`record-explanation`).

## 4. Compute & Standardized Reporting Order

- Run `bash catalog.sh gate-check` before compute batches; dispatch heavy jobs via `tools/slurm_submit.sh --method <ID> --no-rebuild` (Slurm) or `python -m research_arch.scheduler.local_ws_runner` (workstation pool), and pull remote results with `bash catalog.sh sync pull`.
- End every research cycle report in this exact 7-section order:
  **1. State -> 2. Execution -> 3. Dialectics -> 4. Evidence -> 5. Frontier -> 6. Changes -> 7. Next action**.
