from pathlib import Path
from typing import Any

class GovernanceGateError(RuntimeError):
    funnel_stage: str
    def __init__(self, message: str, *, funnel_stage: str = ...) -> None: ...

def resolve_sealed_dataset_path(root: str | Path, ref: str) -> Path: ...
def _resolve_sealed_dataset_path(root: str | Path, ref: str) -> Path: ...
def audit_workspace(root: str | Path, *, final: bool = False) -> dict[str, Any]: ...
def calibrate_noise_floor(root: str | Path, *, repeats: int | None = None, split: str = "fixed") -> dict[str, Any]: ...
def compute_next_action(root: str | Path, *, since_cursor: str | None = None) -> dict[str, Any]: ...
def explain_now(root: str | Path, method_id: str | None = None) -> dict[str, Any]: ...
def record_challenger_clearance(
    root: str | Path,
    method_id: str,
    version: str | None = None,
    *,
    verdict: str = "approved",
    summary: str = "",
    rationale: str = "",
    record_id: str | None = None,
    title: str | None = None,
) -> dict[str, Any]: ...
def run_catalog_step(
    root: str | Path,
    method_id: str,
    *,
    version: str | None = None,
    walltime_seconds: float | None = None,
    strict_sealed_gate: bool = False,
    git_commit: bool = False,
    prune: bool = True,
    open_only: bool = False,
) -> dict[str, Any]: ...

def scaffold_method(
    root: str | Path,
    method_id: str,
    folder: str | None = None,
    title: str | None = None,
    hypothesis: str = "",
    mechanism: str = "Candidate hypothesis",
    lineage_id: str | None = None,
    parent_id: str | None = None,
    incubate: bool = False,
    track: str | None = None,
    literature_sources: list[dict[str, Any]] | None = None,
    execution_kind: str = "python_callable",
) -> dict[str, Any]: ...

def seal_external_dataset(
    root: str | Path,
    source_path: str | Path,
    *,
    tier: str = "holdout",
    name: str | None = None,
    group_column: str | None = None,
    description: str = "",
    fresh_holdout_cutoff: str | None = None,
) -> dict[str, Any]: ...
