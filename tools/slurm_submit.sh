#!/usr/bin/env bash
set -euo pipefail

# Generalized Slurm Submission Launcher for ResearcherArchitecture
# Supports greenfield method steps and async --execute-ticket external evaluation jobs.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ "$(basename "$SCRIPT_DIR")" == "tools" ]]; then
  DEFAULT_PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
elif [[ "$(basename "$SCRIPT_DIR")" == "scheduler" ]]; then
  DEFAULT_PROJECT_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
else
  DEFAULT_PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
fi
PROJECT_ROOT="${PROJECT_ROOT:-$DEFAULT_PROJECT_ROOT}"
CONFIG_FILE="${CONFIG_FILE:-$PROJECT_ROOT/configs/compute_profiles/hpc_slurm_cpu_sharded.env}"
DRY_RUN=0
NO_REBUILD=0
STRICT_SEALED_GATE=${STRICT_SEALED_GATE:-0}
METHOD_ID="BASELINE-1"
CLI_METHOD_SET=0
TICKET_PATH=""

while (($#)); do
  case "$1" in
    --config)
      if (($# < 2)); then echo "Missing value for --config" >&2; exit 2; fi
      CONFIG_FILE="$2"; shift 2 ;;
    --method)
      if (($# < 2)); then echo "Missing value for --method" >&2; exit 2; fi
      METHOD_ID="$2"; CLI_METHOD_SET=1; shift 2 ;;
    --execute-ticket)
      if (($# < 2)); then echo "Missing value for --execute-ticket" >&2; exit 2; fi
      TICKET_PATH="$2"; shift 2 ;;
    --no-rebuild) NO_REBUILD=1; shift ;;
    --strict-sealed-gate) STRICT_SEALED_GATE=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    *) echo "Unknown arg: $1" >&2; exit 2 ;;
  esac
done

if [[ "$DRY_RUN" == "0" && "$CLI_METHOD_SET" == "0" && -z "$TICKET_PATH" ]]; then
  echo "Error: --method <METHOD_ID> or --execute-ticket <TICKET> is required for Slurm submission." >&2
  exit 2
fi

SAVED_PROJECT_ROOT="$PROJECT_ROOT"
if [[ -f "$CONFIG_FILE" ]]; then
  set -a
  # shellcheck disable=SC1090
  source "$CONFIG_FILE"
  set +a
fi

if [[ "$PROJECT_ROOT" == "." || -z "${PROJECT_ROOT:-}" ]]; then
  PROJECT_ROOT="$SAVED_PROJECT_ROOT"
fi

TARGET_ROOT="${REMOTE_PROJECT_ROOT:-$PROJECT_ROOT}"
LOG_DIR="${LOG_DIR:-$TARGET_ROOT/outputs/slurm}"
if [[ -z "${HPC_HOST:-}" && "$DRY_RUN" == "0" ]]; then
  mkdir -p "$LOG_DIR" 2>/dev/null || true
fi

if [[ -n "$TICKET_PATH" ]]; then
  JOB_NAME="research_ticket"
elif [[ "$CLI_METHOD_SET" == "1" ]]; then
  JOB_NAME="research_${METHOD_ID}"
else
  JOB_NAME="${JOB_NAME:-research_${METHOD_ID}}"
fi

PARTITION="${COMPUTE_PARTITION:-${PARTITION:-}}"
CPUS="${CPUS:-1}"
MEM="${MEM:-1G}"
TIME="${TIME:-01:00:00}"
VENV_DIR="${VENV_DIR:-${TARGET_ROOT}/.venv}"
if [[ -z "${PYTHON_BIN:-}" || "${PYTHON_BIN}" == "python3" ]]; then
  if [[ -x "${VENV_DIR}/bin/python" ]]; then
    PYTHON_BIN="${VENV_DIR}/bin/python"
  else
    PYTHON_BIN="${PYTHON_BIN:-python3}"
  fi
fi
OMP_NUM_THREADS="${OMP_NUM_THREADS:-1}"

EVAL_CMD="\"${SLURM_PY:-$PYTHON_BIN}\" -m research_arch.cli step \"${METHOD_ID}\" --root \"${TARGET_ROOT}\""
if [[ -n "$TICKET_PATH" ]]; then
  EVAL_CMD="\"${SLURM_PY:-$PYTHON_BIN}\" -m research_arch.cli step --execute-ticket \"${TICKET_PATH}\" --root \"${TARGET_ROOT}\""
elif [[ "$NO_REBUILD" == "1" ]]; then
  EVAL_CMD="\"${SLURM_PY:-$PYTHON_BIN}\" -m research_arch.cli evaluate \"${METHOD_ID}\" --root \"${TARGET_ROOT}\" --no-rebuild"
fi
if [[ -z "$TICKET_PATH" && "$STRICT_SEALED_GATE" == "1" ]]; then
  EVAL_CMD="${EVAL_CMD} --strict-sealed-gate"
fi

SBATCH_LINES=("#SBATCH -J ${JOB_NAME}" "#SBATCH --cpus-per-task=${CPUS}" "#SBATCH --mem=${MEM}" "#SBATCH --time=${TIME}")
[[ -n "${PARTITION:-}" ]] && SBATCH_LINES+=("#SBATCH -p ${PARTITION}")
[[ -n "${GRES:-}" ]] && SBATCH_LINES+=("#SBATCH --gres=${GRES}")
[[ -n "${ACCOUNT:-}" ]] && SBATCH_LINES+=("#SBATCH --account=${ACCOUNT}")
[[ -n "${QOS:-}" ]] && SBATCH_LINES+=("#SBATCH --qos=${QOS}")
SBATCH_LINES+=("#SBATCH -o \"${LOG_DIR}/%x-%j.out\"" "#SBATCH -e \"${LOG_DIR}/%x-%j.err\"")

ENV_SETUP_LINES=()
if [[ -n "${MODULE_LOAD:-}" ]]; then
  ENV_SETUP_LINES+=("module load ${MODULE_LOAD}")
fi
if [[ "${USE_SINGULARITY:-0}" != "1" && -n "${VENV_DIR:-}" ]]; then
  ENV_SETUP_LINES+=("if [[ -d \"${VENV_DIR}\" ]]; then source \"${VENV_DIR}/bin/activate\"; fi")
fi

EXEC_PREFIX=""
SLURM_PY="${PYTHON_BIN}"
if [[ "${USE_SINGULARITY:-0}" == "1" && -n "${SINGULARITY_IMAGE:-}" ]]; then
  EXEC_PREFIX="singularity exec --nv \"${SINGULARITY_IMAGE}\" "
  SLURM_PY="${CONTAINER_PYTHON:-python3}"
fi

ENV_SETUP_BLOCK=""
if ((${#ENV_SETUP_LINES[@]})); then
  ENV_SETUP_BLOCK="$(printf '%s\n' "${ENV_SETUP_LINES[@]}")"
fi

read -r -d '' JOB_SCRIPT <<EOF || true
#!/usr/bin/env bash
$(printf '%s\n' "${SBATCH_LINES[@]}")

set -euo pipefail
mkdir -p "${LOG_DIR}"
cd "${TARGET_ROOT}"
export OMP_NUM_THREADS="${OMP_NUM_THREADS}"
if [[ -d "${TARGET_ROOT}/src" ]]; then
  export PYTHONPATH="${TARGET_ROOT}/src\${PYTHONPATH:+:\$PYTHONPATH}"
fi
${ENV_SETUP_BLOCK}
echo "[Research Arch] Dispatching evaluation via unified research_arch.cli..."
${EXEC_PREFIX}${EVAL_CMD}
EOF

if [[ "$DRY_RUN" == "1" ]]; then
  printf '%s\n' "$JOB_SCRIPT"
  exit 0
fi

if [[ -n "${HPC_HOST:-}" ]]; then
  REMOTE_LOG_Q="$(printf '%q' "$LOG_DIR")"
  # shellcheck disable=SC2086
  ssh ${SSH_OPTS:-} "${HPC_USER}@${HPC_HOST}" "mkdir -p ${REMOTE_LOG_Q} && sbatch --parsable" <<<"$JOB_SCRIPT"
else
  sbatch --parsable <<<"$JOB_SCRIPT"
fi
