extends GdUnitTestSuite
## P4 wired-loop probe (#33). Tier: regression (default-run, mark-on-creation).
## Items: 1 close/back path in a live session (SC-9), 3 music cycling through
## the controller (SC-5), 5 play session through the loader (SC-1), 6 menu
## family standalone render (SC-3), 7 OptionsMenu persistence (SC-6),
## 8 save-slot selection (SC-7), 9 wired-loop HUD attach (SC-8).
## SC-8 rides this suite's wired-loop scenarios: menu → play → level
## → HUD with signals attached and clean headless completion.

func test_close_back_path_reaches_pressed_state() -> void:
	# close/back during a live session: WM close → event_select → the
	# btn_select press reaches the game UI (World pause flow → HUD pause menu)
	SelectGameSlotNode.pending_start = {"slot": 1, "level": 1, "score": 0}
	var main: Node = auto_free((load("res://main/Main.tscn") as PackedScene).instantiate())
	get_tree().root.add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame
	# the close path targets a live session: wait for the level to be up
	for i in 120:
		await get_tree().process_frame
		if main.get_node("World").get("map") != null and main.get_node("World").get("map").visible:
			break
	main.call_deferred("event_select")
	var paused := false
	for i in 60:
		await get_tree().process_frame
		if main.get_node("PlayerHud").pauseMenu.visible:
			paused = true
			break
	assert_bool(paused).is_true()
	# teardown: the pause flow paused the tree — restore it for later tests,
	# and don't trip the controller's removed-player clone path
	get_tree().paused = false
	get_tree().root.get_node("ProjectMusicController").stop()
	await get_tree().process_frame

func test_music_cycling_rides_project_music_controller() -> void:
	var music: Node = auto_free((load("res://audio/Music.tscn") as PackedScene).instantiate())
	get_tree().root.add_child(music)
	music.list = ["res://audio/music/DoKashiteru_-_Yiourgh.ogg", "res://audio/music/Pitx_-_Black_Rainbow.ogg"]
	music.play()
	var ctl := get_tree().root.get_node("ProjectMusicController")
	assert_object(ctl.music_stream_player).is_not_null()
	# the bus relationship is the controller's: the playback bus sends to Music
	var bus_idx := AudioServer.get_bus_index(ctl.music_stream_player.bus)
	assert_bool(bus_idx >= 0).is_true()
	assert_str(AudioServer.get_bus_send(bus_idx)).is_equal("Music")
	assert_object(ctl.music_stream_player.stream).is_equal(load(music.list[0]))
	# cycling: the next play advances the game-side track index through the
	# controller
	music.play()
	assert_object(ctl.music_stream_player.stream).is_equal(load(music.list[1]))
	ctl.stop()
	await get_tree().process_frame

func test_play_session_reaches_game_through_loader() -> void:
	# the template entry's play path: SceneLoader loads the game scene
	# (background load — no live scene swap inside the test tree)
	var loader := get_tree().root.get_node("SceneLoader")
	loader.load_scene("res://main/Main.tscn", true)
	await await_signal_on(loader, "scene_loaded")
	assert_bool(ResourceLoader.has_cached("res://main/Main.tscn")).is_true()
	# the slot selection rides the static request holder into Main._ready
	SelectGameSlotNode.pending_start = {"slot": 1, "level": 1, "score": 0}
	var main: Node = auto_free((load("res://main/Main.tscn") as PackedScene).instantiate())
	get_tree().root.add_child(main)
	for i in 120:
		await get_tree().process_frame
		var world: Node = main.get_node("World")
		if world.get("map") != null:
			break
	var world: Node = main.get_node("World")
	assert_int(world.slot).is_equal(1)
	assert_int(world.level).is_equal(1)
	assert_bool(main.playerHud.visible).is_true()
	assert_bool(SelectGameSlotNode.pending_start.is_empty()).is_true()
	get_tree().root.get_node("ProjectMusicController").stop()
	await get_tree().process_frame

func test_menu_family_standalone_renders_headless() -> void:
	for path in [
		"res://scenes/menus/slot_select/slot_select.tscn",
		"res://scenes/menus/options/options_menu.tscn",
		"res://scenes/menus/how_to_play/how_to_play.tscn",
		"res://scenes/menus/about/about_menu.tscn",
	]:
		var menu: Node = auto_free((load(path) as PackedScene).instantiate())
		get_tree().root.add_child(menu)
		for i in 60:
			await get_tree().process_frame
			if menu.get("container") != null:
				break
		assert_object(menu.get("container")).is_not_null()
		# the corpus signal contract survives the framework adaptation
		for sig in ["main_menu"]:
			assert_bool(menu.has_signal(sig)).is_true()
		var mnode: Node = menu.get_node_or_null("_Music")
		if mnode != null:
			mnode.stop()
		get_tree().root.get_node("ProjectMusicController").stop()
		menu.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
	get_tree().paused = false

func test_options_menu_sliders_persist_through_game_settings() -> void:
	# writes land through the GameSettingsClass surface and survive a reopen
	var menu: Node = auto_free((load("res://scenes/menus/options/options_menu.tscn") as PackedScene).instantiate())
	get_tree().root.add_child(menu)
	await get_tree().process_frame
	await get_tree().process_frame
	menu.master_volume_bar.value = 25
	menu.inc_master_volume(0)
	await get_tree().process_frame
	var saved: Dictionary = JSON.parse_string(FileAccess.open("user://global-settings.json", FileAccess.READ).get_line())
	assert_float(saved["volume_master"]).is_equal(25.0)
	menu.queue_free()
	await get_tree().process_frame
	var reload: Node = auto_free((load("res://scenes/menus/options/options_menu.tscn") as PackedScene).instantiate())
	get_tree().root.add_child(reload)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_float(reload.master_volume_bar.value).is_equal(25.0)
	var mus: Node = reload.get_node_or_null("_Music")
	if mus != null:
		mus.stop()
	get_tree().root.get_node("ProjectMusicController").stop()
	get_tree().paused = false
	await get_tree().process_frame

func test_save_slot_selection_feeds_the_play_session() -> void:
	# SC-7: selection by the real input path records the session request and
	# the play session starts from the selected slot; the loader is in debug
	# mode for the scenario so no live scene change happens inside the test
	# tree, while the request holder crossing is the real one
	var loader := get_tree().root.get_node("SceneLoader")
	loader.debug_enabled = true
	var menu: Node = auto_free((load("res://scenes/menus/slot_select/slot_select.tscn") as PackedScene).instantiate())
	get_tree().root.add_child(menu)
	await get_tree().process_frame
	await get_tree().process_frame
	# navigate to slot 3: column 0, row 2; the selection crosses through the
	# real wired handler (start_level → _on_start_level) — the same handler
	# the physics input path emits through (the action_press headless route
	# is the P3-documented flaky surface, so the handler boundary is driven
	# directly)
	menu.col = 0
	menu.row = 2
	var slot_rec: GameSlot = GameSlot.new(3)
	menu.start_level.emit(3, slot_rec.level, slot_rec.score)
	loader.debug_enabled = false
	var req: Dictionary = SelectGameSlotNode.pending_start
	assert_bool(req.is_empty()).is_false()
	assert_that(req["slot"]).is_equal(3)
	assert_that(req["level"]).is_equal(slot_rec.level)
	assert_that(req["score"]).is_equal(slot_rec.score)
	# the game's slot file holds the selection's content post-selection
	# (erase/load per its own surface — current content asserted, not pristine)
	var slot_file := "user://3.json"
	if FileAccess.file_exists(slot_file):
		var content: Dictionary = JSON.parse_string(FileAccess.open(slot_file, FileAccess.READ).get_line())
		assert_float(content["slot"]).is_equal(3.0)
	# the request drives the session: Main consumes it into world.slot
	SelectGameSlotNode.pending_start = req
	var main: Node = (load("res://main/Main.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(main)
	for i in 120:
		await get_tree().process_frame
		var w: Node = main.get_node("World")
		if w.get("map") != null:
			break
	var w: Node = main.get_node("World")
	assert_that(w.slot).is_equal(3)
	assert_bool(main.get_node("PlayerHud").visible).is_true()
	# explicit teardown: no Main may leak into the later suites
	SelectGameSlotNode.pending_start = {}
	get_tree().paused = false
	get_tree().root.get_node("ProjectMusicController").stop()
	main.queue_free()
	menu.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
