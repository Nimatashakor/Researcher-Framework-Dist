---
description: "Python environment, pure-pip .venv policy, and Zone 1/2/3 coding conventions"
applyTo: "**/*.py"
---

# Python & Environment Conventions

## Virtual Environment Policy (Pure `pip` Only)

A single virtual environment lives at the repository root (`.venv`), created strictly with standard `python -m venv .venv` + `pip` (`.\tools\setup_venv.ps1` on Windows or `bash tools/setup_venv.sh` on Linux/macOS/HPC).

- **Python version**: `>= 3.11` required (`3.12`, `3.13`, and `3.11` tested in CI; prefer `3.12`/`3.13`/`3.11` over `3.14+` for scientific package wheel coverage).
- **Never install into global Python.** Never use `pip install --user`, `uv`, `conda`, or `poetry` in setup instructions.
- **Invoke the `.venv` interpreter explicitly** when running scripts or tests:
  - Windows: `.\.venv\Scripts\python.exe -m unittest discover -s tests -v`
  - Linux/macOS/WSL: `.venv/bin/python -m unittest discover -s tests -v`
- Core framework dependencies in `pyproject.toml` are intentionally empty (`dependencies = []`). Domain packages live in optional extras (`[scientific]`, `[dev]`, `[evolve]`).

## Line Endings & Cross-Platform Determinism

- Always pass `newline="\n"` when calling `.write_text(..., encoding="utf-8")` so Windows checkouts never introduce CRLF hash drift against Zone 1 (`research/pipeline_lock.json`) or Zone 2 (`evidence.json`).
- Keep `catalog_core.digest()` raw-byte consistent so portable ZIP exports (`tools/sync/Update-Catalog.ps1` `Get-FileHash`) verify identically across platforms.
- Never shell out to `bash` or `python3` in cross-platform Python modules or tests when `sys.executable -m research_arch.cli` works natively on both Windows and POSIX.

## Three-Zone Immutability

- **Zone 1** (`compiled `research_arch.governance_gate` module`, `compiled `research_arch._eval_worker` module`, `src/<project_pkg>/adapters/`, `compiled `research_arch.scheduler.compute_gate` module`, `docs/scientific_contract.md`): frozen during research cycles.
- **Zone 2** (`src/<project_pkg>/methods/<slug>/vN.py`): immutable once Stage 2/3 evaluation runs.
- **Zone 3** (`src/<project_pkg>/methods/<slug>/` drafts): mutable sandbox; always return plain Python primitives (`list[float]` via `.tolist()` when using NumPy) and never mutate input `case` dictionaries.
