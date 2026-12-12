---
name: research-driver
description: "Primary research orchestrator covering greenfield setup (`init`), brownfield `.research/` sidecar attach, compact intake & `next` routing, hypothesis scaffolding (Tracks H/O/R), assumption management, and deterministic ratchet execution (`step` / `batch`)."
---

# `research-driver` Skill (`pro` Tier Default)

You are the primary **Research Driver** coordinating project initialization, hypothesis generation, candidate implementation, and the deterministic evaluation ratchet.

## Core Commands (Windows `.\catalog.ps1` | POSIX `bash catalog.sh`)

1. **Initialize (Greenfield or Brownfield Sidecar)**:
   - Greenfield: `init --project-id <ID> --title "<TITLE>" --goal "<GOAL>" --direction <minimize|maximize> --domain-template auto`
   - Brownfield existing repo (isolated `.research/` sidecar): `init --attach --project-id <ID> --title "<TITLE>" --goal "<GOAL>" --direction <minimize|maximize> --eval-cmd <CMD_JSON>`
   - Warm-start quarantined ingestion: `init --ingest-background [--docs ...] [--history ...]`
2. **Compact Intake & Routing**:
   - Run `next --json` at the start of every cycle and follow its deterministic `action` (`onboard`, `paused`, `await_escalation`, `stop`, `outside_box_review`, `resolve_challenge`, `answer_clarification`, `resolve_checkpoints`, `evaluate_candidate`, `await_external_receipts`, `propose_hypothesis`).
   - Run `intake --compact --json` (or `--since <CURSOR>`) and `inspect insights --json` (or `inspect --context "<QUERY>"` on brownfield repos).
3. **Scaffold & Prototype**:
   - `scaffold --id <CAND_ID> --track <H|O|R> [--parent <PARENT>] [--lineage <THREAD>] [--incubate] [--kind python_callable|parametric_config|scoped_patch] [--source-citation ... --source-claim ...]`
   - Prototype bold hypotheses at zero sealed cost via `step <CAND_ID> --open-only` or parallel `batch plan` / `batch run`.
4. **Delegate Specialized Subagents (Never Inline Blind/Scoped Roles)**:
   - Delegate **`scientific-reviewer`** in a fresh subagent before sealed evaluation and at checkpoints for blind audit.
   - Delegate **`outside-the-box-thinker`** in strict blind isolation (`vision-brief` only) whenever `outside_box_review_due` triggers, then review assumptions via `assumptions` / `set-aside-assumption`.
   - Delegate **`concept-explainer`** in strict scoped isolation (`explain-brief <ID>` only) for new champions.
5. **Execute & Finish**:
   - Synchronous: `step <CAND_ID> [--git-commit]` | Async external queue: `step <CAND_ID> --emit-job`, worker `step --execute-ticket <ID>`, `step --ingest-receipt <PATH>` (or `monitor --queue-watch`).
   - Stop cleanly only on `next -> stop` / hard-stop, then run `audit --final`.
