extends "res://addons/maaacks_game_template/examples/scenes/menus/main_menu/main_menu.gd"
class_name MainMenuGameFlow
## The game's main-menu flow (#43): the source action set rides the template
## framework. Play routes the game's slot-select surface; Options and About
## open as framework sub-menus; a How to Play button joins the set. The
## template's dead save-state machinery never runs from this surface (R-8).

@export var how_to_play_packed_scene: PackedScene

@onready var how_to_play_button: Button = %HowToPlayButton
@onready var _sfx: SoundFx = $_SoundFx

func _ready() -> void:
	# the example layer's _ready shape with the dead-state checks left inert
	# (R-8: confirm_new_game=false and the buttons hidden and unwired keep
	# their guards early-returning)
	super._ready()
	# the 3.x's boot focus: the source's start menu starts focused on Play
	# (#53 R-4: the boot focus lands before the move hooks connect, so the
	# menu's opening focus never blips)
	%NewGameButton.grab_focus()
	# the 3.x's move blip rides the focus change itself (#53 R-4): every
	# entry's focus_entered plays the same effect through the delivered
	# chain (the hook the diagnosis showed missing)
	_r6_move_hooks = [
		%NewGameButton, %OptionsButton, %HowToPlayButton,
		%CreditsButton, %ExitButton,
	]
	for b in _r6_move_hooks:
		b.focus_entered.connect(_r6_move_sfx)
	how_to_play_button.pressed.connect(_on_how_to_play_button_pressed)
	if how_to_play_packed_scene == null:
		how_to_play_button.hide()
	# #63 R-1 (per-menu track selection): after a sub-menu close the
	# underneath surface's own track resumes through the controller's
	# adoption entry
	sub_menu_closed.connect(_on_sub_menu_closed)

# the close-side restore: after the sub-menu's exit-tree stop has already run
# (the R-9 frame deferral pattern), the main menu's own music player - kept
# alive through the sub-menu's drive - plays again through the controller
func _on_sub_menu_closed() -> void:
	var bg: AudioStreamPlayer = get_node_or_null("BackgroundMusicPlayer")
	var pc: Node = get_node("/root/ProjectMusicController")
	if bg == null or pc == null:
		return
	await get_tree().process_frame
	if bg.is_inside_tree() and not bg.playing:
		pc.play_stream_player(bg)

func new_game() -> void:
	# R-1: the play action routes the game's slot-select surface; the R-15 fade spans the swap
	MenuSwapFade.fade_to(func() -> void:
		SceneLoader.load_scene("res://scenes/menus/slot_select/slot_select.tscn"))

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

func _physics_process(_delta: float) -> void:
	# the 3.x start menu's input semantics on the framework's focus model (R-2's
	# gamepad carry): the pad navigates the menu and activates the focused entry
	# (up/down wrap as the source did), and btn_select jumps to Quit and quits
	# from there — the source's select-to-quit behavior carried
	var buttons: Array[Button] = [%NewGameButton as Button, %OptionsButton as Button, %HowToPlayButton as Button, %CreditsButton as Button, %ExitButton as Button]
	var focused := get_viewport().gui_get_focus_owner() as Button
	if focused == null:
		buttons[0].grab_focus()
		focused = buttons[0]
	var ix := buttons.find(focused)
	if ix < 0:
		return
	if Input.is_action_just_pressed("down"):
		ix = posmod(ix + 1, buttons.size())
	elif Input.is_action_just_pressed("up"):
		ix = posmod(ix - 1, buttons.size())
	elif Input.is_action_just_pressed("btn_select"):
		# the select-to-quit branch: Quit is grabbed below and its own
		# focus_entered hook carries the move sound
		ix = buttons.size() - 1
		buttons[ix].grab_focus()
		return
	elif Input.is_action_just_pressed("btn_a"):
		buttons[ix].pressed.emit()
		return
	else:
		return
	buttons[ix].grab_focus()

var _r6_move_hooks: Array[Button] = []

func _r6_move_sfx() -> void:
	# #65: while a sub-menu is presented, the underlay's navigated grabs
	# (the scroll's up/down actions re-focusing the hidden menu entries)
	# carry no sound - the scrolled surfaces stay silent; the presented
	# main menu's own move sound (R-6/#53 R-4) persists through the gate
	if sub_menu != null:
		return
	if _sfx != null:
		_sfx.effect(Consts.fx.box_moved)
