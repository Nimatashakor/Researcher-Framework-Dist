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
) -> dict[str, Any]: ...
