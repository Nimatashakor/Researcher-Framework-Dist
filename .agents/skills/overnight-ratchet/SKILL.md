---
name: overnight-ratchet
description: >-
  Unattended overnight autonomous research loop governed by program.md (inspired
  by Karpathy's autoresearch 3-file ratchet loop, upgraded with Zone 1 frozen
  pipeline locks, Zone 2 post-evaluation version immutability, executable stop
  criteria, Occam/parsimony complexity gates, and automated cold-archive pruning).
  Activate this skill when the user wants to run an unattended or overnight
  research loop, let the agent loose after onboarding, or trigger /goal or /schedule.
---

# Unattended Overnight Research Loop (`overnight-ratchet`)

Use this skill after Phase 0 onboarding (`init-research-project` and `bash catalog.sh gate-check`) to run the autonomous H/O/R ratchet loop governed by `program.md` (`../../../program.md`).

---

## 1. Pre-Loop Verification

Before entering the loop, run:
```bash
bash catalog.sh charter
bash catalog.sh gate-check
bash catalog.sh intake --compact --json
```
Verify that `pipeline_lock.status` is `"verified"`, `hard_stops.should_stop` is `false`, and `autonomy_mode` in `program.md` (`../../../program.md`) is `overnight_unattended`. Save the returned `cursor` for incremental round checks (`bash catalog.sh intake --compact --since <CURSOR> --json`).

---

## 2. Core Operating Rules (from `program.md`)

1. **NEVER STOP TO ASK FOR PERMISSION (UNLESS ESCALATION BLOCKED)**: At 3am there is nobody there to answer. Check `bash catalog.sh stop-check` at the start of every round and keep iterating until `"should_stop": true` (`target_objective_reached`, `max_rounds_reached`, `global_stagnation_reached`, `confirmation_budget_exhausted`, `holdout_budget_exhausted`, `all_lineages_exhausted`, or `blocked_pending_user_escalation` when a `user_locked`/`zone1_adapter` escalation blocks all Zone 3 work—stopping cleanly saves token budget and surfaces an escalation banner in `ATLAS.md`, `brief.md`, and the web UI).
2. **THREE-ZONE BOUNDARIES**:
   - **Zone 1 (Frozen Yardstick)**: Never modify `compiled `research_arch.governance_gate` module` (`../../../compiled `research_arch.governance_gate` module`), `src/<project_pkg>/adapters/` (`../../../src/<project_pkg>/adapters/`), `compiled `research_arch.scheduler.compute_gate` module` (`../../../compiled `research_arch.scheduler.compute_gate` module`), or `docs/scientific_contract.md` (`../../../docs/scientific_contract.md`). Any unauthorized edit fails `verify_pipeline_lock()`.
   - **Zone 2 (Post-Evaluation Immutable Versions)**: `v1.py` is mutable during Stage 1 `preflight` debugging, and becomes cryptographically immutable once Stage 2/3 (`confirmation` / `holdout`) runs. Never edit a sealed `v1.py` in-place; increment to `v2.py` or create a new method ID.
   - **Zone 3 (Mutable Sandbox)**: Create new candidates under `src/<project_pkg>/methods/<slug>/` and capture governance records via `bash catalog.sh capture`.
3. **OCCAM / PARSIMONY RATCHET, ANTI-CODE-GOLF GUARD & WALL-CLOCK BUDGET**:
   - Extra lines of code above the incumbent incur `parsimony_loc_penalty` (`0.00005` per line); equal score within `parsimony_tie_tolerance` (`1e-6`) with simpler code stays, capped at `max_simplification_only_streak` (`2`) consecutive pure simplifications between genuine objective gains (and pure simplifications do **not** reset `objective_stagnant_rounds`).
   - Every candidate run is bounded by `walltime_seconds_per_run` (`300s`).
4. **ANTI-BLOAT DOCUMENTATION & COLD ARCHIVING**:
   - Keep headlines concise (`idea <= 600` chars, `steps[i] <= 600` chars, `summary <= 320` chars) and store deep mathematical proofs (`<= 4800` chars) in `curated.rationale` and `curated.explanation.mathematical_formulation`.
   - Sub-performing or stale negatives are demoted to `"cold_archive"` (`bash catalog.sh prune`) and hidden from default intake views while remaining 100% retrievable via `--all` or `show ID`.
   - Every running champion (`qualified_champion`) is permanently stamped with `"ever_champion": true` and `"is_running_champion": true` so its two-layer explanation (plain-language intuition + paper-grade mathematical formulation) is preserved forever inside its card, `research/current/CHAMPIONS.md` (`../../../research/current/CHAMPIONS.md`), `research/current/ATLAS.md` (`../../../research/current/ATLAS.md`), and the Web Atlas even after later champions overtake it.

---

## 3. The 6-Step Iterative Ratchet

For each round until `bash catalog.sh stop-check` returns `"should_stop": true`:
1. **Check Compact Revision Cursor, Stop Criteria & Outside-the-Box Triggers**:
   - Run `bash catalog.sh intake --compact --since <CURSOR> --json` (omit `--since` on cold start or whenever `requires_fresh_snapshot: true`). Inspect `expand_ids` and query details strictly on demand via `bash catalog.sh compare <ID> --json` or `bash catalog.sh show <ID> --json` instead of dumping overlapping full `status`/`leaderboard`/`funnel` snapshots each round. Never skip or hide errors, stop flags, or escalations.
   - If `"outside_box_review_due": true` (5-round objective plateau, 12-round periodic cadence, or pre-stop rescue when all lineages freeze): spawn **`outside-the-box-thinker` (`Model: "pro"`)** in a strictly blind context reading **only** `bash catalog.sh vision-brief` (never general intake), record its map with `bash catalog.sh record-outside-box-map`, and invoke **`mentor-supervisor` (`Model: "pro"`)** to inspect `bash catalog.sh assumptions`, set aside stale `agent_assumed` `zone3_guideline` constraints (`set-aside-assumption --unfreeze ...`), or seed 3-round Exploratory Sandbox ideas (`scaffold-method --incubate` + `incubate`).
2. **Propose & Implement Candidate(s) (`proposer-theorist`)**:
   - When `adaptive_discovery_enabled` is active in `program.md` (`../../../program.md`), propose up to `6` distinct idea cards and size open discovery width with read-only `bash catalog.sh plan-batch --input IDEAS.json --out PLAN.json --json` (`<= 3` concurrent open workers, `0` sealed exposures, `<= 1` pilot when costs are unknown), then run `bash catalog.sh run-discovery-batch --plan PLAN.json --json` to shortlist `0` or `1` finalist for sealed gates. In legacy serial mode (absent `adaptive_discovery_enabled`), scaffold one candidate via `bash catalog.sh scaffold-method --id <METHOD_ID> --lineage THREAD-<NAME> --parent <PARENT_ID> --title "..." --hypothesis "..."` (add `--incubate` for Tier 1 sandbox screening) or add `v2.py` for bug recovery. Balance across **Refine Leader (`Track H`)**, **Simplify & Fix (`Track O`)**, and **New Concept (`Track R`)**.
3. **Independent Pre-Compute Peer Review Critique (`validity-challenger`)**:
   - Invoke a fresh-context Reviewer per distinct implementation that will be run (`invoke_subagent` in Antigravity, subagent/`Task` in Claude Code / Cursor / Codex, or isolated review step in CLI) to check invariants, edge cases, and complexity; never reuse a cached reviewer opinion across modified code. Record any critique/response via `bash catalog.sh record-critique` / `bash catalog.sh record-response` (aliases `record-challenge` / `record-concession` / `record-fix`).
4. **Stage 1 Preflight & Tier 1 Discovery Ratchet**:
   - Run `bash catalog.sh preflight <METHOD_ID>` (and optional rapid ablations on Tier 1 via `adapter.evaluate_discovery(fn)`—never access sealed `confirmation`/`fixed`/`external` splits directly). `v1.py` remains editable until Stage 2/3 runs.
5. **Progressive Funnel, Occam Gate, Reference Replay & Checkpoint Explanations**:
   - Run `bash catalog.sh step <METHOD_ID>` (or `evaluate <METHOD_ID>`, auto-updating `research/results.tsv`, `ATLAS.md`, `CHAMPIONS.md`, SVG charts, and `research/browser/index.html`).
   - With `open_cascade_micro_fraction: 0.2`, failing non-baseline candidates screen out on a 20% strided discovery slice (`measurement_scope: "partial"`, `0` sealed exposures) in one pass, while passing candidates seamlessly finish the remaining 80% inside the same worker.
   - Under `enforce_sealed_challenger_hard_gate: true` (or `--strict-sealed-gate`), sealed promotion requires a current SHA-bound `validity-challenger` approval via `bash catalog.sh record-challenger-clearance --method <METHOD_ID> --version <VER> --verdict approved --summary "..."`.
   - Under `review_cadence_mode: checkpoint`, promotions record `pending_checkpoint_reviews` cleanly during the loop; resolve `record-blind-audit` (`blind-overseer`) and `record-explanation` (`concept-explainer`) at checkpoints and verify `bash catalog.sh audit --final` exits `0` with empty `unreviewed_champions` and empty `unexplained_champions` at completion.
6. **Stagnation Guard, Pruning & Next Iteration**:
   - After `max_lineage_stagnation_rounds` (`2`) consecutive non-improving evaluations on an Idea Thread (`lineage_id`), `governance_gate.py` auto-freezes that thread; pivot immediately to a new Simplify & Fix (`Track O`) or New Concept (`Track R`) mechanism family.
   - Run `bash catalog.sh prune` periodically to keep active views lean, then immediately start the next round.
