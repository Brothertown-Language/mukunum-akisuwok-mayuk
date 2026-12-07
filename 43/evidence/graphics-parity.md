# Graphics scaling + appearance parity — 3.x source vs the port (verified 2026-12-07)

## Project settings (design surface)
| 3.x key | port key | status |
|---|---|---|
| window/size/width=1920, height=1080 | viewport_width/height=1920,1080 | exact map |
| window/size/fullscreen=true | window/size/mode=3 (fullscreen enum) | exact map |
| window/size/test_width/height=1920,1080 | window/window_width_override/height_override=1920,1080 | exact map |
| window/vsync/use_vsync=false | window/vsync/vsync_mode=0 (disabled) | exact map |
| window/vsync/vsync_via_compositor=true | (absent) | correct drop (4.x dropped key) |
| window/dpi/allow_hidpi=true | (absent) | default-equal (4.x default true) |
| stretch mode "2d" | stretch/mode="canvas_items" | exact map |
| stretch aspect "keep" | (absent) | default-equal (4.x default keep) |
| 2d/snapping/use_gpu_pixel_snap=true | snap_2d_transforms_to_pixel + snap_2d_vertices_to_pixel=true | exact map |
| quality/2d/use_pixel_snap=true | (same two snap keys) | exact map |
| environment/default_clear_color=Color(0,0,0,1) | environment/defaults/default_clear_color=Color(0,0,0,1) | exact map |
| gles2 fallback / framebuffer_allocation | (absent) | correct drop (no GLES2 renderer in 4.7) |

## Asset transport (art bytes)
Byte-identical (md5) on every matching binary surface: graphics/, player/,
enemies/, levels/, ui/, text/, fonts/ — **50/50 identical, 0 differing**
(png/jpg/webp/ogg/ttf; splash logo included via graphics/).

## Live runtime reads (Xvfb session, vendored 4.7)
- content scale mode = canvas_items; scale factor = 1.0; aspect = keep
  (all as projected from the mapped settings)
- design-space rects: menu box (874.5,467 171x274); title 48px at the top
  strip; HUD control rect 1920x1080; challenge label bottom-center 32px —
  HUD/menu canvas compose at design scale, as in 3.x
- viewport reported 1920x1043 rows: the session window's size under bare
  Xvfb (no window manager decorations allowance) — session context, not a
  project-settings divergence; the design viewport stays 1920x1080 and the
  aspect-keep scaling handles the window delta

Verdict: parity holds on the settings surface, the art surface, and the
live scaling semantics.
