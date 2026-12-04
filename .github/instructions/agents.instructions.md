---
description: "Conventions for authoring dual-harness agent, instruction, and skill files"
applyTo: ".github/agents/**,.github/instructions/**,.github/skills/**,.agents/skills/**,skills/**"
---

# Authoring Agents, Instructions, and Skills

## Where Things Go

| Content | Location |
|---|---|
| User-facing orchestrator | `.github/agents/<Name>.agent.md` |
| Hidden specialist subagent | `.github/agents/<Name>.agent.md` with `user-invocable: false` |
| Scoped rules by file glob | `.github/instructions/<topic>.instructions.md` |
| Mirrored role skills | `.agents/skills/<role>/SKILL.md`, `.github/skills/<role>/SKILL.md`, `skills/<role>/SKILL.md` |
| Model routing & customization | `configs/agent_teams/model_routing.yaml` |

## Frontmatter & Tool Lists

Every `.agent.md` file must declare `name`, `description`, `tools`, `model`, and `reasoning-effort`.

- Orchestrators (`init-research-project`, `overnight-ratchet`, `mentor-supervisor`) declare `agents: [...]` and include `'agent'` and `'vscode/askQuestions'` in `tools`.
- Specialist subagents (`proposer-theorist`, `validity-challenger`, `blind-overseer`, `outside-the-box-thinker`, `concept-explainer`) declare `user-invocable: false`.
- Use dual-harness tool-set aliases (`read`, `search`, `edit`, `execute`, `agent`, `todo`, `vscode/askQuestions`) so the same `.agent.md` works on both the VS Code Local harness and the GitHub Copilot CLI harness.
- Keep prioritized `model:` arrays and `reasoning-effort` synchronized with `configs/agent_teams/model_routing.yaml` (checked by `tests/test_agent_and_harness_contracts.py`).

## Skill & Instruction Parity

- `.github/skills/<role>/SKILL.md` and `.agents/skills/<role>/SKILL.md` must remain byte-for-byte identical; `skills/<role>/SKILL.md` uses `../../` instead of `../../../` for repo-root relative links.
- `applyTo` in `.instructions.md` files must be a comma-separated string, never a YAML list.
- Avoid broken relative Markdown links across all agent, instruction, and skill files.
