# Godot — Breaking Changes

**Documented version: Godot 4.8+** | Last verified: 2026-12-11

Changes between Godot versions, focused on post-cutoff changes (4.4+).
Tables organize by version transition; risk reflects how silently an upgrade
can change behavior. Primary citations for the 4.8 rows: the official
[4.7→4.8 migration guide](https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.8.html)
and the [4.8-stable CHANGELOG](https://github.com/godotengine/godot/blob/4.8-stable/CHANGELOG.md)
— both fetched and verified 2026-12-10.
Entry provenance (upstream pull requests) is cited inline — original
curation, not copied text.

## 4.7 → 4.8 (December 2026 — MEDIUM RISK for this repo)

| Subsystem | Change | Details |
|-----------|--------|---------|
| GDScript | `Image.compress` / `compress_from_channels` parameter `astc_format` renamed `profile` | Signature rename — code passing the parameter by name or positionally after other named params must update (GH-115003, GDScript ❌) |
| GDScript | Many `Array` methods rename their `method` parameter to `callable` | Named-argument callers update (GH-121426) |
| GDScript | A script can no longer inherit from its own inner class | Compiler-enforced (GH-121171) |
| Nodes | `Node3D._enter_world` / `_exit_world` undocumented virtual callbacks removed | Use `NOTIFICATION_ENTER_WORLD` / `NOTIFICATION_EXIT_WORLD` (GH-111504) |
| Core | `ClassDB.can_instantiate` no longer considers global class script names | Use `ProjectSettings.get_global_class_list` (GH-123379) |
| Audio | Audio-stream data-length accessors removed in favor of vector size | `AudioStreamMP3.clear_data()` removed too (GH-118870, GH-120944) — audio code reading buffered-data length reworks to the vector API |
| Audio | `Limiter` dropped from the effect list | Effect-chain setups referencing it rework (GH-120271); see `deprecated-apis.md` for the 4.8 deprecation rows |
| Editor | Main screens are now docks | `EditorInterface.get_editor_main_screen` deprecated (GH-113051); editor-plugin layout reworks |
| Rendering | Depth buffer resolves after the transparent pass only when `access_resolved_depth` is true | Behavior change (GH-124378) |

Changed defaults in 4.8 apply to **newly created projects only** (the
migration guide states this; existing projects keep their stored settings):
balloon auto-focus strategy, joypad input ignored on unfocused windows,
multi-bounce-occlusion rendering enabled. This repo's project files are
unaffected unless a new default is adopted deliberately.

Serialization churn (relevant to tracked-file discipline): text resources
(.tscn/.tres) now write Object variants with newline-separated properties
(GH-92102) — the first 4.8 editor sessions resave bigger diffs; the 4.8
Project Upgrade Tool exists in the Project Manager to normalize version-control
changes (GH-119466).

## 4.6 → 4.7 (June 2026 — HIGH RISK)

| Subsystem | Change | Details |
|-----------|--------|---------|
| Audio | `AudioStreamPlayer.area_mask` default 1 → 0 | Bus-override setups that leave the mask at default silently stop applying area bus overrides (GH-107679). Non-default masks unaffected. |
| Audio | `AudioEffectSpectrumAnalyzer.tap_back_pos` removed | Property removal (GH-114355); spectrum behavior fixed to stop jittered values. |
| Input | Keyboard/mouse events no longer use device ID 0 | Compare `event.device` against `InputEvent.DEVICE_ID_MOUSE` / `DEVICE_ID_KEYBOARD`; devices are now distinguished from joypads that may also report 0 (GH-116274). |
| GDScript | Packed-array element writes no longer call the property setter | Setters that fired on every element modification no longer fire (GH-113228). |
| GDScript | Override methods inherit typed return types; explicit `return` required | An override of a method with a typed return inherits that return type and must contain a return statement — `_get_property_list()` is an intentional exception (GH-115763). |
| Rendering | `LinearToSRGB` visual shader node no longer clamps | Clamp to [0.0, 1.0] removed in Mobile/Forward+ for HDR output (GH-113956); pre-clamp in the graph if the old behavior is required. |
| Rendering | `CanvasItem` line drawing loses the antialiasing feather | Intentional feathered lines render thinner; increase width or draw feathered geometry yourself (GH-105122). |
| Physics (Jolt) | `WorldBoundaryShape3D` `plane.d` sign convention changed | Now follows Godot's Plane convention — the opposite of 4.6 Jolt (GH-118948); flip the sign to reproduce 4.6 behavior. |
| Physics (Jolt) | `SoftBody3D` default mass reworked | Default mass 0 → 1 kg for the whole body; `linear_stiffness` applies differently — re-tune stiffness/damping (GH-116041). |
| Physics (Jolt) | `Area3D` now reports `SoftBody3D` overlaps | Overlap signals/methods include SoftBody3D; exclude by collision layers/masks if unwanted (GH-114198). |
| GUI | `RichTextLabel` image sizing changed to `ImageUnit` | `add_image()`/`update_image()` width/height parameters `int` → `float` with `width_unit`/`height_unit` (`RichTextLabel.ImageUnit`); enum `UPDATE_WIDTH_IN_PERCENT` renamed `UPDATE_WIDTH_UNIT` (GH-112617); enables font-relative sizes (`[img height=1em]`). |
| GUI | `Control.accessibility_live` type moved | Now `AccessibilityServer.AccessibilityLiveMode` — accessibility enums moved off `DisplayServer` (GH-116839). |
| Animation | `Animation.length` type metadata float → double | C# binary + source recompile required (GH-116394). |
| Animation | Blend-space points can be named | `AnimationNodeBlendSpace1D/2D.add_blend_point()` gains optional `name` (GH-110369). |
| Core | `Object.is_class()` parameter type `String` → `StringName` | GDScript-source compatible (GH-118582). |
| Core | `OptimizedTranslation.generate()` returns `bool` | C# binary incompatible (GH-119563) — internal translation-format users only. |
| Editor/Import | `EditorSceneFormatImporter` import constants → `ImportFlags` enum | The seven `IMPORT_*` constants are now `EditorSceneFormatImporter.ImportFlags.*` (GH-115788). |
| Editor/VCS | `EditorVCSInterface._commit()` virtual gains required `amend` | Plugin overrides must take the parameter (GH-117968). |
| XR | `OpenXRExtensionWrapper._on_register_metadata()` gains required param | Wrapper overrides must take `interaction_profile_metadata` (GH-117399). |
| Physics/GDExtension | `PhysicsServer2DExtension._body_set_shape_as_one_way_collision()` gains required `direction` | Custom 2D physics server overrides must update (GH-104736). |
| Export | Android OBB support removed | Play Store delivery without OBB (GH-118283). |
| Particles | `request_particles_process()` gains optional `process_time_residual` | Additive seek tooling (GH-109142). |

Changed defaults in 4.7 (new projects only where noted): new-project stretch
defaults `canvas_items` / `expand`; `LookAtModifier3D.relative` true → false;
`rendering/reflections/sky_reflections/roughness_layers` 7 → 8 (GH-116154);
dynamic-font import `hinting` 1 → 3.

## 4.5 → 4.6 (January 2026 — HIGH RISK)

| Subsystem | Change | Details |
|-----------|--------|---------|
| Physics | Jolt is now the DEFAULT 3D physics engine | New projects use Jolt automatically; existing projects keep their setting. Some `HingeJoint3D` properties only work with GodotPhysics. 2D physics unchanged. |
| Rendering | Glow processes BEFORE tonemapping | Was after; scenes with glow look different — adjust intensity/blend in `WorldEnvironment` (GH-110671). |
| Rendering | D3D12 default on Windows | New Windows projects default to Direct3D 12 (was Vulkan); existing projects unchanged. |
| Rendering | AgX tonemapper new controls | White point and contrast parameters added. |
| Core | `Quaternion` initializes to identity | Was zero-initialized; technically breaking for arithmetic that relied on zero. |
| UI | Dual-focus system | Mouse/touch focus is separate from keyboard/gamepad focus; keyboard/gamepad focus gets visual feedback, mouse/touch focus does not (GH-110250). |
| Animation | IK system fully restored | Deterministic solvers TwoBoneIK3D, SplineIK3D, FABRIK3D, CCDIK3D, JacobianIK3D via `SkeletonModifier3D` nodes. |
| Editor | New "Modern" theme default | Editor Settings → Interface → Theme → Style: Classic restores the old look. |
| 2D | TileMapLayer scene tile rotation | Scene tiles rotate like atlas tiles. |
| C# | Automatic string extraction | Translation strings auto-extracted from C# code. |
| Plugins | New `EditorDock` class | Layout-controlled dock container for editor plugins. |

## 4.4 → 4.5 (September 2025 — HIGH RISK)

| Subsystem | Change | Details |
|-----------|--------|---------|
| GDScript | Variadic arguments | Functions accept trailing `...` parameters (GH-82808). |
| GDScript | `@abstract` decorator | Abstract classes/methods enforceable (GH-67777). |
| GDScript | Script backtracing | Detailed call stacks in Release builds. |
| Rendering | Shader Baker | Pre-compiled shaders remove startup hitching. |
| Rendering | SMAA 1x antialiasing | New post-processing AA option. Stencil-buffer support also lands. |
| Rendering | Bent normal maps, specular occlusion | New material features. |
| Accessibility | AccessKit screen-reader support | Control nodes work with accessibility tools (GH-76829). |
| Physics | 3D interpolation rearchitected | Moved from RenderingServer to SceneTree; API unchanged. |
| Animation | `BoneConstraint3D` | Aim/CopyTransform/Convert modifiers. |
| Resources | `duplicate_deep()` | Explicit deep duplication for nested resources (GH-100673). |
| Navigation | Dedicated 2D navigation server | No longer a 3D proxy; smaller 2D exports (GH-101504). |
| UI | `FoldableContainer` | Accordion-style collapsible sections (GH-102346). |
| UI | Recursive Control disable | One property disables mouse/focus interactions across a hierarchy. |
| Platform | SDL3 gamepad driver | Delegated gamepad handling to SDL. visionOS export target added. |
| Platform | Android 16KB page support | Required for Google Play Android 15+ targeting. |

## 4.3 → 4.4 (March 2025 — NEAR CUTOFF, VERIFY)

| Subsystem | Change | Details |
|-----------|--------|---------|
| Core | `FileAccess.store_*` return `bool` | Was `void`: all 14 `store_*` methods (GH-78289). |
| Core | `OS.read_string_from_stdin` gains `buffer_size` (default was 1024) | GDScript-incompatible signature add (GH-91201). |
| Rendering | `RenderingDevice.draw_list_begin` | Many parameters removed; optional `breadcrumb` added (GH-98670/90993). |
| Rendering | Shader texture parameter types `Texture2D` → `Texture` | `Shader.get_default_texture_parameter` return and `set_default_texture_parameter` argument widen to the base type; VisualShaderNode Cubemap/Texture2DArray properties widen to `TextureLayered` (GH-95126). |
| Export | `@export_file` stores `uid://` references | Inspector-assigned paths become `uid://` — a serialized-path breaking change (GH-97912); `@export_file_path` retains `res://` from 4.5 on. |
| Geometry | CSG now uses the Manifold library | Non-manifold meshes unsupported (GH-94321). |
| Particles | `.restart()` gains `keep_seed` | CPU/GPU, 2D/3D (GH-92089). |
| Animation | `Skeleton3D.add_bone` returns `int32`; AnimationMixer base class | `bone_pose_updated` → `skeleton_updated` signal. |
| TileMap | `TileMapLayer` replaces `TileMap` | One node per layer. |
| 2D | Android sensor events disabled by default | Enable in Project Settings (GH-94799). |

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
