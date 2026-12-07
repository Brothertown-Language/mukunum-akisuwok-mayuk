# Ninepatch margin cycle — the texture-carrier fix (2026-12-07)

Developer defect reports: "the 9patches are not being rendered correctly";
"incorrect stretching of outer cells"; "rebuild the nine patches if that works
more reliably"; "the theme names don't have to remain the same".

## Root cause (engine-console-evidenced)

The 3.x `StyleBoxTexture` carries one `margin_*` class that served both
roles (ninepatch slice + content inset). The 4.x split it into
`texture_margin_*` (slicing) and `content_margin_*` (inset); the conversion
landed content rows only — every 4.x carrier lost the slicing class, so the
panel textures drew as whole-image stretches (the reported defect).

## Fix set (the audit: every StyleBoxTexture carrier in the repo, mapped to
its 3.x margin values; carriers whose 3.x originals had no margins need none)

| carrier | 3.x margins (L/R/T/B) | rows |
|---|---|---|
| `themes/menu-theme.tres` sub 4 (`focus`, Button) | 24/24/24/16 | +4 |
| sub 1405 HScrollBar grabber | 6s | +4 |
| sub 1406 HScrollBar grabber_highlight | 5s | +4 |
| sub 1407 HScrollBar grabber_pressed | 6s | +4 |
| sub 1408 HScrollBar scroll | 5s | +4 |
| sub 1409 HScrollBar scroll_focus | 5s | +4 |
| sub 1414 HSplitContainer bg | 1s | +4 |
| sub 1430 ProgressBar bg | 4s | +4 |
| sub 1431 ProgressBar fg (sliders) | 6s | +4 |
| sub 1442..1446 VScrollBar set | 6/5/6/5/5s | +20 |
| sub 1451 VSplitContainer bg | 1s | +4 |
| `ui/menus/title-bar-style-box.tres` (standalone) | 24/24/24/16 | +4 texture, +4 content |

- `content_margin_*` left unchanged where set: they already matched the 3.x's
  explicit content rows (2/2/2/2, 2/1/2/1, 0s...). The title-bar carrier also
  gained content rows (24/24/24/16 — the 3.x margin rows served both roles
  there; no explicit content rows existed).
- The audit also confirmed: no `expand_margin_*` anywhere in the 3.x theme
  (the earlier parse's second value group was a non-anchored regex artifact);
  `game-theme.tres` carries no StyleBoxTexture subs; the scene-embedded
  ProgressBar subs are StyleBoxEmpty on both sides.
- Names unchanged: the sub-resource ids and file paths stayed (the scenes
  reference the files by path; zero reference churn). The theme-name latitude
  was not needed.

## Tooling root causes (the session's engine-console evidence)

- `execute_script` (the runtime tool) evaluates via the Expression evaluator
  (`core/math/expression.cpp` in its backtrace) — `var` statements were never
  valid there ("Invalid named index 'var'").
- `Theme.get_stylebox_list()` is not argument-optional in 4.x ("Too few
  arguments ... Expected at least 1 but received 0", editor console); the
  plugin's editor-script tool folds this into a generic "Script compilation
  failed" string.
- The plugin's editor-script tool reports a runtime-aborted body as
  `success: true` with an empty output array — the inverted
  `get_stylebox(name, type)` (name first) returned the default theme's
  StyleBoxFlat, cast to null, and aborted on the first property read
  (markerized probe: `cast=<null>`).
- Working routes this cycle: `execute_editor_script` with flat per-row
  statements (`get_stylebox("name", "type") as StyleBoxTexture` +
  `ResourceSaver.save`), and `create_resource` (overwrite) for the standalone
  carrier. SOP'd: the actual compile/runtime errors are the evidence, never
  the tool call's success flag (AGENTS.md, Godot file authoring mandate).

## Verify receipts

- On-disk instrument: 60 `texture_margin_*` rows in `menu-theme.tres`
  (15 x 4), the title-bar carrier's full 8 margin rows, content rows
  unchanged, no untracked files (.nuid check clean).
- Fresh-context render review (ses_dadebf0edffetZzw3Txvsx15Uc), verdict PASS:
  the after-fix port slices the ninepatch correctly at 4K/1080p/720p on the
  main menu and on the Options screen (crisp corner cells, edge-only
  stretching, clean centers); the defect signature appears only in the
  pre-fix reference frame; scaling integrity holds at every size. Frames:
  `menu-9patch-3840x2160.png`, `menu-9patch-1920x1080.png`,
  `menu-9patch-1280x720.png`, `options-9patch-4k.png` (alongside; the
  before/after 4K references `port4-4k.png` / `port4-4k-fixed.png`).
- Coloration spot-check note (the review): the pale unfocused option rows
  read as intentional focus-dimming — the 3.x's own `OptionsMenu.tscn`
  carries alpha-0 `font_color` rows on those labels, so near-invisibility
  there is the faithful authored state; no action.
- Test gate: `bash scripts/run-tests.sh` — 32/32, 0 errors, 0 failures,
  9/9 suites, exit 0.
- Displays: all captures under Xvfb at the SOP sizes (the earlier live-editor
  state corrected; the dev's display takes no engine windows).
