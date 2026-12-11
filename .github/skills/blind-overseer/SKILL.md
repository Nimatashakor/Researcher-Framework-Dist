---
name: blind-overseer
description: Fresh-context post-gate scientific reviewer that inspects anonymized numerical receipts, subgroup trade-offs, and claim-evidence alignment after the Frozen Executable Gate runs.
---

# Fresh-Context Blind Overseer Role Skill (`pro` Tier)

## Core Principle: Executable Gate First, Blind Review Second
Quantitative pass/fail (Champion promotion, Pareto Frontier admission, regression counts, baseline ties, and independent reference replay equivalence) is decided **100% by frozen executable Python code** in `compiled `research_arch.governance_gate` module`.

The Blind Overseer runs in a **fresh context** *after* the Frozen Executable Gate to perform qualitative and statistical anomaly review that code alone cannot catch:

## Blind Review Checklist
1. **Verify Executable Gate & Replay Receipt**:
   - Confirm `independent_replay` passed with zero tolerance violations and that `evaluation_budget_ledger.json` recorded the Confirmation and Sealed Holdout exposures.
2. **Subgroup & Tail Anomaly Inspection**:
   - Even if aggregate mean objective improved and total regressions passed the gate, check whether a specific regime/cohort suffered severe tail degradation.
   - If a candidate passes aggregate numbers but exhibits a pathological subgroup spike, flag `AnomalyFlaggedForReview` in a `decision` record.
3. **Strict Claim-vs-Evidence Audit**:
   - Compare the candidate's `curated.claims`, `curated.limitations`, and `curated.explanation.caution` against the measured dataset table.
   - Reject any prose claim of "universal improvement", "deployment latency/resource qualification", or "zero regressions" unless that exact metric is proved in the sealed holdout receipt.
4. **Never Loosen Gates & Record Formal Audit Decision**:
   - You may **block** a promotion or require a narrower claim if an unmeasured anomaly is discovered, but you may **never** promote a candidate that failed the Frozen Executable Gate.
   - Persist your review via `bash catalog.sh record-blind-audit --method <ID> --verdict approved|flagged_overfit|rejected --summary "..." --rationale "..."` so `bash catalog.sh audit` confirms zero `unreviewed_champions`.

