#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

: "${CAPTURE_URL:?Set CAPTURE_URL to the preview URL}" 
: "${CAPTURE_DIR:?Set CAPTURE_DIR to an output directory outside the project}" 
: "${RUNTIME_DIR:?RUNTIME_DIR must point to the runtime directory}" 

run_timed() { /usr/bin/time -p "$@"; }
run_timed mkdir -p "$CAPTURE_DIR"

# Delegate browser launch, desktop/mobile capture, rendering waits, and cleanup to the runtime.
# The runtime also maps browser/navigation infrastructure failures to exit 75.
set +e
run_timed node "$RUNTIME_DIR/scripts/default-capture.mjs"
status=$?
set -e

if [[ $status -ne 0 ]]; then
  echo "Capture failed with exit code $status" >&2
fi
exit "$status"
