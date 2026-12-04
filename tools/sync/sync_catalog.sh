#!/usr/bin/env bash
set -euo pipefail

# Cross-Platform Laptop / Workstation Catalog Sync Script (Linux / macOS / WSL)
# Pulls the latest verified Research Atlas snapshot from a remote HPC or Workstation over SSH.

SSH_HOST="${1:-}"
REMOTE_ROOT="${2:-}"
RAW_DEST="${3:-$(pwd)/research/browser_synced}"
DEST_DIR="${RAW_DEST%/}"

if [[ -z "$SSH_HOST" || -z "$REMOTE_ROOT" || -z "$DEST_DIR" || "$DEST_DIR" == "." || "$DEST_DIR" == ".." || "$DEST_DIR" == "/" ]]; then
  echo "Usage: bash research/sync/sync_catalog.sh <ssh_host_alias> <remote_project_root> [local_dest_dir]" >&2
  exit 2
fi

PARENT_DIR="$(dirname -- "$DEST_DIR")"
BASE_NAME="$(basename -- "$DEST_DIR")"
mkdir -p "$PARENT_DIR"
STAGE_DIR="$(mktemp -d "${PARENT_DIR}/.${BASE_NAME}.stage.XXXXXX")"
trap 'rm -rf "$STAGE_DIR"' EXIT

scp -r -o ConnectTimeout=20 "${SSH_HOST}:${REMOTE_ROOT%/}/research/browser/." "$STAGE_DIR/"
if [[ ! -f "$STAGE_DIR/index.html" ]]; then
  echo "Error: Downloaded snapshot is missing index.html; keeping existing $DEST_DIR intact." >&2
  exit 1
fi

rm -rf "$DEST_DIR"
mv "$STAGE_DIR" "$DEST_DIR"
trap - EXIT
echo "Synced verified Research Atlas to: $DEST_DIR/index.html"
