# #51 item 1 — the migration batch (gdmcp execute_editor_script, 2026-12-08)

Steps' returned output (execute_editor_script, all markers present; success:true):
- step1 ok: scene 10546B, script 1702B, uid 'uid://bbwf7s24yvnkd' (read from ui/hud)
- step2 ok: wrote res://scenes/hud/player_hud.tscn (10551B); menu-theme row absent=true; game_theme present=true
- step3 ok: script written; class_name retained=true
- step4 ok: Main.tscn now references scenes/hud=true; old refs=false
- step5 ok: res://ui/hud/PlayerHud.tscn=true, PlayerHud.gd=true, PlayerHud.gd.uid=true (deleted)
- step6 rescan (the async return cut the output; the follow-up verify batch carried the FINAL rows)

The follow-up verify batch (12 rows, success:true): new tree exists; old tree gone; stylebox retained; scene uid retained; game_theme present; no menu-theme; Main re-pointed, old=false.

Editor console: no error-level rows (the log filter surfaced Info only).

Tree state at gate: M main/Main.tscn; D ui/hud/PlayerHud.{gd,gd.uid,tscn}; new scenes/hud/{player_hud.tscn,player_hud.gd,player_hud.gd.uid}.

SC-1 gates (repo-root):
- find scenes/hud → the three files; find ui/hud PlayerHud* → zero rows (vacated)
- two-step binding: ext row id="2_qhbjo" carries game_theme.tres+uid fehfkeagche4; the Control's row 35 theme = ExtResource("2_qhbjo") resolves to game_theme; zero menu-theme rows
