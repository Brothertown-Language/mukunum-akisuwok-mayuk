extends "res://addons/maaacks_game_template/examples/scenes/menus/main_menu/main_menu.gd"
class_name MainMenuGameFlow
## The game's main-menu flow (#43): the source action set rides the template
## framework. Play routes the game's slot-select surface; Options and About
## open as framework sub-menus; a How to Play button joins the set. The
## template's dead save-state machinery never runs from this surface (R-8).

@export var how_to_play_packed_scene: PackedScene

@onready var how_to_play_button: Button = %HowToPlayButton

func _ready() -> void:
	# the example layer's _ready shape with the dead-state checks left inert
	# (R-8: confirm_new_game=false and the buttons hidden and unwired keep
	# their guards early-returning)
	super._ready()
	how_to_play_button.pressed.connect(_on_how_to_play_button_pressed)
	if how_to_play_packed_scene == null:
		how_to_play_button.hide()

func new_game() -> void:
	# R-1: the play action routes the game's slot-select surface; the R-15 fade spans the swap
	MenuSwapFade.fade_to(func() -> void:
		SceneLoader.load_scene("res://ui/menus/SelectGameSlot.tscn"))

# the sub-menu opens defer a frame after the prior sub-menu's teardown so a
# mid-setup controller clone cannot race the freed menu's removal (R-9)
func _on_options_button_pressed() -> void:
	MenuSwapFade.fade_to(_open_sub_menu_deferred.bind(options_packed_scene))

func _on_credits_button_pressed() -> void:
	MenuSwapFade.fade_to(_open_sub_menu_deferred.bind(credits_packed_scene))

func _on_how_to_play_button_pressed() -> void:
	MenuSwapFade.fade_to(_open_sub_menu_deferred.bind(how_to_play_packed_scene))

func _open_sub_menu_deferred(menu: PackedScene) -> void:
	# R-9: the controller adopts the presented menu's own music player on
	# entry; before the close frees it, stop it and release the controller's
	# tracking so the removal pass finds nothing to clone mid-setup
	var pc: Node = get_node("/root/ProjectMusicController")
	var tracked: AudioStreamPlayer = pc.music_stream_player
	if tracked != null and sub_menu != null and tracked.get_parent() == sub_menu:
		tracked.stop()
		pc.music_stream_player = null
	_close_sub_menu()
	await get_tree().process_frame
	_open_sub_menu(menu)
