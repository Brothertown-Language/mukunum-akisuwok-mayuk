# P1 discovery record — converter scratch conversion + loadability (Item 3)

Executed 2026-12-03 under the vendored 4.7-stable binary (5b4e0cb0f); scratch at
/tmp/opencode/p1-scratch (full source tree: 3.x project.godot + corpus).
Evidence sources: converter-validate-scratch.txt (dry-run listing, exit 0,
203 files checked), converter-convert-scratch.txt (exit 0; 202 converted,
1 not converted), scratch-import-loadability.txt (converted-scratch
`--headless --import` capture, exit 0 with recorded error-class inventory),
input-converted.txt (the converted [input] section).

## What 4.7 actually loads (the research card's gap rows, answered)

- **TileMap/TileSet loadability**: the converted 3.x TileMap node rows and
  `levels/Tiles1.tscn` TileSet parse under 4.7 — zero import errors name
  levels/*.tscn — the converter provably does nothing for TileMap/TileSet
  (its rename maps carry no rows for them) and the deprecated-but-present
  classes load as-is. **P2's seam input: no loadability blocker; the
  TileSet rebuild works from parsed 3.x data.**
- **DynamicFont .tres**: the converter renames `DynamicFont`→`FontFile` and
  `DynamicFontData`→`FontFile`; the converted font .tres files parse with
  zero import errors naming fonts/*.tres (silent property loss is the
  expected form — P4 rebuilds fonts from the .ttf per the roadmap).
- **menu-theme.tres (6.8 MB)**: exceeds the converter's default 4096 KB
  file limit and is skipped (the one unconverted file). It stays 3.x content
  + format=2 header until P4's template-theme rebuild owns it; the format
  upgrade item (save-upgrade pass) still lifts its header to current.
- **.import sidecars**: the converter errors per-file ("not supported") on
  3.x sidecars and continues — benign, recorded; 4.x regenerates sidecars on
  the documented reimport flow.

## Converter behavior observed (basis for the mapping table)

- Auto renames confirmed at scale: margin→offset (356 rows), pool-array→
  Packed*Array, Sprite→Sprite2D, Texture→Texture2D, DynamicFont(D)→FontFile,
  cast_to→target_position, pause_mode→process_mode, bbcode_text→text,
  contacts_reported→max_contacts_reported, color names→SCREAMING_CASE,
  rad2deg/linear2db→to-forms, `empty()`→`is_empty()` and
  `parse_json`→JSON.new()/parse()/get_data() as FULL-LINE rewrites (the
  2026-12-02 research card recorded these as manual renames — observed
  behavior supersedes the card's claim; the residue scan arbitrates).
- Input-event migration: property renames (alt→alt_pressed, shift→
  shift_pressed, control→ctrl_pressed, meta→meta_pressed, scancode→keycode,
  physical_scancode→physical_keycode), key-code value recodes
  (16777231→4194319, 16777233→4194321, 16777232→4194320, 16777234→4194322,
  16777221→4194309, 16777217→4194305), and joypad button-index remaps
  (14→13, 15→14, 12→11, 13→12, 10→4, 11→6) — **a class the research card
  had not recorded; the map carries it**.
- Deadzone values carried verbatim (0.5 throughout, source == converted) —
  the "deadzone defaults" trap concern resolves clean.
- Project-settings conversions applied: viewport/override keys,
  vsync_mode key (but the `false` BOOL survives on the enum key — manual
  value fix to 0), defaults/* environment keys; unconverted survivors
  recorded: `window/size/fullscreen=true` (bool key has no 4.x home —
  manual mode-enum mapping), `vsync_via_compositor=true` (manual drop),
  `quality/driver/fallback_to_gles2=true` (manual drop),
  `2d/snapping/use_gpu_pixel_snap` + `quality/2d/use_pixel_snap` (manual
  snap-key mapping), `quality/intended_usage/framebuffer_allocation` and
  the whole 3.x-shaped `importer_defaults` texture block (manual
  reconciliation to the 4.7 importer's option names), GLES2-era
  `vram_compression/import_etc` (path rename to
  `rendering/textures/vram_compression/import_etc`).
- Scene-format headers: the converter text-transforms only — converted
  files still carry `format=2` headers (LevelMap, Tiles1, Player, fonts,
  theme observed). The format upgrade (Item 7) rides its own save-upgrade
  pass, not the converter.

## Script parse-error inventory (import probe) + dispositions

The import parses every registered global class; the failures root-cause to
twelve fix sites across twelve files plus one settings posture row:

1. Utils.gd:31 + EnemySparklingFireball.gd:24 — `Array/PackedVector2Array
   .remove()` → `remove_at()` (mechanical rename; a roadmap P3-named rename
   class applied early to meet the loadability bar).
2. Consts.gd:14–15, Main.gd + GameSlot.gd + GameSettingsClass.gd — `File` →
   `FileAccess` (3.x class + instance-open shape → 4.x static-open shape;
   save-slot logic's parse-blocking conversion ahead of P4's save work, the
   save-logic redesign stays P4's).
3. Main.gd:24, 29 — MainLoop notification constants: 3.x
   NOTIFICATION_WM_QUIT_REQUEST → 4.x NOTIFICATION_WM_CLOSE_REQUEST
   (WM_GO_BACK_REQUEST verified against the engine at fix time).
4. Main.gd:81 — `KEY_PERIODCENTERED`: 4.x Key enum rename (exact name
   verified against the engine at fix time).
5. BaseMenu.gd:8 `var size`, HowToPlay.gd:8 `var position`, PlayerHud +
   FadeOutIn members — script members shadowing Control natives → renamed
   members (scene-property bindings checked before each rename; recorded).
6. FadeOutIn.gd:13, OptionsMenu.gd:9, LevelMap.gd:230 — signal/name
   collisions (function/variable vs signal) → the non-signal entity renamed
   with in-corpus callers updated (call sites recorded).
7. Music.gd:21 `channel.process_mode=false` — 3.x bool→enum by intent
   (false → PAUSE_MODE_STOP → 4.x PROCESS_MODE_PAUSABLE, name-parity per
   the research card's enum rule).
8. PlayerFireball.gd:29 + FadeOutIn.gd set_visible + others —
   native-method-override warnings treated as errors → settings posture row
   gdscript/warnings/native_method_override=1 (warn) recorded in the
   mapping table (parity with the 3.x corpus's intentional shadow wrappers;
   the engine-side dispatch difference is documented 4.x behavior).
9. **PlayerFireball.gd:14 `mode = MODE_CHARACTER` — the trap-row-6 design
   surface.** No 4.x parse form preserves the 3.x character-mode semantics;
   any substitution would make P1 the author of P3's design decision.
   Adjudication (blocker-first re-evaluation pass, 2026-12-03): the line is
   parse-unblocked by a recorded provisional — the line commented out with
   a P3-supersede marker carrying the 3.x literal — NOT a replacement
   design; Player.gd:39's `set_deferred("mode", RigidBody2D.MODE_CHARACTER)`
   parses (runtime residue, unchanged). P3's spec owns the replacement for
   both sites; the residue scan's MODE_CHARACTER class carries both, so the
   P3 checklist never loses the surface. The provisional resolves the parse
   block (the import error had to go) without designing the fireball's 4.x
   motion — the recorded ground for "never silently": the choice, its
   grounds, and its expiry are in this record, the validation record, and
   the scan report.
10. The 35 `!global_classes.has(p_class)` and dependent-file compile-cascade
    errors are downstream of the parse failures above and clear with them.

## P4 seams learned

- The 11 `theme_override_fonts`-class renames show Label font properties
  converting; the font .tres load with property loss (rebuild from .ttf at
  P4 stands); the menu theme's 3.x content is a P4 rebuild input.
