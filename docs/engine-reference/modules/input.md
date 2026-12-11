# Godot Input — Quick Reference

**Engine: Godot 4.8+** | Last verified: 2026-12-11

## What Changed Since ~4.3 (Agent Cutoff)

### 4.8 Changes
- New-project-only default (no impact on this repo's stored settings):
  joypad input ignored on unfocused windows (the migration guide states
  changed defaults apply to newly created projects only; verified 2026-12-10)
- `DisplayServer.orientation_changed` parameter becomes
  `DisplayServer.SensorOrientation` (GDScript-source compatible, GH-121895);
  a new `ui_toggle_fullscreen` default action (Alt+Enter) ships behind a new
  project setting (GH-39708) — the 4.8 migration guide otherwise carries no
  input-map breaking entries

### 4.7 Changes
- **Keyboard/mouse events no longer report device ID 0** — compare against
  the constants: `InputEvent.DEVICE_ID_MOUSE`,
  `InputEvent.DEVICE_ID_KEYBOARD` (GH-116274); joypads can legitimately
  report ID 0 and must not collide with mouse/keyboard identity
- 4.7 migration guide carries no input-map breaking entries; the editor
  input-map is unchanged structurally

### 4.6 Changes
- **Dual-focus system**: mouse/touch focus separated from keyboard/gamepad
  focus — visual focus feedback follows keyboard/gamepad focus only
  (verified in the 4.7 stable Control doc)

### 4.5 Changes (in training data — verify)
- **SDL3 gamepad driver** replaces the bespoke driver (better cross-platform
  gamepad support)

### 4.3 Changes (in training data)
- The 3.x → 4.x input-map event serialization migrated (`alt_pressed`,
  `ctrl_pressed`, `keycode`, `physical_keycode` rows) — converter territory;
  see `../deprecated-apis.md` for yield/connect-era entries

## Current API Patterns

### Input Actions (unchanged since 4.0)
```gdscript
# InputMap in project settings; deadzone per-action (4.x lives on the action).
# Input.is_action_pressed(&"move_left") — actions, not keys, are the API.
```

### Input Events (unchanged shape; new device constant)
```gdscript
func _input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.device == InputEvent.DEVICE_ID_MOUSE:
        handle_click(event)
```

### Focus Management (4.6+ dual-focus)
```gdscript
# keyboard/gamepad focus: .grab_focus() drives UI; mouse/touch "focus" is
# separate and does not get visual feedback — do not design hit-test-then-focus
# flows that assume both fire together.
```

### Gamepad (4.5+ — SDL3 backend)
```gdscript
# joy_connection_changed / InputEventJoypadButton; SDL3 handles remapping.
# Device ids 0..N are joypad ids — never compare .device == 0 for mouse.
```

## Common Mistakes
- `event.device == 0` meaning "the mouse" — dead since 4.7; use the
  `DEVICE_ID_*` constants (GH-116274)
- Assuming mouse-clicked UI gets focus visuals — 4.6+ split focuses
- Reading `Input.mouse_mode` interplay wrong with the dual-focus system —
  hide-and-capture flows should key off the focus they actually care about
- Assuming default-area audio logic applies here — audio bus overrides are
  the audio module's 4.7 concern, but area_mask-default surprises surface in
  input-device pairing too

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
