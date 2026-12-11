# Godot — Current Best Practices

**Documented version: Godot 4.8+** | Last verified: 2026-12-11 (no 4.8 delta items named for this surface — the stated facts are 4.8-stable currency)

Practices that are **new or changed** since agent training data (~4.3).
This supplements (not replaces) the agent's built-in knowledge. Original
curation citing upstream sources — the release pages and migration guides
are the fact sources.

## GDScript (4.5+)

- **Variadic arguments**: Functions can accept arbitrary parameter counts.
  ```gdscript
  func log_values(prefix: String, values: Variant...) -> void:
      for v in values:
          print(prefix, ": ", v)
  ```
- **Abstract classes and methods**: Use `@abstract` to enforce inheritance.
- **Script backtracing**: Detailed call stacks available even in Release
  builds.
- **Typed-return overrides need explicit returns (4.7)**: An override
  inherits the overridden method's return type and must contain a return
  statement (GH-115763).
  ```gdscript
  func _ready() -> void:
      # ... setup ...
  ```
- **New linter warning (4.7)**: `CONFUSABLE_TEMPORARY_MODIFICATION` flags
  temporaries modified in ways that look like member state changes (GH-118002).

## Physics (4.6+)

- **Jolt Physics is the default 3D engine** for new projects — not for
  existing projects (which keep their setting). Better determinism and
  stability than GodotPhysics3D; some `HingeJoint3D` properties only work
  with GodotPhysics. Switch: Project Settings → Physics → 3D → Physics
  Engine. 2D physics is unchanged (Godot Physics 2D).
- **Jolt behavior corrections at 4.7**: `WorldBoundaryShape3D` plane sign
  convention; `SoftBody3D` default mass (0 → 1 kg) and stiffness handling
  (re-tune both); `Area3D` overlap reports include SoftBody3D.

## Rendering (4.6+)

- **D3D12 is the default backend on Windows** for new projects (was Vulkan)
  — better driver compatibility; existing projects unchanged.
- **Glow now processes before tonemapping** with screen blending mode.
- **SSR overhauled**; **AgX tonemapper** gained white point/contrast controls.

## Rendering (4.7)

- **HDR output**: Project setting `display/window/hdr/request_hdr_output`;
  consult `window_is_hdr_output_supported()` before relying on it; HDR
  screenshots via `Image.save_exr(..., color_image, max_linear_value)`
  (GH-118355, GH-117800).
- **LinearToSRGB no longer clamps** in Mobile/Forward+ — pre-clamp in the
  shader graph for the old behavior (GH-113956).
- **`AreaLight3D`** real-time rectangular lights (GH-108219).
- **`DrawableTexture2D`** — draw into a texture directly (GH-105701).
- **Retro-friendly options**: Viewport Scaling 3D `nearest` (GH-79731);
  CSG Autosmooth with Smoothing Angle (GH-116749).

## Accessibility (4.5+, API moved 4.7)

- **AccessKit screen-reader support (4.5)**: Control nodes integrate with
  accessibility tools.
- **4.7: the accessibility API lives on `AccessibilityServer`**, not
  `DisplayServer` — check that singleton first (GH-116839). Landmark
  navigation added (GH-114449); `Control.focus_mode` gained
  `FOCUS_ACCESSIBILITY` (focus only while a screen reader is active).

## Animation (4.5+)

- **`BoneConstraint3D`**: Aim/CopyTransform/Convert modifiers for binding
  bones to other bones.
- **IK system fully restored (4.6)**: TwoBoneIK3D, SplineIK3D, FABRIK3D,
  CCDIK3D, JacobianIK3D applied via `SkeletonModifier3D` nodes.
- **4.7 tuning notes**: `LookAtModifier3D.relative` now defaults to `false`;
  blend-space points can carry names (GH-110369); ping-pong playback for
  SpriteFrames/AnimatedSprite.

## Resources (4.5+)

- **`duplicate_deep()`**: explicit deep duplication for nested resource
  trees; `duplicate()` keeps its old shallow-compatibility semantics.

## Navigation (4.5+)

- **Dedicated 2D navigation server**: no longer proxied through the 3D
  server; 2D-only exports shrink.

## Input (4.7)

- **Device identification via constants**: `InputEvent.DEVICE_ID_MOUSE`,
  `InputEvent.DEVICE_ID_KEYBOARD` — device IDs for keyboard/mouse are no
  longer 0; never compare `event.device == 0` (GH-116274).

## UI (4.6+)

- **Dual-focus system (4.6)**: mouse/touch focus separated from
  keyboard/gamepad focus; keyboard/gamepad focus is what gets visual focus
  feedback.
- **Container-friendly transforms (4.7)**: `Control.offset_transform_*`
  for offset transforms inside containers; default `visual_only` leaves hit
  testing untouched (GH-87081).
- **Built-in `VirtualJoystick`** Control node (4.7) — Fixed/Dynamic modes
  with theming (GH-110933).
- **Font-size-aware RTL images (4.7)**: `[img height=1em]...` with the
  `ImageUnit`-typed `add_image()`/`update_image()` parameters (GH-112617).

## Tween (4.7)

- **`tween_await(signal)`** pauses a tween sequence until a signal fires
  (GH-79712); `has_tweeners()` checks non-empty sequences.

## Editor Workflow (4.6–4.7)

- 4.6: flexible dock drag-and-drop; floating panels; the 4.6 "Select Mode"
  keybind split; live Quick Open preview.
- 4.7: 3D vertex snapping (B default) and 2D Scene Paint Mode (B);
  Path3D point snap to colliders; unified View3DController with
  game-embedding camera override; monospace editor-symbol font setting;
  inspector section copy/paste; PopupMenu search bar.

## Platform / XR (4.5+)

- **XR (4.7 recommendation)**: new XR projects use the **Mobile renderer**
  (Vulkan subsampled images + foveated rendering, GH-116220); day-one
  Android XR and Steam Frame support; composition layers parent under
  `XRCamera3D`; simplified default OpenXR action map.
- **Android**: edge-to-edge display, camera feed access, 16KB page support
  (4.5); Perfetto default tracing and GABE on-device export (4.7);
  picture-in-picture; Java interface implementation from GDScript.
- **visionOS export** (4.5-first); **Linux**: Wayland subwindow support;
  export templates download per platform/architecture (4.7, GH-117072).

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
