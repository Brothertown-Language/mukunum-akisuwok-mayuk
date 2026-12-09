# PLAN — #65 Sub-menu scroll stays silent (absorbs #66)

Source spec: `.issues/65/spec.md` (validation round 4: PASS, fresh-context
ses_da4240518ffeXf3LvQ2G0SKfgz). Branch: `feature/65-submenu-scroll-silent`,
base tip `e4d365a` (verified == origin/main; no registered submodules).

## Goal

Suppress the main-menu flow's UI move-sound layer while a sub-menu is
presented, so scrolling the about and how-to-play surfaces emits no sound;
the presented main menu's own move sound persists.

## Execution surface

- Edit target: `mukunum-akisuwok-mayuk/scenes/menus/main_menu/main_menu_game_flow.gd`
  (the flow's sole UI sound layer, `_r6_move_sfx`) — gdmcp-only authoring.
- Test target: `mukunum-akisuwok-mayuk/test/SubMenuScrollSilentTest.gd`
  (gdUnit4, `GdUnitTestSuite`) — gdmcp-only authoring, `.uid` tracked.
- Instrument (all items): committed headless runner
  `bash scripts/run-tests.sh` from the repo ROOT (PulseAudio binding #53,
  per-run audio capture #60); SC output + captured WAV = executed evidence,
  never prose recall.
- Tests ride the maaacks overlay presentation the flow drives
  (`_open_sub_menu_deferred`), matching the #63 test precedent
  (`MenuAudioOneStreamTest.gd`, pr-validation tier).
- Shared test machinery: `_drive_scroll_cycle(present: String)` presents the
  named surface through the menu flow (instantiate `main_menu.tscn`, add to
  tree, wait, call `_on_how_to_play_button_pressed()` /
  `_on_credits_button_pressed()`, wait out the swap-fade window), then
  drives the custom `up`/`down` actions (`Input.action_press` /
  `action_release` alternated with `await get_tree().physics_frame` — the
  flow's `_physics_process` underlay navigator is the reported mechanism)
  across a traversal covering wrap-around cycling; per frame it samples
  (a) Fx-path playback-start events on any SoundFx player in the tree
  (`bus == "Fx"`), (b) the Fx bus peak
  (`AudioServer.get_bus_peak_volume_left_db`) against the silence floor.

## Items — one per SC

**Item 1 — SC-1 (how-to-play scroll produces zero Fx-path sound).**
- **Deliverable:** `SubMenuScrollSilentTest.gd` +
  `test_how_to_play_scroll_is_silent` (behavioral, tier: pr-validation —
  marked in the file header).
- **RED:** run it against trunk: the underlay blips per scroll grab, so the
  zero-playback / floor-peak assertions FAIL — executed in the runner
  output, never assumed.
- **GREEN:** the item-4 gate change flips this test to pass.
- **Instrument:** runner run output (assertion rows) + run's captured
  `audio_capture.wav` carrying no blip over the sequence.

**Item 2 — SC-2 (about scroll produces zero Fx-path sound).**
- **Deliverable:** `test_about_scroll_is_silent` in the same suite
  (behavioral, tier: pr-validation).
- **RED:** same trunk run as item 1: FAIL on trunk for the one mechanism.
- **GREEN:** the item-4 gate change flips this test to pass.
- **Instrument:** same as item 1.

**Item 3 — SC-3 (the main menu's own move sound persists — the gate never
fires on the presented surface).**
- **Deliverable:** `test_main_menu_move_sound_persists` in the same suite
  (behavioral, tier: pr-validation): with the main menu presented and no
  sub-menu, drive the same `up`/`down` moves across the five entries and
  assert the move sound FIRES (playback-start on the Fx path per move).
- **RED:** none — SC-3 is a preservation criterion, the trunk state already
  satisfies it, so a failing RED is structurally impossible; this item is
  the instrument-validity negative control (it must PASS on trunk before
  the gate change — a failure means the instrument, not the code) and the
  post-GREEN regression fence.
- **GREEN:** the item-3 test holds PASS through the gate change.
- **Instrument:** runner run output at both checkpoints.

**Item 4 — SC-1 + SC-2 + SC-3 delivered state (the GREEN change both items
1–2 wait for and item 3 fences).**
- **Deliverable:** in `main_menu_game_flow.gd` `_r6_move_sfx()`: early-
  return while `sub_menu != null` (the flow's own sub-menu presentation
  state; the template's `sub_menu` var — no new state machine). Gates both
  reported surfaces and every other sub-menu instance (options, credits/
  about) by construction. `.uid` payload for any new file rides the same
  commit.
- **RED:** items 1–2's authored runs against trunk (executed before this
  edit) are this change's RED state.
- **GREEN:** with the gate in, one runner run of the full new suite:
  SC-1/SC-2/SC-3 all PASS.
- **Instrument:** same runner run; `bash .agents/scripts/validate-assets.sh`
  and the pre-commit hook chain at commit time.

## Dependency order

1 → 2 → (3 parallel to 1–2, same suite file, same trunk RED run) → 4:
items 1–2 precede item 4 because the gate's effect is only demonstrable
against authored failing assertions (RED observed on trunk before the
change); item 3 runs in the same trunk run as 1–2 to establish the
negative control's validity before the change touches the sound path;
item 4 is last because it is the change the authored assertions verify,
and its run re-verifies the delivered state of all three SCs before the
commit.

## Traceability

| Item | SC (spec §4) |
|---|---|
| 1 | SC-1 |
| 2 | SC-2 |
| 3 | SC-3 |
| 4 | SC-1, SC-2, SC-3 |

No untraceable items. Out of scope (spec §2): options-surface designed move
sound; navigation behavior; slot-select; #63 menu-music class.

## Verification summary

Committed headless gdUnit runner, from repo ROOT, two checkpoints (trunk RED
run carrying items 1–3; post-gate GREEN run carrying all four); SC output +
captured WAV = the executed artifacts; never prose recall.
