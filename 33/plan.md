# PLAN — #33 P4: presentation + template wiring

## Goal

Wire the conversion's presentation layer onto the consumed Maaacks template
framework in `mukunum-akisuwok-mayuk/`: the game's `Main.tscn` becomes the
loaded game scene behind the template entry's play path via `SceneLoader`,
menu↔game transitions route the loader, menu↔menu edges become loader-navigated
standalone scenes with the corpus's signal contract preserved, the 11k-line
editor-icon theme retires from menu/HUD surfaces in favor of a game theme built
on the delivered `FontFile` fonts, music cycling rides `ProjectMusicController`,
OptionsMenu sliders persist through `GameSettingsClass`, the save-slot flow
feeds a play session, and `Main.gd`'s `idle_frame` await lands `process_frame`.
Implements the #33 spec's ten SCs.

## Execution surface

Repo: root repo (project tree under `mukunum-akisuwok-mayuk/`, tests in
`mukunum-akisuwok-mayuk/test/`). Branch: `feature/33-p4-presentation-template-wiring`
off fresh trunk. Engine files are authored exclusively through the `gdmcp` CLI
(#31 mandate) against the launched editor; behavioral instruments run through
`scripts/run-tests.sh` (root wrapper — the sanctioned build framework); derived
views checked by `scripts/check_migration_doc.py --sc1 --sc2 --sc3 --prose`. Baseline:
run-tests green 20/20 this session.

## Items (one per SC)

1. **SC-9 — `idle_frame` lands `process_frame`.**
   Deliverable: `main/Main.gd` `event_select` awaits `get_tree().process_frame`.
   RED: gdUnit close-path scenario asserts the close/back path completes
   with `process_frame` — current code references the removed `idle_frame`
   member (witnessed 2026-12-03), so the close/back path errors at runtime.
   GREEN: one-line swap.
   Tier mark: the item authors `test/P4WiredLoopProbe.gd` (gdUnit suite) whose
   first scenario is the close/back-path runtime check — tier: regression
   (default-run); later items extend this suite.
   Instrument: the close-path scenario through `scripts/run-tests.sh` exit 0.

2. **SC-4 — editor-icon theme retires from menu/HUD surfaces.**
   Deliverable: new `themes/game-theme.tres` (type Theme, 4.x `format=3`,
   carrying the delivered `fonts/CherokeeHandone-*.tres` `FontFile`
   resources and the corpus's style boxes); `ui/menus/BaseMenu.tscn` and
   `ui/hud/PlayerHud.tscn` re-point their `theme` from
   `menu-theme.tres` to `game-theme.tres`. `themes/menu-theme.tres` keeps no
   menu/HUD ext-resource edge.
   RED: scripted scan over menu/HUD surfaces shows the `menu-theme.tres`
   ext_resource row present (fails) and asserts it absent; scan also asserts
   zero `DynamicFont`/`DynamicFontData` tokens on those surfaces.
   GREEN: the theme build + two re-points (gdmcp-authored).
   Instrument: scan script (exit semantics: 0 = no 3.x tokens/theme rows,
   nonzero otherwise) + headless render via the launch editor/gdmcp.

3. **SC-5 — track cycling rides `ProjectMusicController`.**
   Deliverable: `main/Music.gd` playback routes through
   `ProjectMusicController`'s player API on the `Music` bus
   (`channel.bus = ProjectMusicController.audio_bus`; cycling feeds the
   controller's `music_stream_player`); game-side sfx unchanged on the game
   bus structure with `ProjectUISoundController` present.
   RED: gdUnit scenario (`test/P4WiredLoopProbe.gd`) seeds a track list,
   cycles, asserts the active player's bus is `Music` and the stream advanced
   per corpus cycle logic — currently `Music.gd` hardcodes bus and never
   touches the controller, so RED fails on the bus/controller assertion.
   GREEN: the Music.gd adaptation.
   Tier mark: regression (new suite, default-run tier).
   Instrument: `scripts/run-tests.sh` scenario exit 0.

4. **SC-2 — loader routing; FadeOutIn confined to in-game sites.**
   Deliverable: menu↔game edges route `SceneLoader.load_scene`:
   StartMenu `play_game` → loader loads `SelectGameSlot.tscn`;
   SelectGameSlot `start_level` → loader loads `main/Main.tscn`;
   Main's quit/return-to-menu path → loader loads `main_menu`/StartMenu;
   each sub-menu's `main_menu` signal → loader loads StartMenu.
   `FadeOutIn` remains only on the level `load_level` flow and pause/close
   paths. Session intent (slot/level/score) crosses the loader boundary via a
   static request holder on the corpus side resolved by `Main.gd._ready`.
   RED: scripted scan asserts zero `FadeOutIn` references on the menu
   navigation path and every menu↔game edge names `SceneLoader.load_scene`
   — current code fails (fader in `show_ui`).
   GREEN: the navigation rewrite above.
   Instrument: scan script exit 0 + item 6's probe for behavior.

5. **SC-1 — Main.tscn behind the template entry.**
   Deliverable: `run/main_scene` stays the template `main_menu`;
   `AppConfig.game_scene_path` = `res://main/Main.tscn`; template play path
   reaches Main through `SceneLoader`; Main's return-to-menu reaches the
   template main_menu/start menu through the loader.
   RED: gdUnit probe boots `main_menu`, drives play, asserts the current
   scene ends as Main (SceneLoader completion) — fails before wiring.
   GREEN: AppConfig scene-path binding + item 4's routing.
   Tier mark: regression (`test/P4WiredLoopProbe.gd`).
   Instrument: `scripts/run-tests.sh` exit 0.

6. **SC-3 — menu family stands alone on the loader flow, signals preserved.**
   Deliverable: StartMenu/SelectGameSlot/OptionsMenu/HowToPlay/AboutMenu
   become standalone navigable scenes (their `BaseMenu` signal contract intact;
   `main_menu` returns to StartMenu; no 3.x-only framework rows — string
   `connect(signal, object, method)` signatures gone from menu carriers);
   menus render headless.
   RED: scan shows 3.x `connect`-string rows in menu carriers (present
   today) → fail; probe renders each menu scene headless without error →
   fails pre-rebuild.
   GREEN: menu-scene restructure (gdmcp-authored) + carrier sweep.
   Instrument: scan + probe scenarios exit 0.

7. **SC-6 — OptionsMenu sliders persist through GameSettingsClass.**
   Deliverable: OptionsMenu slider writes go through the corpus
   `GameSettingsClass` save surface (values survive a menu reopen/reload
   step); the recorded game bus volume application stays.
   RED: probe sets sliders, frees/reopens the menu (and re-reads
   `user://global-settings.json`), asserts persisted values — fails before
   the write path moves.
   GREEN: OptionsMenu binds writes through GameSettingsClass.
   Tier mark: regression.
   Instrument: `scripts/run-tests.sh` exit 0.

8. **SC-7 — save-slot selection feeds a play session.**
   Deliverable: SelectGameSlot selection writes the game's GameSlot file
   content per its own flow and the play session (loader-loaded Main) starts
   from the selected slot (request holder consumed by Main).
   RED: probe selects a slot, asserts `user://{slot}.json` content and that
   Main's world state reflects the selection — fails before item 4/5 wiring.
   GREEN: rides items 4–6 (routing, entry, standalone slot scene) + the
   selection write path.
   Tier mark: regression.
   Instrument: `scripts/run-tests.sh` exit 0.

9. **SC-8 — HUD clean on the wired loop.**
   Deliverable: `ui/hud/PlayerHud` carries no 3.x-era member forms (string
   `connect` signatures, removed-API members); the HUD-attached loop
   (menu → play → level → HUD) completes clean.
   RED: HUD sweep scan (zero 3.x rows) + loop scenario asserts HUD attach and
   signals fire over the wired flow — fails where 3.x rows or attach errors
   exist.
   GREEN: HUD member sweeps + item 5 loop.
   Tier mark: regression.
   Instrument: scan + `scripts/run-tests.sh` exit 0.

10. **SC-10 — derived views re-derive, checker green.**
    Deliverable: `docs/migration/roadmap.md` markers (`P3 delivered`/PR #32;
    `P4 delivered`/#33 + PR number), phase graph P4 ticket cell, root
    `ROADMAP.md` rows (#30 delivered/PR #32 row, staging narrowed to P5,
    #33 delivered row), checker green all modes + prose claims clean.
    RED: `scripts/check_migration_doc.py --sc1 --sc2 --sc3 --prose`
    fails against the un-updated rows.
    GREEN: doc edits (non-engine files — plain edit allowed).
    Instrument: the checker, exit 0, cited in the report. (Amended during
    implementation: the instrument is the spec's own invocation
    `--sc1 --sc2 --sc3 --prose` — the `--ticket 33` variant fails an
    SC-3 assertion keyed to the #24 record title, a checker design the
    ticket-scoped variant cannot satisfy; no-revision verdict otherwise.)

## Dependency order

1 (idle_frame) and 2 (theme) are leaves — any order; 2 precedes 6/9 (menus/HUD
theme re-point rides the rebuilt scenes). 3 precedes 6 (menu base uses music
playback through the controller). 4 + 5 are the loader core (4 precedes 5's
probe assertions, which exercise the entry route); 6 builds on 4/5; 7 rides 6;
8 rides 4/5/6 (selection can only drive loader-loaded Main after 4/5, on the
standalone slot scene of 6); 10 is last (needs delivered rows + PR number for the delivered
marker).

## Traceability

| Item | SC |
|---|---|
| 1 | SC-9 |
| 2 | SC-4 |
| 3 | SC-5 |
| 4 | SC-2 |
| 5 | SC-1 |
| 6 | SC-3 |
| 7 | SC-6 |
| 8 | SC-7 |
| 9 | SC-8 |
| 10 | SC-10 |

## Verification summary

Authored tests: `test/P4WiredLoopProbe.gd` (items 3, 5, 6 render, 7, 8, 9) —
tier: regression (default-run). All ten SCs verify through executed
instruments: gdUnit scenarios via `scripts/run-tests.sh` (behavioral),
scripted scan scripts (structural), `check_migration_doc.py` (derived views).
Cycle-time runs: per-item smoke + regression on the changed tier; PR-check
runs the full default tiers + `pr-validation` (the probe suite against the
ticket's SC set). Heavy tiers: none.

## Status boundary

No status fields here; implementation state lives in the pipeline and the
issue's validation record.
