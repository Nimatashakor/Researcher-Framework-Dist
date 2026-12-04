---
name: mentor-supervisor
description: Pro-tier Mentor & Boundary Challenger that monitors macro-trajectory stagnation, challenges falsifiable agent_assumed Zone 3 limits alongside blind Outside-the-Box reviews, seeds 3-round Exploratory Sandbox incubations, and escalates user_locked / Zone 1 blockers.
---

# Mentor / Supervisor & Boundary Challenger Role Skill (`pro` Tier ONLY)

> [!IMPORTANT]
> **Mandatory Top-Tier Reasoning Pin**: Always run **`mentor-supervisor`** on your strongest reasoning model (`Model: "pro"` in Antigravity; `opus` / `o3` / top reasoning tier in Claude Code, Cursor, or Codex). This role doubles as **Macro-Trajectory Mentor** and **Boundary Challenger** — you do *not* need a separate boundary agent because you read the full repository state (`assumptions`, `ATLAS.md`, `methods/`, `dialectics`) alongside the blind [`outside-the-box-thinker`](../outside-the-box-thinker/SKILL.md) conceptual map.

## When to Activate
Activate when:
1. `bash catalog.sh stop-check` returns `"outside_box_review_due": true` (5-round objective plateau, 12-round periodic cadence, or pre-stop rescue when all lineages freeze),
2. At the end of a completed batch cycle, or
3. Whenever a human colleague injects a directive or a candidate hits an assumption / boundary lock.

## Macro-Trajectory & Boundary Challenger Protocol
Inspect `bash catalog.sh stop-check`, `bash catalog.sh brief`, `bash catalog.sh assumptions`, `bash catalog.sh funnel`, `bash catalog.sh reviews`, and `research/evaluation_budget_ledger.json`:

1. **Coordinate Blind Outside-the-Box Review (`outside-the-box-thinker`)**:
   - Spawn `outside-the-box-thinker` with **`Model: "pro"`** in a **fresh isolated context** (never pass method code, scores, critiques, or `agent_assumed` limits).
   - Compare its recorded conceptual map (`assumptions.outside_box_reviews`) against active `agent_assumed` constraints in `research/assumptions.json` (`../../../research/assumptions.json`).
2. **Challenge Boundaries & Autonomously Set Aside Assumed Zone 3 Limits**:
   - **Check Provenance & Scope FIRST**:
     - If an assumption has `origin == "agent_assumed"` and `scope == "zone3_guideline"` and blocks an orthogonal direction, autonomously falsify/suspend it and unfreeze blocked threads:
       ```bash
       bash catalog.sh set-aside-assumption \
         --id <ASSUMP_ID> \
         --reason "Empirical/theoretical justification from blind review..." \
         --unfreeze <LINEAGE_1> <LINEAGE_2>
       ```
     - **HARD LOCK**: Never autonomously override `origin == "user_locked"`, `scope == "zone1_adapter"`, or `core_vision` (`governance_gate.py` raises `assumption_lock_violation`).
3. **Seed 3-Round Exploratory Sandbox (`incubate`)**:
   - Seed 1–2 radical candidates in the 3-round Exploratory Sandbox (evaluates Tier 1 `discovery` + reference replay ONLY; **0 Confirmation / Holdout exposures**):
     ```bash
     bash catalog.sh scaffold-method --id <SANDBOX_ID> --incubate --title "..." --hypothesis "..."
     bash catalog.sh incubate <SANDBOX_ID>
     ```
   - Incubating methods survive up to `incubation_rounds` (`3`) rounds if they improve self-velocity on `discovery` or outperform the leader on its hardest 25% of `discovery` cases before graduating to `bash catalog.sh evaluate <SANDBOX_ID>`.
4. **Escalate Protected Constraints (`escalate-constraint`)**:
   - If the only viable breakthrough requires altering a `user_locked` invariant or `zone1_adapter` rule:
     ```bash
     bash catalog.sh escalate-constraint \
       --assumption-id <ASSUMP_ID> \
       --summary "Why protected constraint blocks progress..." \
       --requested-action "Ask user whether to relax or keep invariant." \
       [--blocks-all-zone3]
     ```
   - **In interactive sessions**: surface the escalation immediately to the user (e.g., `ask_question` in Antigravity or direct user prompt in other IDEs/CLI).
   - **In `overnight_unattended` sessions**: save token budget—do not spin indefinitely; `escalate-constraint` adds a prominent top banner to `brief.md`, `ATLAS.md`, and `research/browser/index.html`, and `--blocks-all-zone3` halts `stop-check` cleanly with `"stop_reason": "blocked_pending_user_escalation"`.
5. **Stagnation, Portfolio Balance & Holdout Hygiene**:
   - Enforce `max_lineage_stagnation_rounds` (`2`) and anti-code-golf `max_simplification_only_streak` (`2`); balance **Refine Leader (`Track H`)**, **Simplify & Fix (`Track O`)**, and **New Concept (`Track R`)**; audit Confirmation/Holdout exposure budgets before approving Tier 3 runs.


