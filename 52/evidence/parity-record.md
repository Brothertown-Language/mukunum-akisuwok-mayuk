# The #52 parity record — the presentation point's display parity, executed (2026-12-09)

Executed per #52's R-4/SC-4 at the assembled chain (branch `feature/52-assembly-parity`, the tree carrying the aa0214e deletions and the #49/#50/#51 delivered parts). Read-backs are the live runtime-tree reads (`evaluate_runtime_expression`, the engine's own theme lookup at the presented nodes, routed session `PULSE_SINK=gdunit_capture`); liveness discipline: every probe item name's row liveness is established by (a) the stored-rows pair — the disk rows below match every read-back — and (b) the rendered pixels — each row names its demonstrating capture file (the stored-row ↔ live-read ↔ rendered-pixel loop). The `ThemeDB.get_default_theme()` direct query is sandbox-guarded in both the editor-script and runtime-expression contexts (both blocked; attempted 2026-12-09, session log) — the reader-set liveness rides the same ruling's rendered-pixels leg plus the returned-values-matching-stored-rows leg. A probe's returned value is never render evidence on its own; the captures are.

The site universes: #50's R-2 node enumeration (menu family) and #51's R-2 node enumeration (HUD); the pinned values consume #49's spec by reference.

## Stored-theme rows read from `mukunum-akisuwok-mayuk/themes/game_theme.tres` (2026-12-09)

`default_font_size = 96`; `Body/font_sizes/font_size = 48`; `HudHeader/constants/outline_size = 10`, `HudHeader/font_sizes/font_size = 64`; `HudOverlay/font_sizes/font_size = 128`; `HudScore/constants/outline_size = 12`, `HudScore/font_sizes/font_size = 96`; `Prompt/font_sizes/font_size = 64`; `RichTextLabel/font_sizes/normal_font_size = 64`; `SlotButton/font_sizes/font_size = 64`; `Title/font_sizes/font_size = 128`.

## The parity rows — one row per migrated text node

### The menu family (per #50's R-2 enumeration; 23 nodes)

| # | Node (site) | Role | Donor art value (from the read-only donor tree `../NumbersMaze.godot`) | Live read-back (2026-12-09 runtime) | Capture | Delta class |
|---|---|---|---|---|---|---|
| 1 | main_menu entry `TitleLabel` | Title (+ #50's designed 128 instance carrier) | 128 (`CherokeeHandone-128`, no spacing rows) + the title-bar stylebox | size 128, outline 0, stylebox serving `res://ui/menus/title-bar-style-box.tres` | `img-1080p-main-menu.png` | — (parity exact) |
| 2 | options `Settings` title | Title | 128 (`OptionsMenu` donor `CherokeeHandone-128`) + title-bar stylebox | size 128, outline 0, stylebox serving `res://ui/menus/title-bar-style-box.tres` | `img-1080p-options.png` | — (parity exact) |
| 3–12 | slot_select `slot_1`..`slot_10` (instances) | SlotButton ×10 | 64 (`CherokeeHandone-64`, spacing top +1 / bottom −8) | size 64 each (all ten) | `img-1080p-slot-select.png` | accepted: spacing-derived line-height shift (the 3.x compensation rows dropped) |
| 13 | slot_select `Select` hint | Prompt | 64 | size 64; ink black | `img-1080p-slot-select.png` | accepted: spacing-derived line-height shift |
| 14 | slot_select `Erase` hint | Prompt | 64 | size 64; ink black | `img-1080p-slot-select.png` | accepted: spacing-derived line-height shift |
| 15 | how_to_play `Exit` prompt | Prompt | 64 (`HowToPlay` donor `CherokeeHandone-64`) | size 64 | `img-1080p-how-to-play.png` | accepted: spacing-derived line-height shift |
| 16 | how_to_play `Scroll` prompt | Prompt | 64 | size 64 | `img-1080p-how-to-play.png` | accepted: spacing-derived line-height shift |
| 17 | how_to_play `bbcode` body | The `RichTextLabel` type-row surface | `custom_fonts/normal_font` = 64 + black | `normal_font_size` 64, `default_color` black | `img-1080p-how-to-play.png` | accepted: spacing-derived line-height shift |
| 18 | about `Label` (credit body) | Body | 48 (`CherokeeHandone-48`, no spacing rows) | size 48, ink black | `img-1080p-about.png` | — (parity exact) |
| 19 | about `Exit` prompt | Prompt | 64 | size 64 | `img-1080p-about.png` | accepted: spacing-derived line-height shift |
| 20 | about `Scroll` prompt | Prompt | 64 | size 64 | `img-1080p-about.png` | accepted: spacing-derived line-height shift |
| 21–23 | options `Instructions_1`..`Instructions_3` | Prompt ×3 | 64 (`OptionsMenu` donor `CherokeeHandone-64`) | size 64 each, ink black | `img-1080p-options.png` | accepted: spacing-derived line-height shift |

### The HUD (per #51's R-2 enumeration; 9 nodes)

| # | Node | Role | Donor art value | Live read-back | Capture | Delta class |
|---|---|---|---|---|---|---|
| 24 | `TL` | HudHeader | 64, 3.x outline `outline_size = 3` ring (`CherokeeHandone-64-outlined`, spacing −4/−10, black outline) | size 64, `outline_size` 10, outline color black | `img-1080p-hud-gameplay.png` | accepted: the outline-metric row (the 3.x ring ≈½-requested-size vs the 4.x stroke; #46's tuned values land the source's ~3px solid ring; the ring match is the capture's demonstration) + spacing-derived line-height shift |
| 25 | `Challenge` | HudHeader | 64, 3.x ring 3 | size 64, `outline_size` 10, black | `img-1080p-hud-gameplay.png` | accepted: the outline-metric row + spacing shift |
| 26 | `Score` | HudScore | 96, 3.x ring 4 (`CherokeeHandone-96-outlined`, spacing −10/−18) | size 96, `outline_size` 12, black | `img-1080p-hud-gameplay.png` | accepted: the outline-metric row + spacing shift |
| 27 | `Paused` (overlay label) | HudOverlay | 128, no ring (the donor's `CherokeeHandone-128-outlined` carries no `outline_size` row and no spacing rows) | size 128, `outline_size` 0 | `img-1080p-hud-paused.png` | — (parity exact) |
| 28–32 | `Instructions_1`..`Instructions_5` | Body ×5 | 48 (`CherokeeHandone-48`, black ink, no spacing rows) | size 48 each, ink black | `img-1080p-hud-gameplay.png` | — (parity exact ×5) |

Row count: 32 (23 menu-family + 9 HUD). Every node of #50's and #51's R-2 node enumerations carries exactly one row; no additional node row exists.

## The accepted delta rows (the design's accepted rows, per #49's record and the developer's "minor pixel size differences are in scope")

1. **The spacing-compensation delta (sites: rows 3–10, 13–17, 19–23, 24–26).** The 3.x `DynamicFont` resources compensated the 3.x renderer's line metrics with `extra_spacing_top/extra_spacing_bottom` rows; the 4.x one-font scheme drops them (`FontVariation` spacing exists but is deliberately unused per #49). Net effect: line-height and padding shifts of single-digit pixels per line box at the affected sites — minor pixel deltas accepted by the developer's directive.
2. **The outline-metric delta (rows 24–26).** The donor's outline lived on the font resources at 3.x raster semantics (`outline_size` 3 on the 64-outlined, 4 on the 96-outlined — the rendered ring ≈ half the requested size); the 4.x design carries #46's tuned `outline_size` 10 / 12 values, which land the source's ~3px / ~4px solid rings at the 4.x renderer. The captures demonstrate the ring match at the delivered state (#46 SC-13's pinned-shell grounds).
3. **The chrome-level accepted delta (one row, per #49's record): the `Button` focus-row uniformity.** #49's `Button` type row (`styles/focus` = the current focus-bar stylebox content) uniformizes the game's focus affordance across the template chrome — a small delivered-look delta across template chrome accepted in #49's record. Demonstrated by `img-1080p-main-menu.png` (the focused `Play Game` carries the orange focus bar) and `img-1080p-slot-select.png` (the focused slot 1). Not a parity failure: the designed uniformity.

No other delta exists: every row outside the accepted classes reads parity exact (size, ink, outline color, ring presence, and the two Title stylebox servicings).

## Instrument trail

- The read-backs: the live runtime-tree reads at the presented nodes (the presented-surface route: entry → options → about → how-to-play → slot select → in-game → paused; executed in the original 1080p suite session — its console trail `session-log-1080p.log` carries the runtime-probe rows; the frame set re-captured in the route-verified re-execution session — `session-server-evidence-1080p.txt`, `session-log-1080p-rerun.log`, the session WAV `session-audio-1080p.wav` (180.4 s, the re-run's routed capture through the drive cycle)). The read-back VALUES pair the stored-theme rows and the re-captured frames (the same compositions; the triple loop closes on the stored set).
- The probe items' API note: the `ThemeDB.get_default_theme().has_theme_constant(...)` direct query form does not exist at this engine version (the 4.7 `Theme` class carries no `has_theme_constant` method — the launcher console's `Invalid call. Nonexistent function 'has_theme_constant' in base 'Theme'` script errors record every attempt); the reader-set liveness rides the stored-row ↔ live-read ↔ rendered-pixel loop instead.
- The donor values: read live from `../NumbersMaze.godot` (read-only sibling) 2026-12-09 — `ui/menus/{StartMenu,SelectGameSlot,HowToPlay,AboutMenu,OptionsMenu}.tscn` + `ui/hud/PlayerHud.tscn` + `fonts/CherokeeHandone-*.tres` (the spacing/outline rows quoted in this record).
- The captures: `img-1080p-{main-menu,options,about,how-to-play,slot-select,hud-gameplay,hud-paused}.png` — each verified against its delivered composition at read time.
