#!/usr/bin/env bash
set -euo pipefail

# Offline-first auto-bootstrapping POSIX launcher for ResearcherArchitecture CLI.
# All bootstrap logs go strictly to stderr so `--json | jq` pipelines stay pure.

catalog_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
py_root="$catalog_root"
py_src="$catalog_root/src"
path_sep=":"
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    if command -v cygpath >/dev/null 2>&1; then
      py_root="$(cygpath -w "$catalog_root")"
      py_src="$(cygpath -w "$catalog_root/src")"
    else
      py_root="$(cd -- "$catalog_root" && pwd -W)"
      py_src="$(cd -- "$catalog_root/src" && pwd -W)"
    fi
    path_sep=";"
    ;;
esac

export PYTHONUTF8=1
export PYTHONPATH="${py_src}${PYTHONPATH:+${path_sep}${PYTHONPATH}}"

is_ready_python() {
  local candidate="$1"
  "$candidate" -c "import sys, research_arch; raise SystemExit(0 if (sys.version_info >= (3, 11) and [int(x) for x in research_arch.__version__.split(chr(46))[:3]] >= [2, 7, 0]) else 1)" >/dev/null 2>&1
}

python_bin=""
if [[ -n "${PYTHON_BIN:-}" ]] && is_ready_python "$PYTHON_BIN"; then
  python_bin="$PYTHON_BIN"
elif [[ -x "$catalog_root/.venv/bin/python" ]] && is_ready_python "$catalog_root/.venv/bin/python"; then
  python_bin="$catalog_root/.venv/bin/python"
elif [[ -x "$catalog_root/.venv/Scripts/python.exe" ]] && is_ready_python "$catalog_root/.venv/Scripts/python.exe"; then
  python_bin="$catalog_root/.venv/Scripts/python.exe"
else
  echo "[research-arch] Bootstrapping local .venv from bundled wheels..." >&2
  bash "$catalog_root/tools/setup_venv.sh" >&2
  if [[ -x "$catalog_root/.venv/bin/python" ]] && is_ready_python "$catalog_root/.venv/bin/python"; then
    python_bin="$catalog_root/.venv/bin/python"
  elif [[ -x "$catalog_root/.venv/Scripts/python.exe" ]] && is_ready_python "$catalog_root/.venv/Scripts/python.exe"; then
    python_bin="$catalog_root/.venv/Scripts/python.exe"
  fi
fi

if [[ -z "$python_bin" ]]; then
  echo "Failed to locate or bootstrap Python >= 3.11 with research_arch. Run bash tools/setup_venv.sh --verify." >&2
  exit 1
fi

exec "$python_bin" -m research_arch.cli --root "$py_root" "$@"
