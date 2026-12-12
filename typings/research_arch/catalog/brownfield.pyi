from __future__ import annotations

from pathlib import Path
from typing import Any

def attach_brownfield_workspace(
    root: str | Path,
    *,
    project_id: str,
    title: str,
    goal: str,
    direction: str = ...,
    objective_unit: str = ...,
    eval_cmd: list[str] | None = ...,
    replay_cmd: list[str] | None = ...,
    execution_kind: str = ...,
    allow_scoped_patch: bool = ...,
    baseline_params: dict[str, Any] | Path | None = ...,
    cases_path: str | Path | None = ...,
    cases_by_split: dict[str, list[dict[str, Any]]] | None = ...,
    writable_globs: list[str] | None = ...,
    immutable_globs: list[str] | None = ...,
    evaluator_artifacts: list[str] | None = ...,
) -> dict[str, Any]: ...

def ingest_background_knowledge(
    root: str | Path,
    *,
    docs_paths: list[str | Path] | None = ...,
    history_path: str | Path | None = ...,
    git_max_commits: int = ...,
    code_globs: list[str] | None = ...,
) -> dict[str, Any]: ...

def query_background_context(
    root: str | Path,
    query: str,
    *,
    top_k: int = ...,
    max_total_chars: int = ...,
) -> dict[str, Any]: ...

def emit_eval_job(
    root: str | Path,
    method_id: str,
    *,
    version: str | None = ...,
    stage: str = ...,
) -> dict[str, Any]: ...

def execute_ticket_locally(
    root: str | Path,
    ticket_id_or_path: str | Path,
    *,
    out_receipt_path: str | Path | None = ...,
) -> dict[str, Any]: ...

def ingest_eval_receipt(
    root: str | Path,
    receipt_path: str | Path,
    *,
    git_commit: bool = ...,
    prune: bool = ...,
) -> dict[str, Any]: ...

def poll_receipt_queue(
    root: str | Path,
    *,
    once: bool = ...,
    interval_seconds: float = ...,
    max_iterations: int = ...,
) -> dict[str, Any]: ...
