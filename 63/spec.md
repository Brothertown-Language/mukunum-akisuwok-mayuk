# SPEC — One menu-audio stream at a time (sub-menu opens never stack menu-music instances; options)

## 1. Intent and Executive Summary

**Problem Statement.** Opening the options (settings) page layers multiple
menu-music instances over the running menu stream instead of carrying one
continuous stream — the developer heard "many many instances being played
over top each other" on the options page during the 2026-12-09 live
dev-review session (trunk `5d57014`). The session's engine console
corroborates the audio-path churn: repeated
`ERROR: Playback can only happen when a node is inside the scene tree` rows
from the maaacks music controller fired on each sub-menu open — 7 rows in the
session, two of them on the Options open
(`addons/maaacks_game_template/base/nodes/autoloads/music_controller/music_controller.gd`).

**Root Cause / Motivation.** Every sub-menu `_ready` refires the menu-music
entry: `menu_music()` (`scenes/menus/menu_shell/menu_shell.gd`,
`_music.stop()` + `Music.play()` with the DoKashiteru track list) — the
options surface's `_ready` at `scenes/menus/options/options_menu.gd` line
32, and the same call from the adjacent surfaces
(`about_menu.gd:14`, `how_to_play.gd:16`, `slot_select.gd:21`). Each call
drives one `ProjectMusicController.play_stream` through
`main/Music.gd` (`_play_track`). Against that per-open re-drive, the
controller's adoption watcher (`_on_added_music_player` on
`node_added`) also sees every autoplaying Music-bus player entering the tree
— and the main menu runs one in-tree beneath every presented sub-menu:
`BackgroundMusicPlayer` (`autoplay = true`, `bus = &"Music"`, the
start-menu track) lives in
`addons/maaacks_game_template/base/nodes/menus/main_menu/main_menu.tscn`,
and the flow presents sub-menus as its children (#52's flow, R-9's
stop/release handoff in `_open_sub_menu_deferred`). Each open therefore runs
a blend/adopt cycle across the two stream sources plus the shell's
`_exit_tree` clear/stop on close (`menu_shell.gd`), with the controller
playing a deferred-added, not-yet-in-tree player synchronously inside
`play_stream_player → _blend_and_connect_stream_player → _play_and_fade_in →
play()` — the exact chain the console rows show for the errored plays, and
the per-open churn the hearing reports as stacking on the options open. The
fix's residual-mechanism diagnosis (which specific sub-path leaves more than
one playing instance audible in a cycle) is the implementing work's job to
show; the one-stream requirement below is the fixed target.

**Approach Chosen.** One-stream discipline on the shared menu-audio path:
opening a sub-menu never launches a second or overlapping menu-music
instance — the running menu stream continues through the open (or is
replaced at most once, never layered), and the shared path stops playing
stream players that are not inside the scene tree (the playback ride follows
the controller's already-deferred play of the added player). The change
lands in the shared entry path (`menu_shell.menu_music` → `main/Music.gd`
→ the controller call shape) and, where the diagnosis shows it drives the
churn, the flow's per-open handoff — not as per-surface patches. R-9's
adoption handoff and the start-menu track's own delivered behavior stay.

**Alternatives Considered & Why Discarded.**
- Patching each surface's `_ready` to skip the refire when a stream is
  already up — rejected: fragments one discipline across four surfaces and
  re-fires the churn whenever any surface re-enters; the entry path owns the
  stream, not the surfaces.
- Replacing/adapting the maaacks music controller — rejected: it is the
  template component the #33 R-5 record rides (playback and bus
  relationship); swapping infrastructure for a menu-flow defect outruns the
  reports.- Muting the controller's adoption of the main menu's
  `BackgroundMusicPlayer` — rejected: removes the delivered start-menu track
  behavior (the main menu's own music), outside the reported defect.
- Stopping the per-open `stop()` in `menu_music()` only — rejected: the
  hearing and the console rows show the churn rides the re-drive plus the
  adoption blend; a single-leg fix leaves the errored not-in-tree plays.

**Key Design Decisions.** Shared-path fix over per-surface patches; the
controller stays the delivery mechanism (the #33 R-5 component preserved); R-9's
stop/release handoff preserved (it exists to avoid a mid-setup clone race);
verification through the committed headless gdUnit runner with its real
audio-driver binding (#53) and the runner's captured-audio rig (#60), not a
live-display manual listen.

**User Intent / Original Prompt.**
- "bug reports. they need to be filed for triage." (2026-12-09, filing
  directive)
- "the menu audio on the settings page sounds like many many instances are
  being played over top each other." (2026-12-09, filed as
  mukunum-akisuwok-mayuk#63)
- Conversion provenance: this spec governs the work-entry conversion of the
  2026-12-09 dev-review session's filed report
  mukunum-akisuwok-mayuk#63 (options stacking); the adjacent surfaces ride
  the same entry path and are covered by R-1's shared-path statement.

## 2. Not Included

- The scroll-sound class on the about and how-to-play surfaces (#65, #66): a
  different audio path (the Fx path, not the music path) with its own
  converted governing spec.
- The game's in-level music (`Per-level track cycling` per the #33 R-5
  record): the menu-audio path is this spec's scope; level music's behavior
  is unchanged.
- The start-menu track's delivery itself (the main menu's
  `BackgroundMusicPlayer` behavior when the main menu is the presented
  surface): unchanged, except under the R-1 statement's one-stream bound.
- The controller's fade/blend component beyond what one-stream discipline
  needs (no rewrite of the template's blending design).

## 3. Requirements

- R-1: The menu-audio path SHALL carry at most one menu stream at a time —
  across sub-menu open/close cycles (the options surface the reported
  instance), an open never stacks a second playing menu-music instance over
  the running stream. The controller's designed blend/replacement
  transition pair is the replacing mechanism, not stacking; what the
  requirement bounds is the voice count the path carries (never beyond one
  replacement in flight) and the settle state (one continuing stream).
- R-2: The shared path SHALL play no stream player that is outside the scene
  tree — a full options open/close cycle produces no
  "Playback can only happen when a node is inside the scene tree" rows from
  the music controller.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | Across consecutive options open/close cycles through the menu flow, the Music bus never carries more than the controller's designed blend transition pair (at most two simultaneously playing Music-bus players, and only inside a blend/replacement transition), and settling after each cycle's close leaves exactly one playing menu-music stream — no open ever launches more voices than one replacement, and the playing-player count never accumulates across the cycle sequence | behavioral | The committed headless gdUnit runner (PulseAudio binding, #53): a test drives the flow's options open/close repeatedly, sampling every Music-bus AudioStreamPlayer's in-tree and playing state frame by frame; the pair bound holds at every sample, the settle bound (exactly one playing) holds at each cycle's settle point, and no accumulation appears anywhere in the sequence |
| SC-2 | A full options open/close cycle logs zero `Playback can only happen when a node is inside the scene tree` rows from the music controller | behavioral | The same runner run's engine console/error output (the run's report capture): grep-count of the row over the whole cycle sequence is zero |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| `scenes/menus/menu_shell/menu_shell.gd` (`menu_music`, `_exit_tree`) — the shared entry path | The deliverable edits the shared path | satisfied — on trunk at `912b137` |
| `main/Music.gd` (`play`, `_play_track`, `stop`) | The shared path's controller shim | satisfied — on trunk |
| The maaacks music controller (`addons/…/music_controller/music_controller.gd`) | The delivery component; changed only where the diagnosis shows the churn's drive | satisfied — read-verified |
| `scenes/menus/main_menu/main_menu_game_flow.gd` R-9 handoff (`_open_sub_menu_deferred`) + the main menu's `BackgroundMusicPlayer` | The per-open handoff and the adopted stream source the cycle runs across | satisfied — read-verified |
| The committed headless gdUnit runner (`scripts/run-tests.sh`, PulseAudio binding #53; captured-audio rig #60) | The SC instruments run through it | satisfied — committed and exercised |

## 6. Traceability

| Requirement | SCs |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Per-sub-menu `menu_music()` refire | code | `scenes/menus/menu_shell/menu_shell.gd:38-42`; call sites `options_menu.gd:32`, `about_menu.gd:14`, `how_to_play.gd:16`, `slot_select.gd:21` | read + grep, trunk `912b137`, 2026-12-09 |
| `Music.play/stop` driving `ProjectMusicController.play_stream` | code | `main/Music.gd` | read, trunk `912b137`, 2026-12-09 |
| The controller's per-open blend/adopt cycle and the not-in-tree synchronous `play` | code | `addons/maaacks_game_template/base/nodes/autoloads/music_controller/music_controller.gd` (`play_stream`, `play_stream_player`, `_blend_and_connect_stream_player`, `_play_and_fade_in`, `play`, `_on_added_music_player`) | read, trunk `912b137`, 2026-12-09 |
| The main menu's in-tree autoplaying stream source | code | `addons/maaacks_game_template/base/nodes/music_players/background_music_player.tscn` (`autoplay = true`, `bus = &"Music"`); `scenes/menus/main_menu/main_menu.tscn:39-40` (the start-menu track) | read, trunk `912b137`, 2026-12-09 |
| The R-9 stop/release handoff on sub-menu opens | code | `scenes/menus/main_menu/main_menu_game_flow.gd`, `_open_sub_menu_deferred` | read, trunk `912b137`, 2026-12-09 |
| The session's console rows and the stacking hearing | session evidence | 2026-12-09 live dev-review session (filed 06:30-06:32 UTC, observed on trunk `5d57014`); the filed record #63 carries the row chain | the filed record |

## 8. Cost Frame

- SC-1: acting — one committed runner run (headless, private sink, captured
  WAV) plus one test's authoring: machine minutes; skipping — a stacking
  menu-music regression ships on every Settings visit, the session's most
  traversed page, undetected at merge.
- SC-2: acting — rides the same runner run's console capture (one grep);
  skipping — the errored not-in-tree plays return silently, and with them
  the mechanism shape that produced the stacking.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| Rapid open→close→open before any fade window completes | The controller's designed blend pair may play during a replacement transition; the bound holds (no third voice, no accumulation), and settle still leaves exactly one playing stream | covered by SC-1's repeated-cycle sampling against both bounds |
| The main menu's boot adoption of `BackgroundMusicPlayer` (the start-menu track at first entry) | The adopted track plays as delivered; the one-stream bound holds at every sample from adoption onward | covered by SC-1's sampled states (from flow drive start) |
| The shell's `_exit_tree` clear/stop on close (list emptied, controller stopped) | The close leaves zero playing menu streams; the next open starts at most one | covered by SC-1's close legs |
| `slot_select`'s full scene replace (not an overlay child) | Same one-stream bound on entry path through its own open; not separately verified beyond the shared-path statement (its `_ready` rides the same `menu_music`) | named in §1/§2; covered by the shared-path scope of R-1 |
| The R-9 tracked-player handoff paths (tracked player parented to the sub-menu on close) | The handoff's stop/release behavior stays; the bound still holds across the handoff | covered by SC-1's cycle sampling across closes |

## 10. Completion gate

Every success criterion (SC-1, SC-2) passes before this deliverable is
complete; partial implementation is not permitted.
