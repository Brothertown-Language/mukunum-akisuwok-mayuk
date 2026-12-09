# SPEC — Sub-menu scroll stays silent (no UI sounds from scroll on the about and how-to-play surfaces)

## 1. Intent and Executive Summary

**Problem Statement.** On the about and how-to-play screens, scrolling emits UI
sound effects the design does not call for: the developer heard sounds per
scroll interaction on both surfaces during the 2026-12-09 live dev-review
session (trunk `5d57014`). Neither surface should sound on scroll; the
surfaces scroll body text only.

**Root Cause / Motivation.** Both surfaces open as child overlays of the
template main menu — `MainMenu._open_sub_menu` instantiates the sub-menu and
`add_child`s it, leaving the main menu live beneath it
(`addons/maaacks_game_template/base/nodes/menus/main_menu/main_menu.gd`,
`_open_sub_menu`, ~lines 63-70). The main menu keeps processing under the
overlay: its `focus_entered → _r6_move_sfx` hooks are wired on all five
menu-entry buttons (`scenes/menus/main_menu/main_menu_game_flow.gd`,
`_ready` and the #46 record's R-6 wiring, re-formed on the focus change by
the #53 record's R-4), and its `_physics_process` focus navigator
reads the same custom `up`/`down` actions the two surfaces scroll with. Every
scroll press therefore also advances the underlay's navigator, which
`grab_focus()`es the next main-menu button — and each grab fires the R-6
move blip (`Consts.fx.box_moved` through the main menu scene's own
`$_SoundFx` node — `main_menu_game_flow.gd`'s `_sfx`, the sole UI sound
layer the flow's hooks drive). The rolled
sub-menu scenes themselves emit nothing: `about_menu.gd`, `how_to_play.gd`
contain no `sfx()` calls and their scenes carry no Button nodes. The sound
source is the underlying main menu's sound layer, not the scrolled surfaces —
one mechanism covering both reports. The engine-mechanism links this
diagnosis rests on (the same custom actions drive scroll and navigator; the
focus grab fires the hook) are asserted as the diagnosis; SC-1/SC-2's reads
verify it at the delivered tree.

**Approach Chosen.** Suppress the main-menu menu-entry sound layer while a
sub-menu is presented: the flow's own sub-menu state gates the move sound
(the underlay's focus-move hooks and the navigator's grabs produce no sound
while `sub_menu` is live over the main menu). One fix at the mechanism's
single location (`scenes/menus/main_menu/main_menu_game_flow.gd`), covering
both reported surfaces and every other sub-menu instance by construction.
The surfaces' scenes are not patched.

**Alternatives Considered & Why Discarded.**
- Muting `sfx()` per scrolled surface (a guard inside `about_menu.gd` /
  `how_to_play.gd`) — rejected: the scrolled surfaces emit nothing today; the
  sound is the underlay's. Per-surface patches fragment one mechanism across
  N surfaces and leave the underlay still firing invisible grabs with sound.
- Disconnecting the R-6 move hooks outright — rejected: removes the designed
  main-menu move sound the #46 record deliberately delivered (its R-6, with
  #53's R-4 re-form on the focus change); the defect is
  the sound's firing context (under a sub-menu), not its existence.
- Suspending the main menu's navigation processing while a sub-menu is up —
  rejected: changes the framework's navigation behavior (focus movement state
  across every sub-menu), far beyond the reported sound defect, and risks
  focus-state churn on sub-menu close.

**Key Design Decisions.** Suppression keyed on the flow's existing sub-menu
state (no new state machine); sound suppression only — the underlay's
navigation behavior stays as delivered (the reports name the sound, not the
navigation); verification through the committed headless gdUnit runner with
its real audio-driver binding (#46/#53 instrument class), not live-display
manual checks.

**User Intent / Original Prompt.**
- "bug reports. they need to be filed for triage." (2026-12-09, filing
  directive)
- "the 'how to play' screen makes sounds for scrolling when it should not."
  (2026-12-09, filed as mukunum-akisuwok-mayuk#65)
- "the 'about' screen makes sounds for scrolling when it should not."
  (2026-12-09, filed as mukunum-akisuwok-mayuk#66)
- Conversion provenance: this spec governs the work-entry conversion of the
  2026-12-09 dev-review session's filed reports mukunum-akisuwok-mayuk#65
  (how-to-play) and mukunum-akisuwok-mayuk#66 (about); #66 routes into this
  record at triage on the one-root-cause verdict above, its sighting and
  grounds living on that closed record.

## 2. Not Included

- The options surface's own navigation sound (`update_buttons()` /
  `inc_value()` `sfx()` calls — the 3.x-carried designed move sound): a
  designed behavior, not a defect; unchanged. The underlay blips during
  options navigation are covered by construction by the same gate, not
  separately verified here.
- Navigation behavior changes across the sub-menu open (the underlay's focus
  grabs, wrap-around `posmod` cycling stay as delivered): the reported defect
  is sound; navigation is out of scope to re-litigate.
- The slot-select surface: it routes through `SceneLoader.load_scene` (a full
  scene replace, not an overlay child) — the mechanism class does not apply.
- The menu-music stacking class (#63): a different audio path with its own
  converted governing spec.

## 3. Requirements

- R-1: The how-to-play surface's scroll interactions SHALL emit no UI sound
  effects — up/down scroll input on the presented surface produces no
  playback on the Fx path for the whole scroll traversal.
- R-2: The about surface's scroll interactions SHALL emit no UI sound
  effects — up/down scroll input on the presented surface produces no
  playback on the Fx path for the whole scroll traversal.
- R-3: The main menu's delivered menu-entry move sound SHALL persist through
  the change: with the main menu itself presented (no sub-menu over it), a
  focus move among the menu entries still produces the delivered move sound,
  and the suppression gate never fires on the presented surface.

## 4. Success criteria

| ID | Criterion | Class | Instrument |
|---|---|---|---|
| SC-1 | With the how-to-play surface presented through the menu flow, driving the custom `up`/`down` actions across the full scroll traversal produces zero Fx-path sound playback events: no sound-effect playback starts on any SoundFx player in the tree (the presented surface's and the underlay main menu's), and the Fx bus peak holds the silence floor for the whole sequence | behavioral | The committed headless gdUnit runner (its PulseAudio binding, #53): a test presents the how-to-play surface through the menu flow, steps the scroll actions across the scroll range frame by frame, and asserts (a) no playback start on any SoundFx player in the tree (both the presented scene's and the underlay's) and (b) the Fx bus peak volume reads floor level at each sampled frame; corroborated by the run's captured audio WAV (#60) carrying no blip over the sequence |
| SC-2 | With the about surface presented through the menu flow, driving the custom `up`/`down` actions across the full scroll traversal produces zero Fx-path sound playback events (no playback start on any SoundFx player in the tree) | behavioral | Same instrument class as SC-1 with the about surface presented: no sound-effect playback start on any in-tree SoundFx player and Fx bus peak at floor across the scroll traversal; corroborated by the captured audio WAV carrying no blip |
| SC-3 | With the main menu itself presented (no sub-menu), a focus move among the menu-entry buttons still produces the delivered move sound — the added gate does not suppress the presented surface's own sound | behavioral | Same instrument class: a test advances menu-entry focus over several moves at the main menu and asserts the move sound fires (playback start on the Fx path per move) — negative control for SC-1/SC-2's suppression |

## 5. Dependencies

| Reference | Relationship | Status |
|---|---|---|
| `scenes/menus/main_menu/main_menu_game_flow.gd` (the flow owning the navigator and the R-6 hooks) | The deliverable edits this file's sound layer | satisfied — on trunk at `912b137` |
| The maaacks sub-menu presentation (`addons/…/main_menu/main_menu.gd`, `_open_sub_menu` overlay `add_child`) | The mechanism's context the gate keys on (the flow's sub-menu state) | satisfied — template component, read-verified |
| The committed headless gdUnit runner (`scripts/run-tests.sh`, PulseAudio binding #53, audio capture #60) | The SC instruments run through it | satisfied — committed and exercised by #46/#53/#60 |
| #46's R-6 move-sound record (re-formed on the focus change by #53's R-4) | R-3 preserves its delivered behavior | satisfied — delivered (commit `bc96323`, PR #47, 2026-12-08; re-formed `8054160`) |

## 6. Traceability

| Requirement | SCs |
|---|---|
| R-1 | SC-1 |
| R-2 | SC-2 |
| R-3 | SC-3 |

## 7. Documentation Sources

| Source | Type | Location | Verification |
|---|---|---|---|
| Sub-menu overlay presentation (child `add_child`, main menu stays live) | code | `addons/maaacks_game_template/base/nodes/menus/main_menu/main_menu.gd`, `_open_sub_menu` (~63-70) | read, trunk `912b137`, 2026-12-09 |
| R-6 move hooks on the five menu-entry buttons | code | `scenes/menus/main_menu/main_menu_game_flow.gd`, `_ready` + `_r6_move_sfx` | read, trunk `912b137`, 2026-12-09 |
| The underlay's navigator reading the same `up`/`down` custom actions | code | `scenes/menus/main_menu/main_menu_game_flow.gd`, `_physics_process` | read, trunk `912b137`, 2026-12-09 |
| The scrolled surfaces emit nothing (no `sfx()` calls, no Button nodes) | code | `scenes/menus/about/about_menu.gd`, `scenes/menus/how_to_play/how_to_play.gd`, their `.tscn` files | read + grep, trunk `912b137`, 2026-12-09 |
| The underlay blip's carrier (the flow's own `_SoundFx`, `$_SoundFx` under the flow scene root) | code | `scenes/menus/main_menu/main_menu_game_flow.gd` (`_sfx` handle, `_r6_move_sfx`), `scenes/menus/main_menu/main_menu.tscn` (`_SoundFx` node placement) | read, trunk `912b137`, 2026-12-09 |
| The chain shape's demonstration (same `effect()` route, delivered on the shell) | code | `scenes/menus/menu_shell/menu_shell.gd`, `sfx()`; `audio/SoundFx.gd` | read, trunk `912b137`, 2026-12-09 |
| The options surface's own navigation sound (the 3.x-carried designed move sound, excluded in §2: `inc_value()`, `update_buttons()` `sfx()` calls) | code | `scenes/menus/options/options_menu.gd` (`inc_value`, `update_buttons`) | read + grep, trunk `912b137`, 2026-12-09 |
| Session observation (sounds on scroll, both surfaces) | session evidence | 2026-12-09 live dev-review session, reported 06:30-06:32 UTC filing | the filed records #65/#66 |

## 8. Cost Frame

- SC-1 / SC-2: acting — one committed runner run each (headless, private
  sink, captured WAV): machine minutes + one test's authoring; skipping — a
  silent-scroll regression ships to every player on the about/how-to-play
  surfaces with no detection at merge.
- SC-3: acting — rides the same runner session (one extra assert block);
  skipping — the fix can silently strip the designed main-menu move sound
  (the #46 R-6 regression class regressing) undetected.

## 9. Edge Cases

| Condition | Expected behavior | Resolution |
|---|---|---|
| Wrap-around cycling (the navigator's `posmod` wrap at the list edges while a sub-menu is up) | No blip on any move, including the wrap step (suppression is per-move, not per-position) | covered by SC-1/SC-2's full-traversal drive |
| Sub-menu exit (`btn_select` → the loader-routed main-menu edge replaces the scene) | The gate releases with the flow; the fresh main menu's boot focus blips nothing (#53 R-4 boot-focus discipline unchanged) | verified under SC-3's presented-surface control plus the gate's life tied to the sub-menu state |
| Rapid successive up/down presses (axis bounce) | Still zero playback: the gate is stateless in time (keyed on sub-menu presence), not on event rate | covered by the traversal drive's frame-by-frame stepping |
| Other sub-menu instances (options) presenting the same underlay | The gate covers them by construction (one flow file); the options instance is not separately verified (Not Included) | named in §2 |
| Gamepad vs keyboard scroll input | Same custom action path, same gate — both map to zero playback | covered: the drive uses the actions, not raw events |

## 10. Completion gate

Every success criterion (SC-1, SC-2, SC-3) passes before this deliverable is
complete; partial implementation is not permitted.
