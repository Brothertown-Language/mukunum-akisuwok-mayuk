# Plan — #56: launch.sh's OpenCode session fence

## 1. Goal

Implements the validated record `mukunum-akisuwok-mayuk#56`: `launch.sh`'s bundled OpenCode launch is fenced on the platform's session env markers (`OPENCODE_SESSION_ID` primary, `OPENCODE=1` fallback) so an in-session bare run boots the engine rig and launches no OpenCode client, while the standalone boot (markers unset) proceeds as delivered. The artifact surface is the one file `launch.sh` at the repository root — no launcher-facing knobs, flags, or other contracts change (SC-3's and SC-4's structural gates; SC-1/SC-2's behavioral runs execute the two boot shapes).

## 2. Execution surface

Repository: `Brothertown-Language/mukunum-akisuwok-mayuk` (session root `/home/muksihs/git/mukunum-akisuwok-mayuk`). Branch: the scope's single feature branch per the git-workflow-branch card's rule 1 — the authorization scope is the developer's one message ('Approved for PR: #56, #51') as extended by the inclusion directive ('the work needs to be included'): issues #56, #51, #60 share one branch (named after the scope's primary issue: `feature/56-launcher-opencode-fence`), carrying one squashed commit per issue at the review surface; the base tip is recorded at creation per the card's provenance step.

## 3. Items

**Item 1 — the fence (SC-3, SC-4's content).**
- **Deliverable:** `launch.sh` gains the fence: one helper (evaluated by both bundled-launch decision points — the adoption path and the end-of-script path) that suppresses the client launch when the environment carries `OPENCODE_SESSION_ID` or `OPENCODE`, printing a one-line stated reason (naming the fence and the triggering marker); a fenced run reports forwarded arguments as unusable without launching a client; the engine rig proceeds. No launcher-namespace gate variable, no changes to `--editor-only`/`--no-opencode` handling, `LAUNCH_DISPLAY`, the adoption row, the `:9080` health-check, or the `trap cleanup EXIT INT TERM` pattern — except the record's one targeted correction (the 2026-12-08 implementation discovery): the trap's cleanup reaches the engine through the xvfb-run wrapper (the wrapper's direct children — the engine, its Xvfb server — terminated before the wrapper is); no client-kill machinery.
- **RED:** grep of `launch.sh` for `OPENCODE_SESSION_ID` and for a `OPENCODE` marker check at the launch gate returns zero rows — the fence is absent today (verified live 2026-12-08: the bundled-launch decision points run the client unconditionally when no flag is passed).
- **GREEN:** the helper + the two gate calls + the reason line land in `launch.sh`; the pre-existing contracts' rows stand byte-untouched.
- **Tier marks:** no authored test; instrument class = fact check (greps) on the real tree.
- **Instrument:** SC-3's grep set (marker checks present at the gate; no `MAA_LAUNCH` gate-role row) + SC-4's preservation grep set (`--editor-only`/`--no-opencode` handling, `LAUNCH_DISPLAY`, the adoption `pgrep` row, the `:9080` health-check, `trap cleanup EXIT INT TERM`).

**Item 2 — the in-session fenced run (SC-1).**
- **Deliverable:** executed evidence of the fenced default: a bare `./launch.sh` (no flags) inside a session, with the live markers present in the launcher's environment.
- **RED:** the item's risk state — with the fence landed (item 1), the run decides whether the fence holds; the pre-item-1 behavior (the client spawning in-session — observed 2026-12-08 during the #53 cycle: the `opencode serve` tree surviving the editor teardown) is the state the assertion eliminates.
- **GREEN:** none (verification item riding item 1's change).
- **Tier marks:** no authored test; instrument class = executed launcher run (recorded dispatch evidence under the store record's `evidence/` root; the run is a controlled launcher session).
- **Instrument:** SC-1's live-path checks: after the launcher reports the MCP service answering, `ps` over the launcher's process tree shows no `opencode`/`opencode serve` child; the launcher's output carries the fence's stated reason; SIGTERM teardown leaves no residual Godot or launcher process.

**Item 3 — the standalone boot preserved (SC-2).**
- **Deliverable:** executed evidence of the unfenced default outside a session: the launcher's bundled launch proceeds when the markers are absent.
- **RED:** the item's risk state — the fence could have over-broadly fenced the standalone boot; pre-item-1 the assertion held (the client launched), and post-item-1 the gate decides whether the fence kept the #9 standalone boot.
- **GREEN:** none (verification item; a green here plus a red in item 2 together locate the fence's boundary).
- **Tier marks:** no authored test; instrument class = executed launcher run (recorded dispatch evidence).
- **Instrument:** SC-2's check: run with the markers unset (`env -u OPENCODE -u OPENCODE_SESSION_ID ./launch.sh`): an `opencode` child of the launcher appears (asserted mid-flight, then the run torn down at the plan's teardown gates).

## 4. Dependency order

Item 1 → item 2 → item 3. Item 1's GREEN is both run items' precondition (the fence exists before its behavior is exercised on the live path). Item 2 before item 3: the fenced shape is the record's core; the standalone-boot run is the boundary that proves the fence is not over-broad (its risk exists only once the fence landed). No cycles: no item's RED or GREEN depends on a later item.

## 5. Traceability

| Item | SC |
|---|---|
| Item 1 | SC-3, SC-4 |
| Item 2 | SC-1 |
| Item 3 | SC-2 |

Every SC (#56's SC-1..SC-4) is covered by at least one item; no item lacks a trace.

## 6. Verification summary

No authored tests exist on this plan (the deliverable is one shell-file change; the suite's test files are out of the record's scope by the spec's Not Included). Verification: item 1 through fact checks (greps); items 2 and 3 through executed launcher runs whose outputs store under the record's `evidence/` root (recorded dispatch evidence, cycle time). At PR-check time: item 1's structural greps re-run over the branch state.
