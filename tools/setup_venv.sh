#!/usr/bin/env bash
set -euo pipefail

# Offline-first .venv setup for compiled ResearcherArchitecture Release workspace.
# Installs the compiled native `research-arch` wheel from vendor/wheels/ (zero network needed)
# and registers `<repo>/src` via `workspace_domain.pth` so user domain packages import cleanly.

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_ROOT"

PYTHON_BIN="${PYTHON_BIN:-}"
RECREATE=0
SYSTEM_SITE=0
WHEELHOUSE="${REPO_ROOT}/vendor/wheels"
INCLUDE_SCIENTIFIC=0
INCLUDE_DEV=0
VERIFY=0

while (($#)); do
  case "$1" in
    --python) PYTHON_BIN="$2"; shift 2 ;;
    --recreate) RECREATE=1; shift ;;
    --system-site-packages) SYSTEM_SITE=1; shift ;;
    --wheelhouse) WHEELHOUSE="$2"; shift 2 ;;
    --scientific) INCLUDE_SCIENTIFIC=1; shift ;;
    --dev) INCLUDE_DEV=1; shift ;;
    --verify) VERIFY=1; shift ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done

resolve_python() {
  if [[ -n "$PYTHON_BIN" ]]; then
    if "$PYTHON_BIN" -c "import sys; raise SystemExit(0 if sys.version_info >= (3, 11) else 1)" >/dev/null 2>&1; then
      echo "$PYTHON_BIN"
      return 0
    fi
    echo "Requested Python '$PYTHON_BIN' is missing or < 3.11." >&2
    return 1
  fi
  for cand in python3.12 python3.13 python3.11 python3 python; do
    if command -v "$cand" >/dev/null 2>&1; then
      if "$cand" -c "import sys; raise SystemExit(0 if sys.version_info >= (3, 11) else 1)" >/dev/null 2>&1; then
        echo "$cand"
        return 0
      fi
    fi
  done
  echo "No Python >= 3.11 interpreter found." >&2
  return 1
}

print_wheelhouse_hint() {
  echo "Offline wheel install failed from '$WHEELHOUSE' on $(uname -s)/$(uname -m)." >&2
  echo "Available wheel(s) in '$WHEELHOUSE':" >&2
  ls -1 "$WHEELHOUSE"/*.whl 2>/dev/null || echo "  (none)" >&2
  echo "Build a matching POSIX wheel from Researcher-Framework-Dev via 'python3 tools/build_cython_wheels.py --out-dir dist/wheels' and copy it into '$WHEELHOUSE'." >&2
}

VENV_DIR="$REPO_ROOT/.venv"
if [[ "$RECREATE" == "1" && -d "$VENV_DIR" ]]; then
  rm -rf "$VENV_DIR"
fi

# Windows venvs (Git Bash / MSYS / Cygwin) use Scripts/python.exe; POSIX venvs use bin/python.
venv_python() {
  if [[ -x "$VENV_DIR/Scripts/python.exe" ]]; then
    echo "$VENV_DIR/Scripts/python.exe"
  else
    echo "$VENV_DIR/bin/python"
  fi
}

# Windows Python cannot resolve MSYS-style /c/... paths written into files; convert when cygpath exists.
native_path() {
  if command -v cygpath >/dev/null 2>&1; then
    cygpath -w "$1"
  else
    printf '%s\n' "$1"
  fi
}

if [[ ! -x "$(venv_python)" ]]; then
  BASE_PY="$(resolve_python)"
  VENV_ARGS=("$VENV_DIR")
  [[ "$SYSTEM_SITE" == "1" ]] && VENV_ARGS+=("--system-site-packages")
  "$BASE_PY" -m venv "${VENV_ARGS[@]}"
fi

VENV_PY="$(venv_python)"

if compgen -G "$WHEELHOUSE/research_arch-*.whl" >/dev/null 2>&1; then
  if ! "$VENV_PY" -m pip install --no-index --find-links "$WHEELHOUSE" --force-reinstall research-arch; then
    print_wheelhouse_hint
    exit 1
  fi
elif compgen -G "$WHEELHOUSE/*.whl" >/dev/null 2>&1; then
  if ! "$VENV_PY" -m pip install --no-index --find-links "$WHEELHOUSE" --force-reinstall research-arch; then
    print_wheelhouse_hint
    exit 1
  fi
else
  echo "No local wheel found in '$WHEELHOUSE'; attempting online install of research-arch..." >&2
  "$VENV_PY" -m pip install research-arch
fi

if [[ "$INCLUDE_SCIENTIFIC" == "1" ]]; then
  "$VENV_PY" -m pip install "numpy>=1.26,<3" "scipy>=1.14,<2" "pandas>=2.2,<3"
fi
if [[ "$INCLUDE_DEV" == "1" ]]; then
  "$VENV_PY" -m pip install "pytest>=8.0"
fi

# `tr -d '\r'`: python.exe prints CRLF, and $(...) only strips the LF.
site_dir="$("$VENV_PY" -c "import site; print(next((p for p in site.getsitepackages() if 'site-packages' in p), ''))" | tr -d '\r')"
if [[ -z "$site_dir" ]]; then
  echo "Could not locate site-packages inside .venv." >&2
  exit 1
fi
printf '%s\n' "$(native_path "$REPO_ROOT/src")" >"$site_dir/workspace_domain.pth"

if [[ "$VERIFY" == "1" ]]; then
  "$VENV_PY" -c "import research_arch; from research_arch import cli, governance_gate, metrics_ref; print('BINARY IMPORTS OK:', getattr(governance_gate, '__file__', 'native'))"
  "$VENV_PY" -m research_arch.cli --root "$REPO_ROOT" intake --json
fi
