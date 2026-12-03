#!/bin/bash
# launch.sh — co-process launcher for the vendored Godot environment.
# Starts the Godot editor against the game project, then OpenCode; traps
# EXIT/INT/TERM to terminate its own engine PID, so stop-start cycles never
# orphan an engine serving the godot_mcp MCP plugin. Spec: issue #9.
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$SCRIPT_DIR/mukunum-akisuwok-mayuk"
GODOT_BIN="$SCRIPT_DIR/.godotengine/Godot_v4.7-stable_linux.x86_64"

if [ ! -d "$PROJECT_DIR" ]; then
  echo "Error: game project not found at '$PROJECT_DIR' (issue #4's baseline). Provision it first." >&2
  exit 1
fi
if [ ! -x "$GODOT_BIN" ]; then
  echo "Error: Godot binary not found at '$GODOT_BIN'. Run scripts/provision-godot.sh first." >&2
  exit 1
fi

GODOT_PID=""
cleanup() {
  local was_set="${GODOT_PID}"
  if [ -n "$was_set" ] && kill -0 "$was_set" 2>/dev/null; then
    kill "$was_set" 2>/dev/null
    wait "$was_set" 2>/dev/null
  fi
}
trap cleanup EXIT INT TERM

echo "Starting Godot editor..."
"$GODOT_BIN" --path "$PROJECT_DIR" &
GODOT_PID=$!

sleep 5

if ! kill -0 "$GODOT_PID" 2>/dev/null; then
  echo "Error: Godot failed to start. Exiting." >&2
  exit 1
fi

echo "Godot MCP server running (PID $GODOT_PID). Starting OpenCode..."
opencode "$@"
