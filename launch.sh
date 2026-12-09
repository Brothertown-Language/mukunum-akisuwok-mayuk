#!/bin/bash
# launch.sh — co-process launcher for the vendored Godot environment.
# Starts the Godot editor against the game project, then OpenCode; traps
# EXIT/INT/TERM to terminate its own engine PID, so stop-start cycles never
# orphan an engine serving the godot_mcp MCP plugin. Spec: issue #9.
# Launcher-defect amendments (session 2026-12-03, developer directive):
#   --editor-only | --no-opencode   start the editor only; never launch a
#                                   nested OpenCode TUI (agent-session use).
#                                   Idempotent start: an editor already
#                                   running for this project is adopted, not
#                                   duplicated. The MCP service port
#                                   (loopback :9080, per the engine
#                                   directory doc) is health-checked and
#                                   reported, never assumed.
# Any other argument is forwarded to `opencode` in the default flow.
#
# Xvfb default (#43 R-13, developer directive 2026-12-07): the editor starts
# under an Xvfb virtual display by default (agent sessions need a headless-
# class display, not the desktop's); opts into the caller's live display with
# LAUNCH_DISPLAY=live. The MCP port health-check and reporting are unchanged.
#
# Session fence (#56): the bundled OpenCode launch is suppressed when the
# launcher's own environment carries the platform's OpenCode session markers
# (OPENCODE_SESSION_ID primary, OPENCODE=1 fallback) — a launcher run from
# inside an agent session must not nest an OpenCode client under itself (the
# 2026-12-08 observed defect: a bare in-session run stood up an opencode
# serve tree that outlived the editor it served). Outside a session — neither
# marker present — the bundled launch proceeds exactly as delivered: the #9
# standalone boot (engine rig plus the OpenCode client). No launcher-facing
# knobs or flags are introduced; the flags loop above is unchanged. The
# launcher's cleanup scope (the engine PID, the trap) is unchanged: the
# suppressed client spawn is the failure class removed at its source.
set -u

# The fence, evaluated by both bundled-launch decision points (the adoption
# path below and the end-of-script path): returns 0 when the launch is
# fenced (it has printed the reason), 1 when the bundled launch proceeds.
opencode_fenced() {
	if [ -n "${OPENCODE_SESSION_ID:-}" ]; then
		echo "OpenCode launch fenced: OPENCODE_SESSION_ID is present (already inside an OpenCode session); the client launch is suppressed." >&2
		if [ "${#FORWARD_ARGS[@]}" -gt 0 ]; then
			echo "Forwarded arguments are unusable without the client: ${FORWARD_ARGS[*]}" >&2
		fi
		return 0
	fi
	if [ "${OPENCODE:-}" = "1" ]; then
		echo "OpenCode launch fenced: OPENCODE=1 is present (already inside an OpenCode session); the client launch is suppressed." >&2
		if [ "${#FORWARD_ARGS[@]}" -gt 0 ]; then
			echo "Forwarded arguments are unusable without the client: ${FORWARD_ARGS[*]}" >&2
		fi
		return 0
	fi
	return 1
}

EDITOR_ONLY=0
FORWARD_ARGS=()
for arg in "$@"; do
	case "$arg" in
	--editor-only | --no-opencode) EDITOR_ONLY=1 ;;
	*) FORWARD_ARGS+=("$arg") ;;
	esac
done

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
	local child
	if [ -n "$was_set" ] && kill -0 "$was_set" 2>/dev/null; then
		# the wrapper-reach correction (#56, 2026-12-08 discovery): the
		# xvfb-run wrapper does not forward TERM to its children — the
		# engine and its Xvfb server are terminated directly (the wrapper's
		# own child set, captured while alive) before the wrapper is
		# killed. Client-kill machinery stays out: this set is the
		# wrapper's children only, never a launched client.
		for child in $(pgrep -P "$was_set"); do
			kill "$child" 2>/dev/null
		done
		kill "$was_set" 2>/dev/null
		wait "$was_set" 2>/dev/null
	fi
}
trap cleanup EXIT INT TERM

RUNNING_PID="$(pgrep -f -- "--path $PROJECT_DIR" | head -1)"
if [ -n "$RUNNING_PID" ]; then
	echo "Godot editor already running for this project (pid $RUNNING_PID); not starting a second engine."
	if [ "$EDITOR_ONLY" -eq 0 ]; then
		if opencode_fenced; then
			exit 0
		fi
		opencode "${FORWARD_ARGS[@]}"
	fi
	exit 0
fi

DISPLAY_MODE="${LAUNCH_DISPLAY:-xvfb}"
if [ "$DISPLAY_MODE" = "xvfb" ]; then
	XVFB_RES="${XVFB_RES:-3840x2160}"
	XVFB_CMD=(xvfb-run -a --server-args="-screen 0 ${XVFB_RES}x24")
	# the display-check discipline: every engine session verifies at the three
	# SOP sizes (4K / 1080p / 720p) — drive extra sizes with XVFB_RES
	if ! command -v xvfb-run >/dev/null 2>&1; then
		echo "Error: LAUNCH_DISPLAY defaults to xvfb but xvfb-run is not installed." >&2
		echo "Install xvfb, or start the live display explicitly with LAUNCH_DISPLAY=live." >&2
		exit 1
	fi
else
	XVFB_CMD=()
fi

echo "Starting Godot editor (display: $DISPLAY_MODE)..."
# `-e` (--editor) is required for the editor to load project plugins — without
# it the godot_mcp plugin never activates (witnessed 2026-12-03: `--path` alone
# opens an engine session whose plugins don't load and :9080 never binds).
# `-- --mcp-server` (user args after the `--`) forces the godot_mcp plugin's
# server mode regardless of the persisted auto_start preference (this
# project's persisted mcp_settings.cfg carries auto_start=false) — the
# gdmcp-primary route (docs/godotengine-directory.md) then answers on :9080
# with no manual Start-button step.
"${XVFB_CMD[@]}" "$GODOT_BIN" -e --path "$PROJECT_DIR" -- --mcp-server &
GODOT_PID=$!

# editor health wait + MCP service check (loopback :9080 per the engine
# directory doc); a slow import boot is normal, so give it a 45s window
MCP_URL="http://127.0.0.1:9080"
mcp_up=0
for _i in $(seq 1 45); do
	if ! kill -0 "$GODOT_PID" 2>/dev/null; then
		echo "Error: Godot failed to start. Exiting." >&2
		exit 1
	fi
	if curl -s -o /dev/null --max-time 1 "$MCP_URL"; then
		mcp_up=1
		break
	fi
	sleep 1
done
if [ "$mcp_up" -eq 1 ]; then
	echo "Godot MCP service reachable at $MCP_URL (editor pid $GODOT_PID)."
else
	echo "Warning: Godot MCP service not reachable at $MCP_URL (editor pid $GODOT_PID); the godot_mcp plugin may still be booting or is not auto_start-enabled. gdmcp CLI calls will fail until it answers." >&2
fi

if [ "$EDITOR_ONLY" -eq 1 ]; then
	echo "Editor-only mode: OpenCode launch skipped (--editor-only). Ctrl-C to stop the editor."
	wait "$GODOT_PID"
	exit $?
fi

echo "Godot MCP server running (PID $GODOT_PID)."
if opencode_fenced; then
	# The fenced run holds the same engine-lifetime line the editor-only mode
	# holds (the launcher stays up serving the engine; Ctrl-C/SIGTERM is the
	# teardown): the rig proceeds, the client does not spawn.
	wait "$GODOT_PID"
	exit $?
fi
echo "Starting OpenCode..."
opencode "${FORWARD_ARGS[@]}"
