class_name MenuSwapFade
extends CanvasLayer

## The app's menu-swap fade (R-15): the 3.x show_ui's fade-out-in behavior,
## re-implemented in the current Tween idiom — no source code carried.
## fade_to(swap) instances this layer on the scene tree root; the overlay
## covers, the swap callable runs at the covered midpoint, the overlay
## reveals, and the layer frees itself. A swap requested while a fade runs
## completes the running window first (the R-15 serialization edge case).

signal done

const DURATION := 0.25

static var _active: MenuSwapFade

@onready var overlay: ColorRect = $Overlay

static func fade_to(swap: Callable) -> void:
	if _active != null and is_instance_valid(_active):
		await _active.done
	_active = _spawn()
	_active.run(swap)

static func _spawn() -> MenuSwapFade:
	var tree := Engine.get_main_loop() as SceneTree
	var layer: MenuSwapFade = (load("res://scenes/menus/menu_swap_fade.tscn") as PackedScene).instantiate()
	tree.root.add_child(layer)
	return layer

func run(swap: Callable) -> void:
	var tween := create_tween()
	tween.tween_property(overlay, "color:a", 1.0, DURATION)
	tween.tween_callback(swap)
	tween.tween_property(overlay, "color:a", 0.0, DURATION)
	tween.tween_callback(_finish)

func _finish() -> void:
	_active = null
	done.emit()
	queue_free()
