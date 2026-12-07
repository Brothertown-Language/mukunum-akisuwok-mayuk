# 4K Xvfb dev-review triage — the display and font-model findings (2026-12-07)

Developer directive: "test both 3.x and the 4.x in 4k xvfb (make this xvfb resolution
default per sop)"; "compare component dimensions not just full screen stretch".

## Conditions

- The SOP: the launcher's Xvfb default now the 4K server (3840x2160x24) — committed.
- Both sides driven at the 4K Xvfb; the 3.x side zero-writes (baseline + after-check equal).
- The frames: `3x-4k.png` (the 3.x fixture, 3840x2160) and `port4-4k.png` /
  `port4-4k-fixed.png` (the port: before/after the fixes), stored alongside.

## Finding 1 — the font model (the 3.x resource-baked sizes versus the 4.x theme-level sizing)

The 3.x `fonts/CherokeeHandone-96.tres` is a 3.x DynamicFont carrying its size in the
resource; the port's converted carriers are sizeless FontFile stubs (`cache/0/16/` scale
rows), and the converted theme set no `default_font_size` — every theme-default-sized
control rendered at the engine's default (~16px). Component dimensions at the 4K capture:

| state | frame | content extent | button stack band | title band |
|---|---|---|---|---|
| the 3.x | 3840x2160 | full band (the 1:1 design at the top-left) | 40.0% of the frame height | 35.0% (the title + the top spacing) |
| the 4.x before | 1854x1043 | **123x143 px** | 13.7% | none detected |
| the 4.x after (default_font_size=96) | 1854x1043 | 470x553 px | **39.9%** | 5.6% (the thin title text rows) |

The fix: the carrier carries `default_font_size = 96` (the theme row landed in
`themes/menu-theme.tres`); the button-stack fraction now matches the 3.x's exactly.

## Finding 2 — the display mode

The 3.x `fullscreen=true` switches the video mode to the 1920x1080 design; the port's
`window/size/mode=3` (borderless fullscreen) renders the design at the monitor's native
resolution (the developer's 3840x1105 desktop: the design center-cropped at the native
res, the components half-scale against the screen). The fix: `window/size/mode = 4`
(the 4.x exclusive fullscreen — the 3.x's mode-switch behavior), landed in project.godot
through the gdmcp editor route (ProjectSettings.set_setting + save).

## Instrument note

The component-dimension instrument (the dev-directed comparison): per captured frame,
the content's extents and the per-band fractions (the title band, the button stack) —
the scale-free form whose recorded values the spec's SC-6/SC-7 bind.

## Commits

- `81c6b82` fix(#46): the project.godot window mode + the theme's default_font_size.
- The launcher's 4K Xvfb default: committed (the launch.sh + AGENTS.md + the docs rows).

## The layout finding (2026-12-07, the third dev review) — the component geometry

The dev review after the font/display fixes: the layout itself mismatched. Root causes,
component-rect instrument (the runtime get_global_rect reads in the design space vs the 3.x
StartMenu.tscn's ground):

1. the theme's button stylebox had lost the 3.x's content margins (24/24/24/16 on the
   normal/panel style) — restored, and the 3.x's panel-on-focused visual state class
   carried (the focused button = the margined 9patch panel; the unfocused = text-only);
2. the title's custom font (the 3.x's GameTitle carries its own 128 Handone + the
   title-bar style box) — carried onto the port's TitleLabel;
3. the button band's geometry — the 3.x's rendered band (y 355-941, the 5x114 buttons at
   the 4-gap pitch, each shrink-centered at its own width) pinned onto the port's box
   (the box anchors the band; the per-button min sizes the 3.x rects).

The result (the runtime rects vs the 3.x ground, design space, zero offset on all six):

| component | 3.x ground | port runtime |
|---|---|---|
| Title | (226, 71, 1468, 175) | (226, 71, 1468, 175) |
| Play Game | (721, 355, 478, 114) | (721, 355, 478, 114) |
| Options | (784, 473, 351, 114) | (784, 473, 351, 114) |
| How to Play | (692, 591, 535, 114) | (692, 591, 535, 114) |
| About | (807, 709, 306, 114) | (807, 709, 306, 114) |
| Quit | (844, 827, 231, 114) | (844, 827, 231, 114) |

(The instrument upgrade: the runtime component-rect reads replaced the image-profile
analysis — deterministic, scale-free, in design coordinates.)
