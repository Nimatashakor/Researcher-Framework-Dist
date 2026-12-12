#!/usr/bin/env bash
set -euo pipefail

# POSIX PreToolUse hook equivalent to validate-tool.ps1.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../../.." && pwd)"

PY_ROOT="$REPO_ROOT"
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    if command -v cygpath >/dev/null 2>&1; then
      PY_ROOT="$(cygpath -w "$REPO_ROOT")"
    else
      PY_ROOT="$(cd -- "$REPO_ROOT" && pwd -W)"
    fi
    ;;
esac

is_valid_python() {
  local candidate="$1"
  "$candidate" -c "import sys; raise SystemExit(0 if sys.version_info >= (3, 11) else 1)" >/dev/null 2>&1
}

PY_BIN=""
if [[ -n "${PYTHON_BIN:-}" ]] && is_valid_python "$PYTHON_BIN"; then
  PY_BIN="$PYTHON_BIN"
elif [[ -x "$REPO_ROOT/.venv/bin/python" ]]; then
  PY_BIN="$REPO_ROOT/.venv/bin/python"
elif [[ -x "$REPO_ROOT/.venv/Scripts/python.exe" ]]; then
  PY_BIN="$REPO_ROOT/.venv/Scripts/python.exe"
else
  for cand in python3.12 python3.13 python3.11 python3 python; do
    if command -v "$cand" >/dev/null 2>&1 && is_valid_python "$cand"; then
      PY_BIN="$cand"
      break
    fi
  done
fi

if [[ -z "$PY_BIN" ]]; then
  echo '{"permissionDecision":"ask","permissionDecisionReason":"Python >= 3.11 not found for hook","hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"Python >= 3.11 not found for hook"}}'
  exit 0
fi

PY_CODE="$(cat <<'PYEOF'
import json
import os
import re
import sys
from datetime import datetime
from pathlib import Path

repo_root = Path(sys.argv[1]).resolve()
raw = sys.stdin.read()

def emit(decision: str, reason: str, tool_name: str = "unparsed") -> None:
    try:
        log_file = repo_root / ".github/hooks/audit.log"
        log_file.parent.mkdir(parents=True, exist_ok=True)
        if log_file.is_file() and log_file.stat().st_size > 262144:
            raw_tail = log_file.read_bytes()[-131072:]
            nl = raw_tail.find(b"\n")
            kept = raw_tail[nl + 1 :] if nl != -1 else raw_tail
            log_file.write_bytes(kept)
        ts = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
        with log_file.open("a", encoding="utf-8") as fh:
            fh.write(f"{ts} | {decision} | {tool_name} | {reason}\n")
    except Exception:
        pass
    if decision == "defer":
        sys.stdout.write("{}")
        return
    sys.stdout.write(json.dumps({
        "permissionDecision": decision,
        "permissionDecisionReason": reason,
        "hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": decision,
            "permissionDecisionReason": reason,
        },
    }))

try:
    payload = json.loads(raw) if raw.strip() else {}
    tool_name = str(payload.get("tool_name") or payload.get("toolName") or "")
    tool_input = payload.get("tool_input") if payload.get("tool_input") is not None else payload.get("toolArgs")
    if isinstance(tool_input, str):
        try:
            tool_input = json.loads(tool_input)
        except Exception:
            tool_input = {}
    if not isinstance(tool_input, dict):
        tool_input = {}

    cwd = Path(payload.get("cwd") or repo_root).resolve()
    caller = str(
        payload.get("agent")
        or payload.get("agentName")
        or payload.get("agent_name")
        or payload.get("subagent_type")
        or payload.get("subagentType")
        or ""
    ).strip()
    norm = re.sub(r"[/-]", "_", tool_name.lower())

    def get_path(obj: dict) -> str:
        for k in ("filePath", "file_path", "path", "target_file", "uri"):
            val = obj.get(k)
            if val:
                return str(val)
        return ""

    def rel_unix(fp: str) -> str:
        p = Path(os.path.expandvars(fp))
        if not p.is_absolute():
            p = cwd / p
        rp = p.resolve()
        try:
            return rp.relative_to(cwd).as_posix()
        except ValueError:
            return rp.as_posix()

    def inside_ws(fp: str) -> bool:
        p = Path(os.path.expandvars(fp))
        if not p.is_absolute():
            p = cwd / p
        rp = p.resolve()
        return rp == cwd or rp.is_relative_to(cwd)

    def is_zone1(fp: str) -> bool:
        r = rel_unix(fp).lower()
        if r in {
            "src/research_arch/governance_gate.py",
            "src/research_arch/_eval_worker.py",
            "src/research_arch/_eval_worker_core.py",
            "src/research_arch/adapters/adapter_base.py",
            "src/research_arch/scheduler/compute_gate.py",
            "research/pipeline_lock.json",
            "research/dataset_manifest.json",
            "research/project.json",
            "research/evaluation_budget_ledger.json",
            "docs/scientific_contract.md",
        }:
            return True
        return bool(re.match(r"^src/[^/]+/adapters/", r) or re.match(r"^src/[^/]+/methods/baseline_[^/]+/", r))

    read_only = {
        "read_file", "grep_search", "file_search", "list_dir", "semantic_search", "get_errors",
        "vscode_listcodeusages", "manage_todo_list", "memory", "tool_search", "view_image",
        "view", "read", "grep", "glob", "update_todo", "todowrite", "ask_user", "askuserquestion",
        "tool_search_tool", "sql", "report_intent", "skill", "read_agent", "list_agents",
        "search_codebase", "search_filesearch", "search_textsearch", "search_listdirectory", "search_usages",
        "read_readfile", "readfile", "vscode_getprojectsetupinfo", "vscode_askquestions", "askquestions", "todo",
    }
    if norm in read_only:
        rp = get_path(tool_input)
        if rp:
            ru = rel_unix(rp)
            rp_exp = Path(os.path.expandvars(rp)).expanduser()
            rp_abs = (rp_exp if rp_exp.is_absolute() else (cwd / rp_exp)).resolve()
            resolved_low = rp_abs.as_posix().lower()
            vault_env = str(os.environ.get("RESEARCH_ARCH_VAULT_ROOT") or "").strip()
            in_env_vault = False
            if vault_env:
                vp = Path(os.path.expandvars(vault_env)).expanduser().resolve()
                in_env_vault = rp_abs == vp or rp_abs.is_relative_to(vp)
            if in_env_vault or ".research_arch/vaults" in resolved_low or re.match(
                r"^(\.venv/|vendor/|research/current/index\.json$|research/browser/)",
                ru,
                re.I,
            ):
                emit(
                    "deny",
                    "Vault/binary/token guard: do not read .venv/, vendor/, vaults, research/browser/, or raw index.json; use `catalog intake --json`, `status --json`, or `leaderboard --json`.",
                    tool_name,
                )
                sys.exit(0)
            if re.match(r"^@?outside[-_]?the[-_]?box[-_]?thinker$", caller, re.I) and re.match(
                r"^(src/[^/]+/methods/|research/current/|research/assumptions\.json$|research/dialectics_and_governance\.json$|research/evaluation_budget_ledger\.json$|research/dataset_manifest\.json$|Ideas\.md$|Plan\.md$)",
                ru,
                re.I,
            ):
                emit("deny", "Blind isolation contract: outside-the-box-thinker may read ONLY 'vision-brief'.", tool_name)
                sys.exit(0)
            if re.match(r"^@?concept[-_]?explainer$", caller, re.I) and re.match(
                r"^(research/evaluation_budget_ledger\.json$|research/current/index\.json$|research/current/brief\.md$|Ideas\.md$|src/[^/]+/methods/)",
                ru,
                re.I,
            ):
                emit("deny", "Scoped isolation contract: concept-explainer may read ONLY 'explain-brief <METHOD_ID>'.", tool_name)
                sys.exit(0)
        emit("allow", "Read-only tool", tool_name)
        sys.exit(0)

    edit_tools = {
        "edit_createfile", "edit_editfiles", "edit_createdirectory",
        "createfile", "editfiles", "createdirectory",
        "create_file", "replace_string_in_file", "multi_replace_string_in_file", "edit_notebook_file",
        "create", "edit", "write", "str_replace_editor",
    }
    if norm in edit_tools:
        batch = []
        if isinstance(tool_input.get("files"), list):
            for item in tool_input["files"]:
                batch.append(get_path(item) if isinstance(item, dict) else item)
        if isinstance(tool_input.get("replacements"), list):
            for item in tool_input["replacements"]:
                if isinstance(item, dict):
                    batch.append(get_path(item))
        if batch:
            for f in batch:
                f_str = str(f) if f else ""
                if not f_str or not inside_ws(f_str):
                    emit("deny", f"Path outside workspace or missing: {f}", tool_name)
                    sys.exit(0)
                if is_zone1(f_str):
                    emit("ask", f"Zone 1 frozen yardstick file edit requires explicit user approval: {f_str}", tool_name)
                    sys.exit(0)
            emit("allow", "Edit tool within workspace (Zone 2/3)", tool_name)
            sys.exit(0)

        fp = get_path(tool_input)
        if not fp:
            emit("ask", "Edit tool with no determinable file path", tool_name)
            sys.exit(0)
        if not inside_ws(fp):
            emit("deny", f"Path outside workspace: {fp}", tool_name)
            sys.exit(0)
        if is_zone1(fp):
            emit("ask", f"Zone 1 frozen yardstick file edit requires explicit user approval: {fp}", tool_name)
            sys.exit(0)
        emit("allow", "Edit tool within workspace", tool_name)
        sys.exit(0)

    terminal_tools = {
        "execute_runinterminal", "execute_getterminaloutput", "execute_awaitterminal", "execute_killterminal",
        "runinterminal", "getterminaloutput", "awaitterminal", "killterminal",
        "run_in_terminal", "get_terminal_output", "send_to_terminal", "kill_terminal", "powershell", "bash",
    }
    if norm in terminal_tools:
        emit("defer", "Terminal tool - deferred to host terminal rules", tool_name)
        sys.exit(0)

    if norm in {"agent", "task", "runsubagent", "execution_subagent", "write_agent"}:
        emit("allow", "Sub-agent invocation", tool_name)
        sys.exit(0)

    emit("ask", "Tool requires user confirmation", tool_name)
except Exception as exc:
    emit("ask", f"Hook error - requesting user approval: {exc}")
PYEOF
)"

exec "$PY_BIN" -c "$PY_CODE" "$PY_ROOT"
