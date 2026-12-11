#!/bin/bash
# scripts/run-tests.sh — headless gdUnit4 runner entry (issue #3, R-2).
# Drives the vendored 4.8-stable Godot binary through the vendored gdUnit4
# addon's runtest.sh against the project's test suite. Exit code: 0 = all
# pass, nonzero = any failure. Reports land under
# mukunum-akisuwok-mayuk/reports/report_N/ (results.xml + HTML).
#
# Import isolation (issue #36): the import pass and the suite run inside an
# isolated real-byte copy of the project tree — no Godot process this script
# starts ever touches the working tree's tracked content, so a live editor's
# buffers can never race a resave ("Files have been modified outside Godot"
# Overwrite drift). Report artifacts are copied back to the contract path.
#
# Default audio capture (issue #60): every suite run routes its played audio
# through a private, per-run null sink (PULSE_SINK in the gdUnit child's
# environment alone) and records it with pw-record (the pipewire-native
# capture — the pulse-protocol monitor records silence under pipewire-pulse)
# to a WAV delivered inside the run's copied-back report dir, for agent
# review. The capture is default-on: no flag and no environment variable is
# required of the caller, and a run never proceeds uncaptured — if the
# capture route cannot be established the runner fails loudly before the
# suite starts. The environment's default output is never touched and never
# receives test audio; each new run's start
# removes prior runs' per-run WAVs (the retention rule — at most one per-run
# WAV exists at rest). The suite-audio capture SOP (the repository-root
# AGENTS.md) documents the method this rig commits; its manual route remains
# for engine/launcher sessions, and runner runs route through the runner.
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GODOT_BIN="${SCRIPT_DIR}/../.godotengine/Godot_v4.8-stable_linux.x86_64"
PROJECT_DIR="${SCRIPT_DIR}/../mukunum-akisuwok-mayuk"

if [ ! -x "$GODOT_BIN" ]; then
  echo "Error: Godot binary not found at '$GODOT_BIN'. Run scripts/provision-godot.sh first." >&2
  exit 1
fi
if [ ! -d "$PROJECT_DIR" ]; then
  echo "Error: game project not found at '$PROJECT_DIR'. Provision it first (issue #4)." >&2
  exit 1
fi

# ---------------------------------------------------------------- audio rig
# Issue #60: the default capture route. Per-run uniquely named sink
# (gdunit_capture_<pid>): a stale module from a killed prior run is cleanable
# by name+pid-liveness without ever touching a live owner's module (a
# concurrent runner instance's route), and concurrent instances are
# collision-free.
SINK_NAME="gdunit_capture_$$"
MODULE_IDX=""
REC_PID=""
WAV="${TMPDIR:-/tmp}/maa-test-audio-capture.$$.wav"

for _tool in pactl pw-record pw-dump; do
  if ! command -v "$_tool" >/dev/null 2>&1; then
    echo "Error: the audio-capture rig is unavailable: '$_tool' not found on PATH — a run would proceed uncaptured; failing loudly before the suite starts (issue #60)." >&2
    exit 1
  fi
done

# Retention (issue #60): a new run's start removes the prior runs' per-run
# WAVs from the working tree's reports/ tree (the WAV set exists for the most
# recent run's immediate review; the reports' own artifacts are untouched).
if [ -d "$PROJECT_DIR/reports" ]; then
  find "$PROJECT_DIR/reports" -type f -name 'audio_capture.wav' -delete 2>/dev/null || true
fi

# Stale-module cleanup (own name class only, liveness-filtered): a module of
# the gdunit_capture_<pid> class whose namesake pid is dead is from a killed
# prior run of this runner — unload it; a live owner's module (a concurrent
# run) is never touched.
while read -r _mid _mname _margs; do
  [ "$_mname" = "module-null-sink" ] || continue
  case "$_margs" in
    *sink_name=gdunit_capture_*)
      _owner="${_margs##*sink_name=gdunit_capture_}"
      _owner="${_owner%% *}"
      case "$_owner" in
        (*[!0-9]*|'') continue ;;
      esac
      if ! kill -0 "$_owner" 2>/dev/null; then
        pactl unload-module "$_mid" >/dev/null 2>&1 || true
      fi
      ;;
  esac
done < <(pactl list short modules)

# The private sink. On load failure the run fails loudly (never uncaptured).
MODULE_IDX="$(pactl load-module module-null-sink sink_name="$SINK_NAME" sink_properties="device.description=gdunit-capture" 2>/dev/null)"
if [ -z "$MODULE_IDX" ]; then
  echo "Error: the audio-capture route failed to establish (the private sink '$SINK_NAME' could not be created) — failing loudly before the suite starts (issue #60)." >&2
  exit 1
fi

# The sink's graph node id (pipewire-native: the pulse-protocol monitor
# records silence under pipewire-pulse; pw-record targets the sink node).
NODE_ID="$(pw-dump 2>/dev/null | python3 -c '
import json, sys
try:
    dump = json.load(sys.stdin)
except Exception:
    sys.exit(0)
name = sys.argv[1]
for entry in dump:
    info = entry.get("info") or {}
    props = info.get("props") or entry.get("props") or {}
    if props.get("node.name") == name and "Audio/Sink" in str(props.get("media.class", "")):
        print(entry.get("id"))
        break
' "$SINK_NAME")"
if [ -z "$NODE_ID" ]; then
  echo "Error: the audio-capture route failed to establish (the sink's pw-dump node id did not resolve) — failing loudly before the suite starts (issue #60)." >&2
  pactl unload-module "$MODULE_IDX" >/dev/null 2>&1 || true
  exit 1
fi

# the WAV file grows as audio flows; the recording is the run's lifetime.
# The post-run stop is INT (pw-record finalizes the WAV; it ignores TERM),
# KILL as the backstop.
pw-record --target "$NODE_ID" "$WAV" >/dev/null 2>&1 &
REC_PID=$!
echo "audio-capture: sink '$SINK_NAME' (module $MODULE_IDX, node $NODE_ID) -> recording $WAV"
# ---------------------------------------------------------------------------

# Build the isolated workspace: a real (non-hardlink) copy — a hardlink copy
# would let the copy's resaves truncate files shared with the working tree —
# with the editor cache (.godot) and prior run output (reports) excluded, so
# every invocation imports fresh and stale report state cannot leak in.
STAGE_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/maa-test-stage.XXXXXX")"
STAGE_PROJECT="$STAGE_ROOT/project"
cp -a "$PROJECT_DIR" "$STAGE_PROJECT"
rm -rf "$STAGE_PROJECT/.godot" "$STAGE_PROJECT/reports"
cleanup() { rm -rf "$STAGE_ROOT"; }
# The rig's end-of-run lifecycle (issue #60) rides the same EXIT trap as the
# staging cleanup: the recorder is stopped and the private sink is unloaded
# on success and failure paths alike — no idle fixture survives the run.
exit_cleanup() {
  cleanup
  if [ -n "$REC_PID" ] && kill -0 "$REC_PID" 2>/dev/null; then
    # pw-record finalizes the WAV on SIGINT and ignores SIGTERM — the stop
    # is INT first (the file stays reviewable), KILL as the backstop.
    kill -INT "$REC_PID" 2>/dev/null
    if ! wait_for_recorder; then kill -9 "$REC_PID" 2>/dev/null; fi
    wait "$REC_PID" 2>/dev/null
  fi
  if [ -n "$MODULE_IDX" ]; then
    pactl unload-module "$MODULE_IDX" >/dev/null 2>&1 || true
  fi
}
# Bounded wait for the recorder's exit after INT (seconds, no hang).
wait_for_recorder() {
  for _i in 1 2 3 4 5 6 7 8 9 10; do
    kill -0 "$REC_PID" 2>/dev/null || return 0
    sleep 0.2
  done
  return 1
}
trap exit_cleanup EXIT

cd "$STAGE_PROJECT"
echo "test-runner: isolated copy at $STAGE_PROJECT"
# Build/refresh the import cache inside the copy: the vendored addon's
# class_name globals are unresolvable to the engine until the first import
# pass registers them (.godot/global_script_class_cache.cfg).
"$GODOT_BIN" --headless --import --path . > /dev/null 2>&1
import_status=$?
if [ "$import_status" -ne 0 ]; then
  echo "Error: headless import pass failed with exit $import_status." >&2
  exit "$import_status"
fi

# The suite run binds a real audio driver (#53): bare --headless binds the
# Dummy driver, under which the audibility probes' bus-peak instrument reads
# only the driver floor — the flag selects the real audio server while the
# run stays fully headless (no display opened). The audio-capture route
# (#60) rides the child's environment: PULSE_SINK names the private sink (
# the assignment overrides any caller-set value — the runner owns its suite's
# audio route).
PULSE_SINK="$SINK_NAME" "$STAGE_PROJECT/addons/gdUnit4/runtest.sh" \
  --godot_binary "$GODOT_BIN" \
  --headless --audio-driver PulseAudio --ignoreHeadlessMode -c \
  -a "res://test"
exit_code=$?

# The recorder's own state is loud, never silent (#60): a recorder that died
# mid-run is reported (the review knows the capture's extent — the partial
# WAV still delivers what the graph carried). The stop is INT (pw-record
# finalizes on INT; it ignores TERM), KILL as the backstop.
if kill -0 "$REC_PID" 2>/dev/null; then
  kill -INT "$REC_PID" 2>/dev/null
  if ! wait_for_recorder; then kill -9 "$REC_PID" 2>/dev/null; fi
  wait "$REC_PID" 2>/dev/null
else
  wait "$REC_PID" 2>/dev/null
  rec_exit=$?
  echo "WARNING: the audio recorder died mid-run (exit $rec_exit) — the WAV is partial; the review knows the capture's extent: $WAV." >&2
fi

# Preserve the #36/#34 report contract: the run's report artifacts land in
# the working tree's reports/ (gitignored — never tracked content). The
# isolated copy numbers reports from report_1; copy-back re-numbers each
# produced report to the next index after the working tree's maximum so new
# runs land alongside prior outputs (spec edge case: a second invocation must
# not overwrite prior reports).
copy_back_reports() {
  if [ ! -d "$STAGE_PROJECT/reports" ]; then return; fi
  mkdir -p "$PROJECT_DIR/reports"
  for src in "$STAGE_PROJECT"/reports/report_*; do
    [ -d "$src" ] || continue
    m=1
    for existing in "$PROJECT_DIR"/reports/report_*; do
      [ -d "$existing" ] || continue
      i="${existing##*report_}"
      case "$i" in (*[!0-9]*|'') continue ;; esac
      [ "$i" -gt "$m" ] && m="$i"
    done
    # the next index after the existing maximum — the harness's own in-place
    # numbering (report_66 followed report_65), never the first free slot
    # left by the #34 migration's deleted gaps
    cp -a "$src" "$PROJECT_DIR/reports/report_$((m+1))"
  done
}
copy_back_reports

# The run's WAV joins the freshly copied-back report dir (#36's numbering —
# the just-produced report is the new maximum; the WAV set exists for the
# most recent run's immediate review).
new_max=1
for existing in "$PROJECT_DIR"/reports/report_*; do
  [ -d "$existing" ] || continue
  i="${existing##*report_}"
  case "$i" in (*[!0-9]*|'') continue ;; esac
  [ "$i" -gt "$new_max" ] && new_max="$i"
done
if [ -s "$WAV" ] && [ -d "$PROJECT_DIR/reports/report_$new_max" ]; then
  mv -f "$WAV" "$PROJECT_DIR/reports/report_$new_max/audio_capture.wav" 2>/dev/null \
    && echo "audio-capture: WAV delivered at reports/report_$new_max/audio_capture.wav" \
    || echo "WARNING: the audio WAV could not be placed in the report dir: $WAV." >&2
else
  echo "WARNING: the audio WAV is missing or empty — the run's capture did not deliver: $WAV." >&2
fi

echo "Run tests ends with $exit_code"
exit "$exit_code"
