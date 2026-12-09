extends Control

class_name GameMenuShell

@onready var _sfx:SoundFx = $_SoundFx
@onready var _music:Music = $_Music

var screen_size:Vector2
var container:Node

signal main_menu

const MAIN_MENU_SCENE := "res://scenes/menus/main_menu/main_menu.tscn"

func _init() -> void:
	# loader-routed menu↔menu edge (#33 R-2 → #43 R-2/R-6): every sub-menu's
	# main_menu edge returns to the template main menu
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
	MenuSwapFade.fade_to(func() -> void:
		SceneLoader.load_scene(MAIN_MENU_SCENE))

func _ready() -> void:
	screen_size = DisplayServer.screen_get_size()
	
@export_group("Music")
var _drove_menu_music := false

func menu_music() -> void:
	# #63 R-1 (one menu-audio stream, per-menu track selection): the shell
	# drives its own surface's selected track every open - the replacement
	# runs once through the controller's designed blend transition, never
	# layered, no re-drive churn re-fires past a single replacement. This is
	# the shared entry path: every sub-menu surface's _ready calls in here
	# (never per-surface patches).
	_music.stop()
	_drove_menu_music = true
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
	# #63 R-1: a shell that only rode the continuing menu stream does not stop
	# it on exit - the cycle's settle stream survives the open/close; a shell
	# whose own drive started the stream stops it
	if _drove_menu_music:
		_music.stop()
	_drove_menu_music = false
