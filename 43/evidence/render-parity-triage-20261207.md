# SC-16/SC-17 pre-fix ground — Xvfb triage drive (2026-12-07)

Developer directive (2026-12-07): "use the xvfb approach to triage and remediate". Both sides of
every capture ran under fresh Xvfb virtual displays; the developer's live display carried the
app review only (its one live capture seeded the finding; the recorded grounds are all Xvfb).

## Method

- 3.x side: vendored 3.6.2 fixture (`.tools/godot-3x`), project `/home/muksihs/git/NumbersMaze.godot`,
  fresh Xvfb display per run, xdotool key drives (nav = the ported actions' key bindings: UP/DOWN
  arrows; press = SPACE/RETURN; in-game pause = ESCAPE → `btn_select`), `scrot` screen captures at
  1920x1080. Zero-writes discipline: `git status` baselined before and after the drives — unchanged.
- Port side: launcher's Xvfb editor session + gdmcp (`run_project` scene_path=template menu;
  button activation via `emit_signal("pressed")` through `call_runtime_node_method` — the Godot 4
  Button class ignores injected `InputEventAction`; the slot grid and pause edges driven through
  simulated actions per the ported readers; `get_runtime_screenshot` captures, 1854x1043).
- State mirroring: the port's `user://` slot files were seeded byte-identically from the 3.x save
  store (slots 1-10 + `global-settings.json`) so the slot-grid, resume, and pause drives exercise
  identical save states (both pause grounds drive slot 3 → "Start Level: 3, 1, 0" on both sides).
- Normalization + metric: #44's delivered instrument — port frames resized to 1920x1080,
  grayscale mean-abs (full + 32x18 grid, 60px cells). #44's recorded tolerance class: grid <= 40
  (its own pre-fix ground: 149.55 -> post 16.92).

## Pre-fix pair metrics (ground; bounds are recorded at the post-fix re-capture per #44's doctrine)

| surface | 3.x frame | port frame | mean-abs | grid 32x18 |
|---|---|---|---|---|
| start menu | `3x-startmenu-render.png` | `port-startmenu-render.jpg` | **173.96** | **173.65** |
| slot-select | `3x-slotselect-render.png` | `port-slotselect-render.jpg` | 9.21 | 7.28 |
| options | `3x-options-render.png` | `port-options-render.jpg` | 19.88 | 16.49 |
| how to play | `3x-howto-render.png` | `port-howto-render.jpg` | 14.49 | 9.53 |
| about | `3x-about-render.png` | `port-about-render.jpg` | 7.09 | 6.06 |
| pause | `3x-pause-render.png` | `port-pause-render.jpg` | 17.99 | 13.90 |

## Findings the grounds support

1. **The start menu is the divergent surface** (173.96 — an order of magnitude above the delivered
   tolerance class): it renders on an empty black clear-color (the template `BackgroundTextureRect`
   carries no texture), carries the template chrome (the literal "Subtitle" placeholder, the v0.0.0
   version label), and no backdrop — exactly the dev-review finding. The other five
   BaseMenu-based surfaces (sub-menus slot-select/options/how-to-play/about + the in-game pause)
   already ride the backdrop composition and diff within/near the #44 class (6-20).
2. The port's five BaseMenu-based frames render mutual-consistency matching the 3.x family
   (their pairwise diffs 4-10; all far from the black-background start menu at 179-210) — the
   drives captured the named surfaces, each on its own fresh state.
3. The 3.x pause ground (slot 3 → level 1) and the port's matched drive exercised identical
   resume states on both sides; the pause pair's 17.99 is consistent with #44's standing level
   parity (16.92) plus the pause-panel delta.

## Frame inventory (stored next to this record)

`3x-startmenu-render.png`, `3x-slotselect-render.png`, `3x-options-render.png`,
`3x-howto-render.png`, `3x-about-render.png`, `3x-pause-render.png` (1920x1080);
`port-startmenu-render.jpg`, `port-slotselect-render.jpg`, `port-options-render.jpg`,
`port-howto-render.jpg`, `port-about-render.jpg`, `port-pause-render.jpg` (1854x1043).

Drive records: `/tmp/opencode/tri3x/` (per-run traces + `f2.log`: `Start Level: 3, 1, 0`),
`/tmp/opencode/triport/run.log` (gdmcp calls; per-run session starts/stops), the launcher
session's trace lines (`Start Level: 3, 1, 0` at the pause redo), and the zero-writes
baseline/postcheck files (`tri-3x-baseline.txt` / `tri-3x-after.txt`, equal).

## Post-fix re-captures (Items 10–13, executed 2026-12-07, both sides under Xvfb)

| surface | pre-fix ground (mean/grid) | post-fix (mean/grid) | recorded bound | verdict |
|---|---|---|---|---|
| start menu | 173.96 / 173.65 | 12.31 / 11.05 | 40 | PASS (the fix's ground: 12.31 ≤ 40, an order of magnitude below ground) |
| slot-select | 9.21 / 7.28 | 6.50 / 6.03 | 40 | PASS (below its own ground — the backdrop layout restored) |
| options | 19.88 / 16.49 | 18.72 / 17.18 | 40 | PASS |
| how to play | 14.49 / 9.53 | 12.78 / 10.08 | 40 | PASS |
| about | 7.09 / 6.06 | 6.53 / 5.82 | 40 | PASS |
| pause | 17.99 / 13.90 | 17.98 / 13.90 | 40 | PASS (unchanged surface; standing ground re-verified) |

Post-fix frames: `port-startmenu-postfix.png` (Item 10's capture; the pre-fix frame remains
`port-startmenu-render.jpg`), `port-slotselect-postfix.png`,
`port-options-postfix.png`, `port-howto-postfix.png`, `port-about-postfix.png`,
`port-pause-postfix.png` — stored alongside. In-trace carrier reads (Item 11): the presented
menu/slot-select/options/how-to-play/about surfaces each resolve `res://themes/menu-theme.tres`;
the main menu's runtime title reads "Cherokee Numbers Maze" (the auto-fill neutralization holds);
the Subtitle/Version chrome read hidden at runtime; the music player plays the ported menu track
(Item 13: stream + playing reads). Item 12: the mid-swap overlay alpha 0.799 sampled live at the
menu→slot-select edge, the swap lands on settle, and the session's game-error sweep is clean.

Save-state note: the save-store mirroring (the slot files + the settings copy) was removed after
the capture drives — the default gate's user state restored (the gate runs green at the cycle
close, exit 0).
