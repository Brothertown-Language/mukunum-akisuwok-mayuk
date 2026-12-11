# Godot UI — Quick Reference

**Engine: Godot 4.8+** | Last verified: 2026-12-11

## What Changed Since ~4.3 (Agent Cutoff)

### 4.8 Changes
- **`SpinBox.prefix`/`suffix` deprecated** in favor of the SpinBox `Format`
  property (GH-103998)
- **Theme sound items land** — theme sound rows + `Control.play_theme_sound()`
  (GH-111455/GH-123867); theme files round values and source defaults from
  ThemeDB (GH-115070/GH-123725)
- Additive theme rows: BaseButton click-margin constant
  (GH-116763); Slider/ScrollBar/FoldableContainer icon-size items
  (GH-119490/GH-119990/GH-120141); ItemList/ScrollContainer scroll-margin
  items (GH-121480/GH-121913)
- **No theme-item rename is stated** by the 4.8 migration guide or changelog
  — the project's `Button` `font_*_color`-class 4.x rows have no stated
  rename (verified stated-absence, 2026-12-10)

### 4.7 Changes
- **`RichTextLabel` image sizing**: `add_image()`/`update_image()` width and
  height are `float` + `RichTextLabel.ImageUnit` units (was
  `width_in_percent`/`height_in_percent` bools); enum
  `UPDATE_WIDTH_IN_PERCENT` → `UPDATE_WIDTH_UNIT` (GH-112617); BBCode
  font-relative sizes work: `[img height=1em]`
- **Accessibility API on `AccessibilityServer`**: enums/methods moved off
  `DisplayServer`; `Control.accessibility_live` type change rides it
  (GH-116839); `FOCUS_ACCESSIBILITY` focus mode added; landmark navigation
  (GH-114449)
- **Container-friendly offset transforms**: `Control.offset_transform_*`
  family — transforms inside container children without touching layout;
  default `visual_only` leaves hit testing untouched (GH-87081)
- **`VirtualJoystick`** built-in Control node (Fixed/Dynamic) (GH-110933)
- **`TabContainer.all_tabs_in_front`** is now useless (GH-118623);
  PopupMenu gained a search bar

### 4.6 Changes
- **Dual-focus system**: mouse/touch focus split from keyboard/gamepad
  focus; visual feedback follows keyboard/gamepad focus only
- Foldable/recursive-disable era already active

### 4.5 Changes (in training data — verify)
- **`FoldableContainer`** collapsible sections (GH-102346)
- **Recursive disable**: one property disables mouse/focus interactions
  across an entire Control hierarchy

### 4.4 Changes (near cutoff — verify)
- `RichTextLabel.push_meta` gains `tooltip` (GH-99481);
  `GraphEdit.connect_node` gains `keep_alive` (GH-97449);
  `frame_rect_changed` `Vector2` → `Rect2`

## Current API Patterns

### Theme and Style (4.6+)
```gdscript
# Theme resources; per-node control via theme_override_* properties.
# Editor theme is the "Modern" default since 4.6 (Classic restores old look).
```

### Focus Management (4.6+ dual-focus)
```gdscript
# grab_focus() = keyboard/gamepad focus (gets visuals). Mouse/touch "focus"
# does not. Design custom focus visuals around keyboard/gamepad focus.
# 4.7: FOCUS_ACCESSIBILITY = focus only while a screen reader is active.
```

### FoldableContainer (4.5+)
```gdscript
# Collapsible/accordion sections; groups for tab-like fold behavior.
```

### Recursive Disable (4.5+)
```gdscript
# Disable mouse/focus interactions for a whole subtree via the recursive
# disable property instead of walking children.
```

### Localization-Ready UI (best practice)
```gdscript
# tr() on display strings; autotranslate on roots; bilingual layout test via
# the editor's live translation preview (4.5+).
```

## Common Mistakes
- Building RTL image calls with the pre-4.7 `width_in_percent` signature
  (GH-112617)
- Reading accessibility enums from `DisplayServer` — moved to
  `AccessibilityServer` (GH-116839)
- Designing focus visuals that assume mouse-click focus shows feedback (4.6
  dual-focus split)
- Forgetting `offset_transform_*` visual-only default when offset-hit-testing
  is actually wanted (set `visual_only` deliberately, 4.7)
- Using `TabContainer.all_tabs_in_front` expecting behavior (now useless)

🤖 Co-authored with AI: OpenCode (huggingface/zai-org/GLM-5.3-Flash)
