extends "res://addons/maaacks_game_template/examples/scenes/menus/main_menu/main_menu.gd"
class_name MainMenuGameFlow
## The game's main-menu flow (#43): the source action set rides the template
## framework. Play routes the game's slot-select surface; Options and About
## open as framework sub-menus; a How to Play button joins the set. The
## template's dead save-state machinery never runs from this surface (R-8).

@export var how_to_play_packed_scene: PackedScene

@onready var how_to_play_button: Button = %HowToPlayButton

func _ready() -> void:
	# the example layer's _ready shape without the dead-state checks (R-8):
	# the base's wiring runs, the Continue/Level-Select machinery never does
	super._ready()
	how_to_play_button.pressed.connect(_on_how_to_play_button_pressed)
	if how_to_play_packed_scene == null:
		how_to_play_button.hide()

func new_game() -> void:
	# R-1: the play action routes the game's slot-select surface
	SceneLoader.load_scene("res://ui/menus/SelectGameSlot.tscn")

func _on_how_to_play_button_pressed() -> void:
	_open_sub_menu(how_to_play_packed_scene)
