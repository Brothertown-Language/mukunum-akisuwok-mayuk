# Godot — Deprecated APIs

**Documented version: Godot 4.8+** | Last verified: 2026-12-11

If an agent suggests any API in the "Deprecated" column, it MUST be replaced
with the "Use Instead" column. Original curation citing upstream sources —
each 4.7-era entry names its upstream citation; the 4.8 entries cite the
[4.7→4.8 migration guide](https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.8.html)
(verified live 2026-12-10).

## Nodes & Classes

| Deprecated | Use Instead | Since | Notes |
|------------|-------------|-------|-------|
| `TileMap` | `TileMapLayer` | 4.3 | One node per layer; still shipped and fixable in 4.7, but the class doc is deprecated — use the extraction tool ("Extract TileMap layers as individual TileMapLayer nodes"). Slated to move into a compatibility module (GH-121548). |
| `VisibilityNotifier2D` | `VisibleOnScreenNotifier2D` | 4.0 | Renamed for clarity. |
| `VisibilityNotifier3D` | `VisibleOnScreenNotifier3D` | 4.0 | Renamed for clarity. |
| `YSort` | `Node2D.y_sort_enabled` | 4.0 | Property on Node2D, not a separate node. |
| `Navigation2D` / `Navigation3D` | `NavigationServer2D` / `NavigationServer3D` | 4.0 | Server-based API. |
| `EditorSceneFormatImporterFBX` | `EditorSceneFormatImporterFBX2GLTF` | 4.3 | Renamed. |

## Methods & Properties

| Deprecated | Use Instead | Since | Notes |
|------------|-------------|-------|-------|
| `yield()` | `await signal` | 4.0 | GDScript 2.0 coroutine syntax. |
| `connect("signal", obj, "method")` | `signal.connect(callable)` | 4.0 | Callable-based connections. |
| `instance()` / `PackedScene.instance()` | `instantiate()` / `PackedScene.instantiate()` | 4.0 | Renamed. |
| `get_world()` | `get_world_3d()` | 4.0 | Explicit 2D/3D split. |
| `OS.get_ticks_msec()` | `Time.get_ticks_msec()` | 4.0 | Time singleton preferred. |
| `duplicate()` for nested resources | `duplicate_deep()` | 4.5 | Explicit deep-copy control (GH-100673). |
| `Skeleton3D` signal `bone_pose_updated` | `skeleton_updated` | 4.3 | Renamed. |
| `AnimationPlayer.method_call_mode` / `playback_active` | `AnimationMixer.callback_mode_method` / `.active` | 4.3 | Moved to base class. |
| `AudioEffectSpectrumAnalyzer.tap_back_pos` | (no replacement) | 4.7 | Property removed (GH-114355). |
| `Object.is_class("...")` with a String literal | StringName comparison (`is_class(&"Name")` semantics) | 4.7 | Parameter type widened to `StringName` (GH-118582). |
| `TabContainer.all_tabs_in_front` | (no effect) | 4.7 | Property is now useless (GH-118623). |
| `AudioStreamMP3._get_stream_name` / stream `_get_stream_name` overrides | Stream `resource_name` / the stream's own name property | 4.8 | Deprecated (GH-120242). |
| `SpinBox.prefix` / `SpinBox.suffix` | The SpinBox `Format` property | 4.8 | Deprecated in favor of the format property (GH-103998). |
| `EditorInterface.get_editor_main_screen` | Dock-based editor surface (`EditorDock`) | 4.8 | Editor main screens are now docks (GH-113051). |
| `OS.RenderingDriver` enum | The driver-name StringNames / the drivers' current API | 4.8 | Deprecated (GH-121465). |
| `String.format` with a nested Array argument | Flat format arrays or explicit per-element formatting | 4.8 | Nested-Array usage deprecated (GH-86929). |

## GDExtension (C++ extension API)

| Deprecated | Use Instead | Since | Notes |
|------------|-------------|-------|-------|
| `object_cast_to` / `classdb_get_class_tag` | `is_class`-based casts | 4.7 | GH-119254. |
| Direct GDScript LSP connections | Editor-brokered LSP | 4.7 | Direct LSP access is deprecated; the LSP is now managed through the editor (GH-105016). |

## Patterns (Not Just APIs)

| Deprecated Pattern | Use Instead | Why |
|--------------------|-------------|-----|
| String-based `connect()` | Typed signal connections with `Callable` | Type-safe, refactor-friendly |
| `$NodePath` in `_process()` | `@onready var` cached reference | Performance: path lookup every frame |
| Untyped `Array` / `Dictionary` | `Array[Type]`, typed variables | GDScript compiler optimizations |
| `Texture2D` in shader default-parameter access | `Texture` base type for `get/set_default_texture_parameter` | Widened in 4.4 (GH-95126) |
| Manual post-process viewport chains | `Compositor` + `CompositorEffect` | Structured post-processing (4.3+) |
| GodotPhysics3D for new 3D projects | Jolt Physics 3D | Default since 4.6 for new projects; better stability |
| `event.device == 0` for mouse/keyboard | `InputEvent.DEVICE_ID_MOUSE` / `DEVICE_ID_KEYBOARD` | Device IDs no longer 0 since 4.7 (GH-116274) |
| Whole-property setters expecting element writes | Setters no longer fire on packed-array element writes | 4.7 behavior (GH-113228) |
| Implicit-`null` return overrides | Explicit `return` in overrides of typed-return methods | 4.7 requirement for typed-return inheritance (GH-115763) |
| Google Play OBB delivery | Modern Play Store delivery | OBB support removed 4.7 (GH-118283) |

Upstream deprecations at 4.7 whose replacement is not stated in the official
text: the `type_exists()` global function (GDScript/@GlobalScope — consult
[GH-116899](https://github.com/godotengine/godot/pull/116899) or the
`@GlobalScope` class doc for current guidance). Carrying the deprecation with
its citation; the reference does not invent a replacement upstream has not
documented.

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
