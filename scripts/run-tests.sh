#!/bin/bash
# scripts/run-tests.sh — headless gdUnit4 runner entry (issue #3, R-2).
# Drives the vendored 4.7-stable Godot binary through the vendored gdUnit4
# addon's runtest.sh against the project's test suite. Exit code: 0 = all
# pass, nonzero = any failure. Reports land under
# mukunum-akisuwok-mayuk/reports/report_N/ (results.xml + HTML).
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GODOT_BIN="${SCRIPT_DIR}/../.godotengine/Godot_v4.7-stable_linux.x86_64"
PROJECT_DIR="${SCRIPT_DIR}/../mukunum-akisuwok-mayuk"

if [ ! -x "$GODOT_BIN" ]; then
  echo "Error: Godot binary not found at '$GODOT_BIN'. Run scripts/provision-godot.sh first." >&2
  exit 1
fi
if [ ! -d "$PROJECT_DIR" ]; then
  echo "Error: game project not found at '$PROJECT_DIR'. Provision it first (issue #4)." >&2
  exit 1
fi

cd "$PROJECT_DIR"
# Build/refresh the Godot import cache first: the vendored addon's class_name
# globals are unresolvable to the engine until the first import pass registers
# them (.godot/global_script_class_cache.cfg).
"$GODOT_BIN" --headless --import --path . > /dev/null 2>&1
import_status=$?
if [ "$import_status" -ne 0 ]; then
  echo "Error: headless import pass failed with exit $import_status." >&2
  exit "$import_status"
fi
"$PROJECT_DIR/addons/gdUnit4/runtest.sh" \
  --godot_binary "$GODOT_BIN" \
  --headless --ignoreHeadlessMode -c \
  -a "res://test"
exit_code=$?
echo "Run tests ends with $exit_code"
exit "$exit_code"
