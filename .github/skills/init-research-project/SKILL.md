---
name: init-research-project
description: >-
  Dual-mode structured onboarding and initialization skill for setting up a new
  research project in ResearcherArchitecture. Activate this skill when a user or
  agent wants to initialize, configure, or start a new research project across
  any domain archetype (analytical_law, simulation_optimization, ml_rl_training,
  or general_empirical), define hypotheses/guardrails, and freeze the evaluation pipeline.
---

# Initialize & Set Up a Research Project (`init-research-project`)

Use this skill to guide a human researcher—or autonomously synthesize from available repo/prompt context—through the **7-section onboarding definition** (`research/onboarding_spec.json`), verify the 3-Stage Infrastructure Readiness Gate, and cryptographically freeze the Zone 1 evaluation yardstick in `research/pipeline_lock.json` (`epoch-v1`).

> **Zero External API Key Requirement**: Runs 100% natively in **Antigravity** (using built-in `ask_question`, `invoke_subagent`, and `run_command`), in **GitHub Copilot / Copilot CLI** (via `.github/agents/` + `.\catalog.ps1` on Windows or `bash catalog.sh` on POSIX), in **Claude Code / Cursor / Codex / Windsurf** (via `AGENTS.md` and standard shell/subagent tools), and in **standalone CLI terminals**, with **no external LLM API keys required**.

> **Windows & `.venv` Setup**: Initialize `.venv` first using pure `pip` (`powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\setup_venv.ps1 -Verify` on Windows, or `bash tools/setup_venv.sh --verify` on Linux/macOS/WSL). Prefer `.\catalog.ps1` / `.\catalog.cmd` on Windows and `bash catalog.sh` on POSIX.

---

## Step 1: Select Onboarding Mode (Gradual User Nudging vs. Autonomous Synthesis)

- **Mode A — Collaborative / Gradual User Nudging**:
  - Walk the user through the 7 onboarding sections (or run `bash catalog.sh onboard --wizard` in interactive terminals), proposing domain-appropriate defaults from one of the **4 Domain Archetypes**:
    1. `analytical_law`: Closed-form / control / symbolic laws with exact trivial/balanced bypass (`has_trivial_bypass: true`, `300s` run budget).
    2. `simulation_optimization`: Physics / engineering numerical simulation optimization (`has_trivial_bypass: true`, `600s` run budget).
    3. `ml_rl_training`: Multi-seed ML/RL policy or model training (`has_trivial_bypass: false`, `1800s` run budget).
    4. `general_empirical`: General algorithmic or empirical benchmarks without a closed-form bypass (`has_trivial_bypass: false`, `600s` run budget).
- **Mode B — Autonomous Context Synthesis ("Figure It Out & Start")**:
  - When the user asks you to recommend or infer settings from their prompt/codebase, synthesize all 7 sections directly into `research/onboarding_spec.json` and run `python3 init_project.py --spec research/onboarding_spec.json --sync-docs`.

---

## Step 2: Populate the 7-Section Onboarding Spec (`research/onboarding_spec.json`)

1. **`research_goal`**: `project_id`, `title`, `archetype`, `objective`, `input_contract`, `output_contract`, `direction`.
2. **`expected_hypotheses`**: Initial seed hypotheses across `track_H` (champion continuation), `track_O` (structural/internal), and `track_R` (literature/theory).
3. **`dos_and_donts`**: Domain invariants, admissibility rules, and forbidden shortcuts compiled into `docs/scientific_contract.md`.
4. **`acceptance_criteria`**: `min_improvement_delta`, `max_regressions`, `parsimony_loc_penalty`, `parsimony_tie_tolerance`, `reference_replay_tolerance`.
5. **`starting_points`**: `adapter` (supports `direction = "minimize" | "maximize"`, `objective_is_baseline_ratio = True | False`, scalar or vector outputs, and `low_discrepancy_sequence()` space-filling splits), `baseline_method_id`, `has_trivial_bypass`, `team_topology`, `compute_profile`, `clean_slate` (set `true` / `--clean-slate` for brand-new domains so template demo methods and `Ideas.md`/`Plan.md`/`goal-objective.md` are replaced cleanly).
6. **`expected_verifications`**: Stage 1 (`preflight`), Stage 2 (`discovery` + `confirmation`), Stage 3 (`fixed` + `external` holdout), `inspect_benchmark_health()` (ensuring zero duplicate splits and good feature-range coverage), and `independent_reference_replay`.
7. **`stop_and_pruning_policy`**: `autonomy_mode`, `max_overnight_rounds`, `walltime_seconds_per_run`, `target_objective`, `max_consecutive_stagnant_rounds`, `max_lineage_stagnation_rounds`, `demote_subpar_margin`, `keep_recent_negatives_per_lineage`, and `headline_char_caps`.

---

## Step 3: Run `new-app` or `init_project.py`, Freeze Pipeline Lock (`epoch-v1`) & Verify Gates

```bash
# Option 1 (Recommended for brand-new domains): Scaffold custom adapter + matching BASELINE-1 + clean slate
# Domain templates: auto | timeseries_walkforward | ml_empirical | simulation_control
bash catalog.sh new-app \
  --project-id my-domain-app \
  --title "My Domain Research" \
  --goal "Maximize out-of-sample domain metric with zero regressions." \
  --archetype ml_rl_training \
  --domain-template auto \
  --direction maximize

# Option 2: Interactive terminal wizard for humans
bash catalog.sh new-app --wizard   # or: bash catalog.sh onboard --wizard

# Option 3: Spec-driven or CLI-driven initialization using an existing adapter
python3 init_project.py \
  --spec research/onboarding_spec.json \
  --archetype analytical_law \
  --adapter <project_slug>_adapter \
  --topology pipeline \
  --compute-profile laptop_hybrid \
  --sync-docs
```

Verify readiness, frozen Benchmark Version lock, catalog integrity, and deterministic progress docs:

```bash
bash catalog.sh gate-check --profile laptop_hybrid
bash catalog.sh benchmark-version status
bash catalog.sh stop-check
bash catalog.sh leaderboard
bash catalog.sh atlas
bash catalog.sh audit
```

Confirm that `research/pipeline_lock.json` is `"status": "verified"` (`epoch-v1`) and inspect `research/current/ATLAS.md` (`../../../research/current/ATLAS.md`) or open `research/browser/index.html` in a browser.
