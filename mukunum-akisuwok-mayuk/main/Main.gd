extends Node

#class_name Main

@onready var world:WorldNode = $World
@onready var ui: CanvasLayer = $UI
#onready var map:LevelMap = $World/LevelMap
@onready var player:PlayerNode = $World/Player
@onready var camera:Camera2D = $Camera2D
@onready var playerHud:PlayerHud = $PlayerHud

var game_settings:GameSettings

var is_tv:bool = false

func _notification(what: int) -> void:
	if what == Node.NOTIFICATION_WM_CLOSE_REQUEST:
		event_select()
		return

	#Android "back"
	if what == Node.NOTIFICATION_WM_GO_BACK_REQUEST:
		event_select()
		return

func event_select() -> void:
	var ev:InputEventAction = InputEventAction.new()
	ev.action="btn_select"
	ev.pressed=false
	Input.parse_input_event(ev)
	await get_tree().process_frame
	ev.pressed=true
	Input.parse_input_event(ev)

func _ready() -> void:

	print(" ")
	print("=== PLATFORM: "+OS.get_model_name()+" ["+OS.get_name()+"]")
	for argument in OS.get_cmdline_args():
		if argument.begins_with("--tv="):
			if argument == "--tv=true":
				is_tv = true
			else:
				is_tv = false
			break
	print("--- TV: "+str(is_tv))	
	print(" ")
	print("Physic iterations/second: "+str(Engine.physics_ticks_per_second))
	print(" ")
	
	game_settings = GameSettings.new()
	
	Utils.setFxVolume(game_settings.volume_fx)
	Utils.setMasterVolume(game_settings.volume_master)
	Utils.setMusicVolume(game_settings.volume_music)
		
	updateInputMap()
	addControllerMappings()
	world.camera=camera
# warning-ignore:return_value_discarded
	Input.joy_connection_changed.connect(joy_connection_changed)
	
# warning-ignore:return_value_discarded
	playerHud.quit_level.connect(quit_level)
# warning-ignore:return_value_discarded
	playerHud.resume_level.connect(resume_level)
	
	playerHud.visible=false
	playerHud.pauseMenu.visible=false
	
	# loader-routed session entry (#33 R-1): AFTER the HUD's initial state —
	# a pending slot request drives the session; no pending request hands
	# the tree back to the game's menu flow through the loader
	if SelectGameSlotNode.pending_start.is_empty():
		call_deferred("_nav_to_start_menu")
	else:
		var req:Dictionary = SelectGameSlotNode.pending_start
		SelectGameSlotNode.pending_start = {}
		start_level(req["slot"], req["level"], req["score"])
	
func updateInputMap() -> void:
	var event: = InputEventKey.new()
	event.keycode = 183 # the 3.x KEY_PERIODCENTERED middle-dot (value 183 verified against the live 3.6 KeyList; the 4.7 Key enum drops the name) -- TV Remote "enter"
	InputMap.action_add_event("btn_a", event)

"""
Load additionals to the most recent gamecontrollerdb.txt available at time of project build.
See also: https://github.com/gabomdq/SDL_GameControllerDB/blob/master/gamecontrollerdb.txt
"""
func addControllerMappings() -> void:
	var count:int = 0
	var f := FileAccess.open("res://gamepad/controllerdb.txt", FileAccess.READ)
	if f == null:
		return
	while not f.eof_reached():
		var mapping:String=f.get_line().strip_edges()
		if mapping.begins_with("#"):
			continue
		if mapping.is_empty():
			continue
		Input.add_joy_mapping(mapping, true)
		count+=1		
	f.close()
	print("Added/updated %d joypad mappings."%count)
	
func joy_connection_changed(index: int, connected: bool) -> void:
	if connected:
		print("Gamepad detected: "+Input.get_joy_guid(index)+", "+Input.get_joy_name(index))

func ui_clear() -> void:
	for child in ui.get_children():
		child.queue_free()
		
func quit_level() -> void:
	numberAudio.stop()
# warning-ignore:unsafe_method_access
	world.clear_level()
	playerHud.visible=false
	playerHud.pauseMenu.visible=false
	get_tree().paused=false
	_nav_to_start_menu()
	
func resume_level() -> void:
	get_tree().paused=false
	playerHud.pauseMenu.visible=false

func _nav_to_start_menu() -> void:
	# loader-routed game↔menu edges (#43 R-6/R-7); the R-15 fade spans the swap
	MenuSwapFade.fade_to(func() -> void:
		SceneLoader.load_scene("res://scenes/menus/main_menu/main_menu.tscn"))

func start_level(slot: int, level: int, score: int) -> void:	
	get_tree().paused=false
	ui_clear()
	(world as WorldNode).clear_level() #clear out previous game
	print("Start Level: "+str(slot)+", "+str(level)+", "+str(score))
	playerHud.visible=true
	playerHud.score.text=Utils.spaceSep(score)
	world.slot = slot
	world.score = score
	world.load_level(level)

func _on_World_pause_level() -> void:
	get_tree().paused=true
	playerHud.pauseMenu.visible=true

func _on_World_challenge_changed(number:int) -> void:
	if number<1:
		playerHud.challenge.text="ᏄᎳ! ᏄᎳ!"
		return
	var text:String = ChallengeAudioText.getCardinal(number)
	if number>world.level*2/3 - 4:
		var ctext:String = text+" ["+str(number)+"]"
		playerHud.challenge.text=ctext
		print("Challenge: "+ctext)
	else:
		var q:String="?"
		if number > 9:
			q = "??"
		if number > 99:
			q = "???"
		var ctext:String = text+" ["+q+"]"
		playerHud.challenge.text=ctext
		print("Challenge: "+ctext)

func _on_World_score_changed(number: int) -> void:
	playerHud.score.text=Utils.spaceSep(number)

func _on_World_start_level(slot: int, level: int, score: int) -> void:
	start_level(slot, level, score)
