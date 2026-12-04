from __future__ import annotations

from abc import ABC, abstractmethod
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Callable, Iterator

PROTECTED_SPLITS: frozenset[str]
ALL_BENCHMARK_SPLITS: tuple[str, ...]


def is_split_access_authorized() -> bool: ...
def sanitize_json_value(obj: Any) -> Any: ...
def low_discrepancy_sequence(count: int, dims: int, *, seed_offset: int = 0) -> list[list[float]]: ...


@dataclass
class StatefulCandidateProgram:
    fit_fn: Callable[..., Any]
    predict_fn: Callable[..., Any]


class ResearchDomainAdapter(ABC):
    domain_id: str
    direction: str
    objective_is_baseline_ratio: bool
    output_dim: int | None
    has_trivial_bypass: bool
    interaction_mode: str
    strict_zero_overlap: bool
    determinism_atol: float
    replay_atol: float
    replay_rtol: float
    regression_tolerance: float
    determinism_probe_cases: int | None
    comparison_labels: tuple[str, str]
    low_discrepancy_sequence: Callable[..., list[list[float]]]

    @abstractmethod
    def generate_split_cases(self, split: str) -> list[dict[str, Any]]: ...
    def dataset_files(self) -> list[str | Path]: ...
    def load_training_bundle(self) -> Any: ...
    def rollout_closed_loop(self, case: dict[str, Any], step_fn: Callable[..., Any]) -> list[float]: ...
    @staticmethod
    def remaining_budget_seconds(deadline_monotonic: float | None) -> float | None: ...
    def validate_inputs(self, case: dict[str, Any]) -> None: ...
    def is_trivial_bypass(self, case: dict[str, Any]) -> bool: ...
    def trivial_bypass_output(self, case: dict[str, Any]) -> list[float]: ...
    def baseline_case_objective(self, case: dict[str, Any]) -> float | None: ...
    @abstractmethod
    def evaluate_case_primary(self, case: dict[str, Any], output: list[float]) -> dict[str, Any]: ...
    def evaluate_case_fast(self, case: dict[str, Any], output: list[float]) -> dict[str, Any]: ...
    @abstractmethod
    def evaluate_case_reference_replay(self, case: dict[str, Any], output: list[float]) -> dict[str, Any]: ...
    def load_dataset(self, split: str = "discovery") -> list[dict[str, Any]]: ...
    def evaluate_discovery(
        self,
        construct_fn: Callable[..., list[float]] | StatefulCandidateProgram,
        kwargs: dict[str, Any] | None = None,
        *,
        replay_tol: float | None = None,
        replay_atol: float | None = None,
        replay_rtol: float | None = None,
        deadline_monotonic: float | None = None,
    ) -> dict[str, Any]: ...
    def fit_candidate_state(
        self,
        candidate: StatefulCandidateProgram,
        kwargs: dict[str, Any] | None = None,
        deadline_monotonic: float | None = None,
    ) -> Any: ...
    def run_preflight_probe(
        self,
        construct_fn: Callable[..., Any] | StatefulCandidateProgram,
        kwargs: dict[str, Any] | None = None,
        deadline_monotonic: float | None = None,
        *,
        fitted_state: Any = None,
        has_fitted_state: bool = False,
        run_salt: str | None = None,
    ) -> dict[str, Any]: ...
    def evaluate_dataset_with_replay(
        self,
        construct_fn: Callable[..., Any] | StatefulCandidateProgram,
        split: str,
        kwargs: dict[str, Any] | None = None,
        *,
        replay_tol: float | None = None,
        replay_atol: float | None = None,
        replay_rtol: float | None = None,
        deadline_monotonic: float | None = None,
        baseline_case_objectives: dict[str, float] | None = None,
        is_baseline: bool = False,
        fitted_state: Any = None,
        has_fitted_state: bool = False,
        run_salt: str | None = None,
    ) -> dict[str, Any]: ...
    def inspect_benchmark_health(self) -> dict[str, Any]: ...


class WalkForwardDomainAdapter(ResearchDomainAdapter):
    direction: str
    objective_is_baseline_ratio: bool
    has_trivial_bypass: bool
    strict_zero_overlap: bool


def resolve_candidate_program(
    mod_or_fn: Any, fn_name: str = "construct"
) -> Callable[..., Any] | StatefulCandidateProgram: ...
