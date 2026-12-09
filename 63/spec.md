# BUG REPORT — the settings page stacks menu audio instances over each other

**Filed:** 2026-12-09 (the live dev-review session's findings, reported by the developer)
**Remote:** https://github.com/Brothertown-Language/mukunum-akisuwok-mayuk/issues/63
**State:** filed — awaiting triage (triage owns the work-entry conversion or routing verdict)
**Observed on:** trunk `5d57014` (post-#52 presentation merge), the 2026-12-09 live-display dev-review session

## Problem

The developer: "the menu audio on the settings page sounds like many many instances are being played over top each other." Opening the Options page layers multiple audio instances over the running menu stream instead of replacing it.

The review session's console corroborates audio-path churn: repeated `ERROR: Playback can only happen when a node is inside the scene tree` rows from the maaacks music controller (`res://addons/maaacks_game_template/base/nodes/autoloads/music_controller/music_controller.gd`) fired on each sub-menu open — 7 instances in the session, two of them on the Options open (the `play` → `_play_and_fade_in` → `_blend_and_connect_stream_player` → `play_stream_player` → `play_stream` → `_play_track` → `main/Music.gd` → `menu_shell.gd` `menu_music` path).

## Scope

The options menu surface (`mukunum-akisuwok-mayuk/scenes/menus/options/`) and the shared menu-audio path it drives (`res://main/Music.gd` → the maaacks music controller autoload); triage confirms the root cause's actual location.

## Requirements (as filed — conversion owns their spec form)

- R-1: The options (settings) page SHALL carry at most one menu audio stream at a time — opening the page never stacks additional instances over the running stream.
- R-2: The fix's verification instrument is pinned at spec conversion (triage owns the instrument).

## Impact

Player-facing and audible every session that opens Settings. Adjacent surfaces (how-to-play, about, slot select) share the same `menu_music` entry path and may exhibit the same stacking; triage checks them under this report's root cause.

## Evidence

- Observed live during the 2026-12-09 dev-review session; its console rows carry the playback-error lines above.

## User Intent / Original Prompt

- "bug reports. they need to be filed for triage."
- "the menu audio on the settings page sounds like many many instances are being played over top each other."
