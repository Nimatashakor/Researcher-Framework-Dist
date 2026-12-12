# Researcher Framework Dist — GitHub Copilot & Copilot CLI Delta Instructions

Canonical multi-agent governance and operating rules live in [`AGENTS.md`](../AGENTS.md). Keep this file as the Copilot/VS Code delta:

1. **Cold-Start Check**: Always begin with `bash catalog.sh next --json` or `bash catalog.sh intake --compact --json` (`.\catalog.ps1 next --json` on Windows). Do not inspect `.venv/`, `vendor/`, `research/browser/`, `.research/browser/`, or raw `index.json` directly; hooks in [`.github/hooks/safety.json`](hooks/safety.json) enforce read/write boundaries automatically.
2. **Offline Engine Manuals & Canonical CLI**: Full guides live inside the compiled wheel (`help` or `manual [install|architecture|onboarding|workflow|browser|compute]`). The 14 canonical commands (`init`, `next`, `intake`, `step`, `batch`, `scaffold`, `review`, `steer`, `lock`, `inspect`, `audit`, `monitor`, `sync`, `manual`) support all legacy v2.6 aliases.
3. **Domain Code Location**: In greenfield starters, adapters/candidates scaffold inside `src/<project_pkg>/`; in brownfield sidecar mode (`init --attach`), state & candidates live isolated inside `.research/`. IDE IntelliSense reads stubs from `typings/research_arch/`.
4. **Custom Agents (`copilot --agent <role>` / `@<role>`)**:
   - **Orchestrator**: [`research-driver`](agents/research-driver.agent.md)
   - **Isolated Subagents (`user-invocable: false`)**: [`scientific-reviewer`](agents/scientific-reviewer.agent.md), [`outside-the-box-thinker`](agents/outside-the-box-thinker.agent.md), [`concept-explainer`](agents/concept-explainer.agent.md)
   - Model priorities live in [`configs/agent_teams/model_routing.yaml`](../configs/agent_teams/model_routing.yaml) and skills mirror under [`.github/skills/`](skills/), [`.agents/skills/`](../.agents/skills/), and [`.claude/skills/`](../.claude/skills/).
