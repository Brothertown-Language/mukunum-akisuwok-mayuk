# #51 item 4 — the checker's batch update

Edits: MENU_HUD_SURFACES re-listed over the live trees (the menu family's scenes/menus forms + scenes/hud/player_hud.*); the scan_sc8 segment resolver re-pointed (scenes/hud/player_hud.gd); the router_needed keys over the live trees (slot_select.gd + Main.gd — the StartMenu row dropped, deleted by #50); the scan_sc4 theme-file row re-pointed (game_theme.tres — the crash-bound old form the round-1 finding named); the FAIL-message literal swept.

Gates:
- python3 scripts/check_p4_presentation.py --sc4 --sc2 --sc8 → "OK: selected P4 structural gates pass" exit 0 (pre-edit the run CRASHED: FileNotFoundError on ui/menus/BaseMenu.gd)
- the old-path token sweep over the checker: ui/hud=0, the segment form=0, ui/menus/=0, StartMenu=0
- repo-wide sweep: ui/hud/PlayerHud rows over *.gd|*.tscn|*.py (+project.godot) = 0 (cache/store excluded)
