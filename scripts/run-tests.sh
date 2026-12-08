#!/bin/bash
# scripts/run-tests.sh — headless gdUnit4 runner entry (issue #3, R-2).
# Drives the vendored 4.7-stable Godot binary through the vendored gdUnit4
# addon's runtest.sh against the project's test suite. Exit code: 0 = all
# pass, nonzero = any failure. Reports land under
# mukunum-akisuwok-mayuk/reports/report_N/ (results.xml + HTML).
#
# Import isolation (issue #36): the import pass and the suite run inside an
# isolated real-byte copy of the project tree — no Godot process this script
# starts ever touches the working tree's tracked content, so a live editor's
# buffers can never race a resave ("Files have been modified outside Godot"
# Overwrite drift). Report artifacts are copied back to the contract path.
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

# Build the isolated workspace: a real (non-hardlink) copy — a hardlink copy
# would let the copy's resaves truncate files shared with the working tree —
# with the editor cache (.godot) and prior run output (reports) excluded, so
# every invocation imports fresh and stale report state cannot leak in.
STAGE_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/maa-test-stage.XXXXXX")"
STAGE_PROJECT="$STAGE_ROOT/project"
cleanup() { rm -rf "$STAGE_ROOT"; }
trap cleanup EXIT
cp -a "$PROJECT_DIR" "$STAGE_PROJECT"
rm -rf "$STAGE_PROJECT/.godot" "$STAGE_PROJECT/reports"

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
# run stays fully headless (no display opened).
"$STAGE_PROJECT/addons/gdUnit4/runtest.sh" \
  --godot_binary "$GODOT_BIN" \
  --headless --audio-driver PulseAudio --ignoreHeadlessMode -c \
  -a "res://test"
exit_code=$?

# Preserve the #34 report contract: the run's report artifacts land in the
# working tree's reports/ (gitignored — never tracked content). The isolated
# copy numbers reports from report_1; copy-back re-numbers each produced
# report to the next index after the working tree's maximum so new runs land
# alongside prior outputs (spec edge case: a second invocation must not
# overwrite prior reports).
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

echo "Run tests ends with $exit_code"
exit "$exit_code"
