# P1 reconciliation record — the executed parse-fix pass (Items 7–9)

Executed 2026-12-03 against the converted landing corpus after the import
reconciliation inventory (discovery-record.md) pinned the failure sites.
Result: the landing import runs exit 0 with ZERO script/parse errors
(`import-reconciliation-run.txt`, `import-final-run.txt`).

| # | Site | Fix | Basis |
|---|---|---|---|
| 1 | scripts/Utils.gd:31 `list.remove(ix)` | `remove_at(ix)` | 4.x Array API; a roadmap P3-named rename class applied early to meet the loadability bar |
| 2 | enemies/EnemySparklingFireball.gd:24 `world_path.remove(0)` | `remove_at(0)` | same (PackedVector2Array) |
| 3 | scripts/Consts.gd _init `File.new()+open` | `FileAccess.open(path+"/plist.txt", FileAccess.READ)` | 4.x static-open shape; eof_reached exists in 4.x (engine doctool dump) |
| 4 | main/Main.gd addControllerMappings | `FileAccess.open` + null guard (return) | same; the guard preserves the 3.x open-failure path (no mapping added) |
| 5 | main/Main.gd:81 `KEY_PERIODCENTERED` | `event.keycode = 183` | the 3.x KeyList middle-dot value verified against the live 3.6 docs (183); the 4.7 Key enum carries no named constant for it (doctool dump — no KEY_CENT / KEY_PERIODCENTERED) |
| 6 | main/Main.gd:24 `MainLoop.NOTIFICATION_WM_QUIT_REQUEST` | `Node.NOTIFICATION_WM_CLOSE_REQUEST` | 4.x Node notification (verified in the 4.7 doctool dump; MainLoop carries no WM_CLOSE) |
| 7 | main/Main.gd:29 `MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST` | `Node.NOTIFICATION_WM_GO_BACK_REQUEST` | same name on 4.x Node (verified) |
| 8 | ui/menus/OptionsMenu.gd `master_volume` var | renamed `master_volume_bar` (uses + Main.gd:154's read) | 4.x forbids var/signal name collision; the SIGNAL keeps its name (Main.gd:150 connects it) |
| 9 | nodes/FadeOutIn.gd `func transition_mid()` | renamed `emit_mid_point()` + `nodes/FadeOutIn.tscn`'s animation method track string | same collision rule; the scene's method track is the only caller |
| 10 | levels/LevelMap.gd `func next_level()` | renamed `on_portal_entered()` + the string-resolved connect target (`Callable(self, "next_level")`) | collision with `signal next_level(level)` (Main.gd/World.gd connect the signal — unchanged) |
| 11 | ui/menus/BaseMenu.gd `var size:Vector2` | renamed `screen_size` (in-file use at _ready) | shadows Control.size in 4.x; script-local member (no scene binding uses it) |
| 12 | ui/menus/HowToPlay.gd + AboutMenu.gd `var position:float` | renamed `scroll_pos` (in-file uses) | shadows Control.position; script-local (the discovery log's two position-redefined sites) |
| 13 | player/PlayerFireball.gd:14 `mode = MODE_CHARACTER` | commented with a P3-supersede marker carrying the 3.x literal | no parseable 4.x form preserves character-mode semantics; the replacement design is P3's (trap row 6); Player.gd:39's `set_deferred("mode", …)` parses and stays as runtime residue — both site sit in the residue scan's MODE_CHARACTER class |
| 14 | main/Music.gd:21 `channel.process_mode=false` | `PROCESS_MODE_PAUSABLE` | 3.x pause_mode=false = PAUSE_MODE_STOP (stop when paused) -> the 4.x enum by name parity (the card's compare-enum-names rule) |
| 15 | scripts/classes/GameSlot.gd save()/load() + GameSettingsClass.gd | `FileAccess.open` static + null guards (the load-side guard routes to the recorded BLANK-SAVE branch when the open fails) | 4.x static-open; close()/eof_reached() exist in 4.x (doctool dump); the failure-path disposition is recorded here |

Import-side observations recorded with the run outputs: the import's
exit-teardown lines (495 leaked instances / 10 resources still in use) are
engine-shutdown accounting — they name no corpus path; the zero-fail bar's
corpus-path condition holds on both captures.

## Boot-level extension (round 2 — the suite boot parses deeper than import)

The suite's project boot (Item 10's probe) compiles the full dependency load
the import-level pass could not reach; four more root causes carried the same
fix classes:

| Site | Fix | Basis |
|---|---|---|
| ui/menus/OptionsMenu.gd fx_volume/music_volume vars | renamed fx_volume_bar / music_volume_bar (uses + Main.gd's reads) | same var/signal collision rule as master_volume |
| scripts/classes/HowToPlayText.gd + AboutTextClass.gd append_file | FileAccess static forms (+ null guard -> the BLANK branch) | same File->FileAccess class |
| levels/LevelMap.gd load_level_tracks File.open | FileAccess static-open | same class |
| main/LevelMap.gd 9 `set_cell(x, y, id)` sites | `set_cell(0, Vector2i(x, y), id)` — the 4.x TileMap signature (layer 0 = the 3.x single layer) | the tile-id parameter is a recorded provisional: P2's TileSet rebuild owns the real tile-id mapping (the trap rows 1/7 class) |
| player/Player.gd:39 set_deferred("mode", RigidBody2D.MODE_CHARACTER) | commented with the P3-supersede marker (matching PlayerFireball) | the constant access is itself a compile error — both trap-row-6 sites carry the provisional; P3 owns the design for both |
