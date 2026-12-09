# Plan — #63: one menu-audio stream at a time (sub-menu opens never stack menu-music instances)

## 1. Goal

Implements the validated record `mukunum-akisuwok-mayuk#63` (approved for pr 2026-12-09 — the authorization carries plan → implement → verify → PR; the `needs-approval` label clears): the menu-audio path stops layering menu-music instances across sub-menu open/close cycles (the options page the 2026-12-09 dev-review hearing names) and stops every not-in-tree play the per-open churn drives. The fix lands in the shared entry path (`scenes/menus/menu_shell/menu_shell.gd` `menu_music` → `main/Music.gd` → the controller call shape) and, where the RED diagnosis shows the churn's drive, the maaacks music controller's playback-trigger shape — no per-surface patches, no controller redesign, R-9's handoff and the start-menu track's delivered behavior preserved. Both SCs verify through one authored gdUnit test that drives the main-menu flow's options open/close cycles headless through the committed runner (`scripts/run-tests.sh`, PulseAudio binding #53, captured-audio rig #60). All evidence stores under the #63 record's evidence root (`.issues/63/evidence/`). Per the spec's §1 residual-mechanism clause, item 2's GREEN mechanism is confirmed by the executed RED sampling before the fix lands.

## 2. Execution surface

Repository: `Brothertown-Language/mukunum-akisuwok-mayuk` (session root `/home/muksihs/git/mukunum-akisuwok-mayuk`; the Godot project at `mukunum-akisuwok-mayuk/` on trunk `912b137`). Branch: `feature/63-one-menu-audio-stream`, cut fresh from the verified trunk tip (the `git-workflow-branch` card's trunk-freshness step records the live SHA at provenance). Engine-file authoring routes exclusively through gdmcp (`.tools/gdmcp/bin/gdmcp`, launcher `./launch.sh` under Xvfb; `.uid` payloads commit with their work; every authoring batch verified against its returned output and the engine console — the empty-output call never passes). Test runs route through `bash scripts/run-tests.sh` (the runner owns its audio route — no manual rig step for runner runs). Engine/launcher probe sessions (the RED sampling, any gdmcp diagnosis drive) follow the root AGENTS.md capture mandate: private campaign sink, the three-legged route verification, the session `pw-record` WAV dispositioned with the session's evidence root, and the runs play on Xvfb — never the live display. Store surfaces commit through the store's own tooling on `issues-data`.

Files the items touch: `addons/maaacks_game_template/base/nodes/autoloads/music_controller/music_controller.gd` (item 1), `scenes/menus/menu_shell/menu_shell.gd` (item 2), `test/` (one authored test file), plus `.uid` payloads the engine route generates.

## 3. Items

**Item 1 — the not-in-tree playback discipline in the music controller's cycle-touching chain (SC-2).**
- **Deliverable:** a gdmcp-routed edit to `music_controller.gd` such that no playback trigger fires while the target player is outside the scene tree: in `play_stream`, the redundant immediate `stream_player.play.call_deferred()` rides the blend path instead of racing the deferred `add_child` registration; in `_play_and_fade_in`, the synchronous `play()` on a deferred-added (not-yet-in-tree) player becomes a trigger that waits for the player's tree entry — a player already inside the tree plays immediately, unchanged. The same not-in-tree shape in the controller's re-attachment paths that the diagnosed chain touches (`_reparent_music_player`, `_clone_music_player`) carries the same trigger form. The blend/adopt design, fade components, and the R-9 handoff stay unchanged.
- **RED:** the authored test's SC-2 leg run pre-fix fails: the run's engine error output carries one or more `Playback can only happen when a node is inside the scene tree` rows from the music controller across the options open/close cycle sequence (the 2026-12-09 session's corroborated defect shape). The pre-fix run's report dir and grep count store under the evidence root as the defect demonstration.
- **GREEN:** the same instrument reruns post-fix: zero such rows across the whole cycle sequence.
- **Tier marks:** the authored test is `pr-validation` (marked at creation in the test file; runs at PR-check time, dispositioned at merge — never by default into the suite).
- **Instrument:** the committed gdUnit runner: `bash scripts/run-tests.sh` with the authored test; the run's engine error output grep-counted for the error row (SC-2's instrument).

**Item 2 — the one-stream entry discipline on the shared menu-audio path (SC-1), per-menu track selection preserved (dev-review directive 2026-12-09, session feedback on the delivered arm of this item).**
- **Deliverable:** gdmcp-routed edits that give the shared entry path one-stream discipline while preserving the delivered per-menu track selection (the 3.x original: the main menu surface plays its start-menu track, a sub-menu surface plays the menu-shell track its `menu_music()` selects): (a) `menu_shell.menu_music()` keeps the per-surface drive — riding the spec's "replaced at most once, never layered" arm, every open replaces the running stream at most once through the controller's designed blend transition (the not-in-tree discipline of item 1 makes the driven plays land); (b) the controller's blend replacement does not destroy a scene-owned adopted player — an in-scene tracked player (the main menu's `BackgroundMusicPlayer` instance) is stopped after the fade and kept alive in its scene instead of `queue_free`d, so the underlying surface's track survives the sub-menu's open; (c) the close side restores the underneath surface's track through the flow's close handoff — the flow, on the close, restores its own surface's music player through the controller's adoption entry after the sub-menu's exit-tree stop has already run (the R-9 handoff's frame deferral pattern), never layering with the dying sub-menu stream; (d) the shell's `_exit_tree` stop stays gated to a stream this shell's own drive started so surfaces that only rode the stream never kill it on exit. The GREEN mechanism is confirmed against the executed RED sampling before landing; if the diagnosis shows the violation's drive on a different per-open sub-path inside the shared entry path, that sub-path's fix replaces or extends (a)-(d) within this item's scope, revised at the validation loop rather than re-decided at implementation time.
- **RED:** the test's SC-1 leg run pre-fix fails: the frame-by-frame menu-stream sampling across repeated options open/close cycles shows the pair bound, the settle bound, or the no-accumulation invariant violated (the stacking the hearing names), or the per-menu track-selection preservation check fails (the settle stream must be the underneath surface's own track, not a collapsed single track).
- **GREEN:** post-fix, the same instrument reruns: at every sample at most two Music-bus players play simultaneously and only inside a replacement transition; exactly one plays at each cycle's settle point; no accumulation across the sequence; the settle stream after a close is the underneath surface's own track (the start-menu track on the main-menu flow), and a driven sub-menu open carries the sub-menu's own selected track.
- **Tier marks:** the authored test carries the SC-1 legs too — same `pr-validation` tier, same file; no additional tier.
- **Instrument:** the same committed runner run as item 1's instrument: the test samples every process_frame the set of playing menu-stream players (`Music`-bus or the controller blend bus) in the tree across the cycle sequence, asserts the bounds per cycle, and asserts the settle stream's identity as the start-menu track stream; the run's report stores under the evidence root.

## 4. Dependency order

Item 1 precedes item 2: the not-in-tree playback fixes are the mechanism the entry-path re-drive churn triggers, so the SC-1 sampling is only meaningful (stable playing-state signals, no error-poisoned frames) after item 1's commit; item 2's GREEN also needs item 1's commit in place because the driven replacement rides the same chain. Both RED legs run pre-fix in the same defect-demonstration session (the sampling identifies the residual mechanism for item 2's diagnosis checkpoint). The gdUnit suite run, preservation checks (R-9's handoff and the start-menu delivery verified unchanged by the diff review in the verify cycle), and the fresh-context verify dispatch ride at cycle time on the branch's final state.

## 5. Traceability

| Item | SC(s) |
|---|---|
| Item 1 | SC-2 (R-2) |
| Item 2 | SC-1 (R-1) |
| Cycle-time suite run + verify dispatch (no own SC) | the PR checklist's verification bar |

Every SC covered by exactly one item; no item lacks an SC.

## 6. Verification summary

One authored test exists (`test/` suite file with the SC-1 sampling legs and the SC-2 cycle drive), tier `pr-validation`, marked at creation, running at PR-check time through `bash scripts/run-tests.sh` — never a default suite run after merge disposition. RED evidence (pre-fix runs), GREEN evidence (post-fix runs), and any gdmcp probe session's audio WAV store under `.issues/63/evidence/`. Cycle-time runs: the runner with the authored test (both SCs green required for PR creation), the fresh-context verify dispatch, and the PR checklist's full-suite green run. Instruments are all executable; no prose-recall verification appears in this plan.

## 7. Status boundary

No STATUS fields or completion markers in this plan — implementation state lives in the pipeline; measured loop history lives in the #63 record's validation record (`.issues/63/audit/validation.yaml`).
