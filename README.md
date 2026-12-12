# Researcher Framework Dist — Compiled Starter Workspace

[![License: Non-Commercial Dual](https://img.shields.io/badge/License-PolyForm--Noncommercial--1.0.0%20%2B%20CC--BY--NC--4.0-blue.svg)](LICENSE)
[![Commercial License](https://img.shields.io/badge/Commercial%20License-Contact%20Author-orange.svg)](COMMERCIAL-LICENSE.md)
[![Python 3.11+](https://img.shields.io/badge/Python-3.11%2B%20%28Compiled%20abi3%29-brightgreen.svg)](pyproject.toml)

`Researcher Framework Dist` (`Researcher-Framework-Dist`) is a self-contained, domain-agnostic framework for human researchers and AI coding agents to **hypothesize, critique theoretical & boundary validity before spending compute ("think it through"), implement versioned methods, evaluate across 3-tier capability-sealed splits, verify every row via independent reference replay, escape local optima via a Blind Outside-the-Box Thinker, document every running champion in plain language + LaTeX, and advance the scientific frontier without adaptive overfitting**.

- **Pre-Compiled Native Engine & Zero Clutter**: Core gates, ledger, replay worker, CLI, web assets, and reference manuals are compiled into native Cython `.so`/`.pyd` wheels under [`vendor/wheels/`](vendor/wheels/) with full IDE `.pyi` stubs under [`typings/`](typings/). Your workspace starts clean (`awaiting_onboarding`) containing only your domain code (`src/<your_pkg>/`).
- **Offline & Air-Gapped Ready**: `catalog.sh` / `catalog.ps1` / `catalog.cmd` automatically bootstrap `.venv` offline directly from `vendor/wheels/` with zero external PyPI calls or API keys required. *(This release bundles the Windows `win_amd64` `cp311-abi3` compiled wheel; on Linux or macOS, build a matching wheel from `Researcher-Framework-Dev` via `python3 tools/build_cython_wheels.py --out-dir dist/wheels` and drop it into `vendor/wheels/`.)*
- **Multi-Harness Agent Native**: Ready for **Google Antigravity** ([`.agents/skills/`](.agents/skills/)), **GitHub Copilot & Copilot CLI** ([`.github/copilot-instructions.md`](.github/copilot-instructions.md), [`.github/agents/`](.github/agents/), [`.github/hooks/safety.json`](.github/hooks/safety.json)), **Claude Code / Cursor / Codex / Windsurf** ([`AGENTS.md`](AGENTS.md), [`CLAUDE.md`](CLAUDE.md), [`.claude/skills/`](.claude/skills/)), and standalone terminal CLI.

---

## Quick Start (4 Steps)

### 1. Clone & Verify Offline Bootstrap
```bash
git clone https://github.com/Nimatashakor/Researcher-Framework-Dist.git my-research-project
cd my-research-project
bash catalog.sh intake --compact --json
```
- **Windows PowerShell**: `.\catalog.ps1 intake --compact --json`
- **HPC / Existing Conda GPU Environment** (inherits PyTorch/CUDA without reinstalling):
  ```bash
  bash tools/setup_venv.sh --system-site-packages --verify
  ```
- **Read Offline Manuals Anytime**: `bash catalog.sh help` | `bash catalog.sh manual [section]` | `bash catalog.sh manual --export-docs`

### 2. Initialize Your Research Domain (`new-app`)
Available `--domain-template` presets:
- `timeseries_walkforward` — Chronological walk-forward regime folds with explicit purge/embargo gaps, sequential drifted portfolio weights, transaction costs net of risk-free cash, and `metrics_ref.portfolio_walkforward_ledger` replay.
- `empirical_cohort_cv` — Group/patient/site-aware Cohort Cross-Validation (`group_id` isolation + paired bootstrap 95% CIs) with `metrics_ref` log-loss/ROC-AUC/RMSE replay.
- `prediction_ml` (`ml_empirical`) — Tabular / ML / RL empirical split benchmark.
- `simulation_control` — Physical / control / numerical simulation with hard constraint feasibility (`feasible` / `max_violation`) and optional trivial/balanced bypass check.

```bash
bash catalog.sh new-app   --project-id my-study   --title "My Research Study"   --goal "Maximize out-of-sample generalization with zero constraint regressions."   --domain-template timeseries_walkforward   --direction maximize
```
Or run interactive wizard mode (`bash catalog.sh new-app --wizard`) or attach to an existing brownfield repository via isolated `.research/` sidecar (`bash catalog.sh init --attach --project-id my-study --goal "..." --eval-cmd '[...]'`), warm-start with `init --ingest-background` + `inspect --context QUERY`, or ask your AI agent using the `research-driver` skill.

### 3. Seal External Datasets & Freeze Zone 1
Optionally seal real external CSV/JSONL/Parquet datasets outside the agent-readable holdout tree:
```bash
bash catalog.sh seal-data path/to/discovery.csv --tier discovery
bash catalog.sh seal-data path/to/holdout.csv --tier holdout --group-column subject_id
```
Then customize `src/<your_pkg>/adapters/<slug>_adapter.py` and `src/<your_pkg>/methods/baseline_<slug>/v1.py`, and seal Zone 1:
```bash
bash catalog.sh benchmark-version freeze --reason "Bind domain dataset, evaluator, and baseline"
bash catalog.sh gate-check
bash catalog.sh rebuild
bash catalog.sh audit
```

### 4. Run Discovery, Peer Review & Live Research Atlas
- **Deterministic Router & Insights**: Start rounds with `bash catalog.sh next --json` (or `intake --compact --since <CURSOR> --json`), `bash catalog.sh insights [--add-note "..."]`, and `bash catalog.sh compare <ID> [--json]`.
- **Exploratory Sandbox & Adaptive Discovery (0 Tier-2/3 cost)**: `bash catalog.sh scaffold-method --id CAND-1 --track H|O|R ... --incubate && bash catalog.sh incubate CAND-1 [--profile-timing]`, or batch open screening via `plan-batch` + `run-discovery-batch`.
- **Pre-Compute Peer Review & Challenger Clearance**: `bash catalog.sh record-critique ...` / `record-response ...`, and SHA-bound `record-challenger-clearance --method CAND-1 --verdict approved`.
- **Single-Rebuild Step & Final Audit**: `bash catalog.sh step CAND-1` (preflight, progressive funnel, replay, single rebuild, `research/results.tsv`, optional isolated `--git-commit`), plus `bash catalog.sh audit --final` at loop completion.
- **Human Steering & Live Split-Cockpit Atlas**: `bash catalog.sh steer <add|list|ack|pause|resume>` or launch `bash catalog.sh monitor` (authenticated Pause/Resume & Steer controls, Carbon Light & Dark themes, 2D Epoch-Spiral, Temporal Lineage).
- **HPC Slurm Dry-Run / Sync**: `bash tools/slurm_submit.sh --method CAND-1 --no-rebuild --dry-run` and `bash catalog.sh sync pull <ssh_host> <remote_root>`.

---

## Academic Origins & How to Cite

If you use `Researcher Framework` in academic or non-commercial research, please cite [`CITATION.cff`](CITATION.cff) alongside the foundational works:

```bibtex
@software{tashakor2026researcher_framework,
  author       = {Tashakor, Nima},
  title        = {{Researcher Framework}: Self-Contained Multi-Agent Scientific and Engineering Research Framework},
  year         = {2026},
  month        = dec,
  version      = {2.7.0},
  license      = {PolyForm-Noncommercial-1.0.0},
  url          = {https://github.com/Nimatashakor/Researcher-Framework-Dist}
}

@techreport{ecpe2026ai_whitepaper,
  author       = {{ECPE Task Force on AI in Power Electronics} and Tashakor, Nima},
  title        = {Artificial Intelligence in Power Electronics: A perspective on opportunities, challenges, and future directions},
  institution  = {European Center for Power Electronics (ECPE)},
  address      = {Nuremberg, Germany},
  type         = {White Paper},
  year         = {2026},
  month        = oct,
  doi          = {10.5281/zenodo.23081943},
  url          = {https://doi.org/10.5281/zenodo.23081943}
}

@article{hashemizadeh2025aidriven_psc,
  author       = {Hashemi-Zadeh, Amin and Tashakor, Nima and Hettiarachchi, Sandun and Goetz, Stefan M.},
  title        = {{AI}-Driven Phase-Shifted Carrier Optimization for Cascaded Bridge Converters, Modular Multilevel Converters, and Reconfigurable Batteries},
  journal      = {arXiv preprint arXiv:2511.04470},
  year         = {2025},
  doi          = {10.48550/arXiv.2511.04470},
  url          = {https://arxiv.org/abs/2511.04470}
}

@book{tashakor2023modular_book,
  author       = {Tashakor, Nima},
  title        = {Novel Highly Flexible Modular Power Electronics for Energy Storage and Conversion Systems},
  series       = {Green Energy and Technology},
  publisher    = {Springer},
  address      = {Cham},
  year         = {2023},
  isbn         = {978-3-031-36842-4},
  doi          = {10.1007/978-3-031-36843-1},
  url          = {https://doi.org/10.1007/978-3-031-36843-1}
}
```

---

## License & Commercial Inquiries

- **Non-Commercial Use (Free with Attribution)**: Software and compiled binaries are licensed under **PolyForm Noncommercial 1.0.0** (`PolyForm-Noncommercial-1.0.0`), and documentation/skills/diagrams under **Creative Commons Attribution-NonCommercial 4.0** (`CC-BY-NC-4.0`) — see [`LICENSE`](LICENSE).
- **Commercial Licensing**: Any commercial, corporate R&D, proprietary quantitative/trading, consulting, or revenue-generating use requires a separate commercial license from **Dr. Nima Tashakor** (`nima.tashakor@outlook.com`) — see [`COMMERCIAL-LICENSE.md`](COMMERCIAL-LICENSE.md).
