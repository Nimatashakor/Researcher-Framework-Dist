# Researcher Framework Dist — Agent Operating Instructions

These instructions govern all AI coding and research agents operating in this compiled starter workspace.

## 1. Cold-Start Intake, Onboarding & Overnight Loops

1. **Always begin every round with**:
   ```bash
   bash catalog.sh next --json
   ```
   *(Or `bash catalog.sh intake --compact --json`; on Windows PowerShell use `.\catalog.ps1 next --json`; inspect `bash catalog.sh insights` for persistent cross-round memory.)*
2. **If `state == "awaiting_onboarding"`**: Do NOT run `gate-check`, `evaluate`, or `scaffold` yet. Activate [`research-driver`](.agents/skills/research-driver/SKILL.md), align with the researcher on splits, constraints, and baseline, and run `bash catalog.sh init ... --preset <auto|simulation_control|timeseries_walkforward|ml_empirical|empirical_cohort_cv>` (or `init --attach ...` for brownfield `.research/` sidecars).
3. **Unattended Overnight Loop (`program.md`)**: After onboarding and `gate-check`, consult `program.md` (`bash catalog.sh charter`) and drive [`research-driver`](.agents/skills/research-driver/SKILL.md) until `stop-check` reports `"should_stop": true`.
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
- **`research-driver`** ([SKILL](.agents/skills/research-driver/SKILL.md)): Primary orchestrator combining initialization (`init`), brownfield `.research/` sidecar attach, hypothesis synthesis (Tracks H/O/R), implementation, and ratchet execution (`step` / `batch`).
- **`scientific-reviewer`** ([SKILL](.agents/skills/scientific-reviewer/SKILL.md), `pro`, fresh context): Pre-compute validity critique/clearance (`review critique` / `clearance`) and post-promotion blind methodology audit (`review blind-audit`).
- **`outside-the-box-thinker`** ([SKILL](.agents/skills/outside-the-box-thinker/SKILL.md), `pro`, **STRICT BLIND ISOLATION**): Reads **only** `vision-brief` when `outside_box_review_due` triggers.
- **`concept-explainer`** ([SKILL](.agents/skills/concept-explainer/SKILL.md), `pro`, **STRICT SCOPED ISOLATION**): Reads **only** `explain-brief <ID>` (plus `ask-clarification`) for promoted champions and records two-layer plain-language + LaTeX math explanations.

## 4. Compute & Standardized Reporting Order

- Run `bash catalog.sh gate-check` before compute batches; dispatch heavy jobs via `tools/slurm_submit.sh --method <ID> --no-rebuild` (or `--execute-ticket <ID>`) or `python -m research_arch.scheduler.local_ws_runner`, and pull/export bundles via pure-Python `bash catalog.sh sync <export|pull|fetch>`.
- Brownfield sidecar workflow: `init --attach`, `init --ingest-background`, `inspect --context QUERY`, `step --emit-job`, `step --execute-ticket`, `step --ingest-receipt`, `monitor --queue-watch`.
- End every research cycle report in this exact 7-section order:
  **1. State -> 2. Execution -> 3. Dialectics -> 4. Evidence -> 5. Frontier -> 6. Changes -> 7. Next action**.
