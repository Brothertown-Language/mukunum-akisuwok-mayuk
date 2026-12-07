extends Control

class_name BaseMenu

@onready var _sfx:SoundFx = $_SoundFx
@onready var _music:Music = $_Music

var screen_size:Vector2
var container:Node

signal main_menu

const MAIN_MENU_SCENE := "res://scenes/menus/main_menu/main_menu.tscn"

func _init() -> void:
	# loader-routed menu↔menu edge (#33 R-2 → #43 R-2/R-6): every sub-menu's
	# main_menu edge returns to the template main menu
	if self is StartMenu:
		return
	# guarded: a menu re-entering the tree never re-connects the edge (the
	# duplicate-connect class the #43 trace recorded). 4.x is_connected takes
	# only the signal name — the exact-callable check reads get_connections().
	var already_wired := false
	for c in main_menu.get_connections():
		if c["callable"] == _on_main_menu_requested:
			already_wired = true
			break
	if not already_wired:
		main_menu.connect(_on_main_menu_requested)

func _on_main_menu_requested() -> void:
	# #43 R-2/R-6: a sub-menu presented by the template menu closes in place;
	# standalone edges route the template main menu
	var presenting := _find_presenting_main_menu()
	if presenting != null:
		MenuSwapFade.fade_to(func() -> void:
			presenting._close_sub_menu())
		return
	MenuSwapFade.fade_to(func() -> void:
		SceneLoader.load_scene(MAIN_MENU_SCENE))

func _find_presenting_main_menu() -> MainMenu:
	var n: Node = self
	while n.get_parent() != null:
		n = n.get_parent()
		if n is MainMenu and n.get("sub_menu") == self:
			return n
	return null

func _nav_to_start_menu() -> void:
	MenuSwapFade.fade_to(func() -> void:
		SceneLoader.load_scene(MAIN_MENU_SCENE))

func _ready() -> void:
	screen_size = DisplayServer.screen_get_size()
	
func menu_music() -> void:
	_music.stop()
	_music.list=["res://audio/music/DoKashiteru_-_Yiourgh.ogg"]
	_music.play()

func _connect(sig:String, target:Object, method:String, binds: Array=[], flags: int =0) -> void:
	if not has_signal(sig):
		return
	var _x: Error = super.connect(sig, Callable(target, method).bind(binds), flags)

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("btn_select"):
		emit_signal("main_menu")

func sfx() -> void:
	_sfx.effect(Consts.fx.box_moved)

func _exit_tree() -> void:
	_music.list=[]
	_music.stop()
