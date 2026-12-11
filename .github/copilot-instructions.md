# Researcher Framework Dist — GitHub Copilot & Copilot CLI Delta Instructions

Canonical multi-agent governance and operating rules live in [`AGENTS.md`](../AGENTS.md). Keep this file as the Copilot/VS Code delta:

1. **Cold-Start Check**: Always begin with `bash catalog.sh intake --compact --json` (or `.\catalog.ps1 intake --compact --json`), and use `intake --compact --since <CURSOR> --json` plus on-demand `compare <ID> --json` / `show <ID> --json` on subsequent rounds. Do not inspect `.venv/`, `vendor/`, `research/browser/`, or raw `research/current/index.json` directly; hooks in [`.github/hooks/safety.json`](hooks/safety.json) enforce read/write boundaries automatically.
2. **Offline Engine Manuals**: Full user, HPC, architecture, and onboarding guides live inside the compiled wheel: run `bash catalog.sh help` or `bash catalog.sh manual [install|architecture|onboarding|workflow|browser|compute]`.
3. **Domain Code Location**: In this compiled starter, all user domain adapters and candidate methods scaffold inside `src/<project_pkg>/adapters/` and `src/<project_pkg>/methods/<slug>/vN.py` (never create `src/research_arch/`). IDE IntelliSense reads stubs from `typings/research_arch/`.
4. **Custom Agents (`copilot --agent <role>` / `@<role>`)**:
   - **Pickers**: [`init-research-project`](agents/init-research-project.agent.md), [`overnight-ratchet`](agents/overnight-ratchet.agent.md), [`mentor-supervisor`](agents/mentor-supervisor.agent.md)
   - **Isolated Subagents (`user-invocable: false`)**: [`proposer-theorist`](agents/proposer-theorist.agent.md), [`validity-challenger`](agents/validity-challenger.agent.md), [`blind-overseer`](agents/blind-overseer.agent.md), [`outside-the-box-thinker`](agents/outside-the-box-thinker.agent.md), [`concept-explainer`](agents/concept-explainer.agent.md)
   - Model priorities are configured in [`configs/agent_teams/model_routing.yaml`](../configs/agent_teams/model_routing.yaml) and agent skills mirror under [`.github/skills/`](skills/).
