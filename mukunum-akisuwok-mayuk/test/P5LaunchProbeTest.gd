# The assembled-game launch probe — #40 item 3 (SC-3). The template path as a
# flow: menu entry state → the wired start edge → the in-game session state →
# the return-to-menu edge, headless under the vendored binary through
# scripts/run-tests.sh. Composition rides the P4 wired-path precedent:
# the loader runs in debug mode so no live scene swap lands inside the test
# tree; the asserted states are the flow's wired completion surfaces.
# Tier: regression (default gate).
extends GdUnitTestSuite


func test_assembled_launch_menu_start_game_back_to_menu() -> void:
	# --- menu entry state: the template main scene renders its menu surface
	var main_menu: Node = auto_free((load("res://scenes/menus/main_menu/main_menu.tscn") as PackedScene).instantiate())
	get_tree().root.add_child(main_menu)
	for i in 120:
		await get_tree().process_frame
		if main_menu.get("NewGameButton") != null \
				or main_menu.get_node_or_null("MenuContainer/MenuButtonsMargin/MenuButtonsContainer/MenuButtonsBoxContainer/NewGameButton") != null:
			break
	var new_game: Node = main_menu.get_node_or_null("MenuContainer/MenuButtonsMargin/MenuButtonsContainer/MenuButtonsBoxContainer/NewGameButton")
	assert_object(new_game).is_not_null()
	assert_bool(main_menu.visible if main_menu is CanvasItem else true).is_true()

	# --- the start edge: the game's wired slot-selection path records the
	# session request and drives the play session (the loader runs in debug
	# mode — P4's composition — so no live scene swap lands in the test tree)
	var loader := get_tree().root.get_node("SceneLoader")
	loader.debug_enabled = true
	var slot_menu: Node = auto_free((load("res://scenes/menus/slot_select/slot_select.tscn") as PackedScene).instantiate())
	get_tree().root.add_child(slot_menu)
	await get_tree().process_frame
	await get_tree().process_frame
	slot_menu.col = 0
	slot_menu.row = 0
	var slot_rec: GameSlot = GameSlot.new(1)
	slot_menu.start_level.emit(1, slot_rec.level, slot_rec.score)
	var req: Dictionary = SelectGameSlotNode.pending_start
	assert_bool(req.is_empty()).is_false()
	assert_that(req["slot"]).is_equal(1)

	# --- in-game: the session consumes the request into the wired world
	var main: Node = auto_free((load("res://main/Main.tscn") as PackedScene).instantiate())
	get_tree().root.add_child(main)
	var world: Node = main.get_node("World")
	for i in 240:
		await get_tree().process_frame
		if world.get("map") != null:
			break
	assert_int(world.slot).is_equal(1)
	assert_int(world.level).is_equal(slot_rec.level)
	assert_object(world.get("map")).is_not_null()
	assert_bool(main.playerHud.visible).is_true()
	assert_bool(world.get("map").visible).is_true()
	assert_bool(SelectGameSlotNode.pending_start.is_empty()).is_true()
	# the core loop's corridor state is live under the assembled flow: the
	# tracker holds the seeded corridor's challenge budget
	assert_that(dieTracker.getChallengeTotal()).is_greater(0)

	# --- the return-to-menu edge: the wired quit path routes the loader to
	# the menu (debug mode keeps the swap suite-safe; _scene_path is the
	# route's observable) and the session's surfaces clear
	main.quit_level()
	# the R-15 fade spans the route: the loader observable lands after the
	# fade's covered midpoint — the probe settles before the same assertion
	for i in 120:
		if loader.is_loading_scene("res://scenes/menus/main_menu/main_menu.tscn"):
			break
		await get_tree().process_frame
	assert_bool(loader.is_loading_scene("res://scenes/menus/main_menu/main_menu.tscn")).is_true()
	assert_bool(main.playerHud.visible).is_false()
	assert_bool(main.playerHud.pauseMenu.visible).is_false()
	assert_bool(get_tree().paused).is_false()

	# --- teardown: no session nor menu music leaks into the later suites
	SelectGameSlotNode.pending_start = {}
	get_tree().paused = false
	get_tree().root.get_node("ProjectMusicController").stop()
	main.queue_free()
	slot_menu.queue_free()
	loader.debug_enabled = false
	await get_tree().process_frame
	await get_tree().process_frame
