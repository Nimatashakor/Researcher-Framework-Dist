#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../../.." && pwd)"
PY_INPUT="$(cat)"

PY_BIN=""
if [[ -n "${PYTHON_BIN:-}" ]]; then
  PY_BIN="$PYTHON_BIN"
elif [[ -x "$REPO_ROOT/.venv/bin/python" ]]; then
  PY_BIN="$REPO_ROOT/.venv/bin/python"
elif [[ -x "$REPO_ROOT/.venv/Scripts/python.exe" ]]; then
  PY_BIN="$REPO_ROOT/.venv/Scripts/python.exe"
else
  for cand in python3.12 python3.13 python3.11 python3 python; do
    if command -v "$cand" >/dev/null 2>&1; then
      PY_BIN="$cand"
      break
    fi
  done
fi

if [[ -n "$PY_BIN" ]]; then
  if [[ -d "$REPO_ROOT/src" ]]; then
    PYTHONPATH="$REPO_ROOT/src${PYTHONPATH:+:$PYTHONPATH}"
    export PYTHONPATH
  fi
  if OUT="$(printf '%s' "$PY_INPUT" | "$PY_BIN" -c 'from research_arch.catalog.hook_guard import main; raise SystemExit(main())' 2>/dev/null)" && [[ "$OUT" == \{* ]]; then
    printf '%s' "$OUT"
    exit 0
  fi
fi

# Lightweight pre-bootstrap JSON fallback before .venv is created
echo '{"permissionDecision":"ask","permissionDecisionReason":"Hook fallback before .venv bootstrap","hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"Hook fallback before .venv bootstrap"}}'
exit 0
