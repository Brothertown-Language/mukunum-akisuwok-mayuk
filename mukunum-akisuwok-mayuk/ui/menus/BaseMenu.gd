extends Control

class_name BaseMenu

@onready var _sfx:SoundFx = $_SoundFx
@onready var _music:Music = $_Music

var screen_size:Vector2
var container:Node

signal main_menu

const START_MENU_SCENE := "res://ui/menus/StartMenu.tscn"

func _init() -> void:
	# loader-routed menu↔menu edge (#33 R-2): every sub-menu's main_menu
	# returns to the StartMenu scene; StartMenu handles its own selection
	if self is StartMenu:
		return
	main_menu.connect(_nav_to_start_menu)

func _nav_to_start_menu()->void:
	SceneLoader.load_scene(START_MENU_SCENE)

func _ready() -> void:
	screen_size = DisplayServer.screen_get_size()
	
func menu_music()->void:
	_music.stop()
	_music.list=["res://audio/music/DoKashiteru_-_Yiourgh.ogg"]
	_music.play()

func _connect(sig:String, target:Object, method:String, binds: Array=[], flags: int =0) -> void:
	if not has_signal(sig):
		return
	var _x = super.connect(sig, Callable(target, method).bind(binds), flags)

func _physics_process(_delta):
	if Input.is_action_just_pressed("btn_select"):
		emit_signal("main_menu")

func sfx()->void:
	_sfx.effect(Consts.fx.box_moved)

func _exit_tree() -> void:
	_music.list=[]
	_music.stop()
