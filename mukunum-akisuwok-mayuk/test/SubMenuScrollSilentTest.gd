extends GdUnitTestSuite
## Sub-menu scroll stays silent (#65, absorbs #66). Tier: pr-validation
## (runs at PR-check time only, dispositioned at merge - never a default
## suite run). The scroll-sound defect (both reported surfaces, one
## mechanism): a sub-menu overlay leaves the underlay main menu live - its
## move hooks (focus_entered -> _r6_move_sfx) fire on every navigator grab
## the scroll's up/down actions produce, each grab playing the move blip
## through the flow's $_SoundFx (the #46 R-6 chain, #53 R-4). SC-1/SC-2:
## with the surface presented through the menu flow, driving the custom
## up/down actions across the traversal produces zero Fx-path playback
## starts and holds the Fx bus peak at the silence floor (the -60 dB bound;
## the #46 probe's audible band reads >-40 dB). SC-3 (negative control):
## the presented main menu's own focus moves still blip. Corroborated by
## the run's captured audio_capture.wav (#60).

const SILENCE_FLOOR_DB := -60.0
const AUDIBLE_DB := -40.0
const BOOT_FRAMES := 60
const OPEN_FRAMES := 90 # the 0.25s swap-fade window (#63 precedent)
const MOVES := 12 # a full wrap-around traversal of the five entries
const FLOOR := -100.0

func _wait_frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func _fx_players() -> Array:
	var found: Array = []
	_collect_fx_players(get_tree().root, found)
	return found

func _collect_fx_players(node: Node, found: Array) -> void:
	for child in node.get_children():
		if child is SoundFx and child.is_inside_tree():
			found.append(child)
		_collect_fx_players(child, found)

func _any_sfx_playing() -> bool:
	for p in _fx_players():
		if p.playing:
			return true
	return false

func _tick(state: Dictionary) -> void:
	# one physics frame + one sample: new Fx-path playback starts, the Fx
	# bus peak, and navigator focus movement - the sampling is continuous
	# across the whole traversal (a press's grab lands in later frames; a
	# windowed sampler reads the transitions that fall between windows)
	await get_tree().physics_frame
	var players := _fx_players()
	var starts: int = state["starts"]
	for p in players:
		var pid: int = p.get_instance_id()
		if p.playing and not bool(state["was"].get(pid, false)):
			starts += 1
		state["was"][pid] = p.playing
	state["starts"] = starts
	var peak := AudioServer.get_bus_peak_volume_left_db(AudioServer.get_bus_index("Fx"), 0)
	if peak > state["peak"]:
		state["peak"] = peak
	var owner_node := get_tree().root.get_viewport().gui_get_focus_owner()
	if owner_node != state["prev"] and owner_node is Button:
		state["moves_seen"] += 1
	state["prev"] = owner_node

func _drive_scroll(flow: Node, moves: int) -> Dictionary:
	# drives the custom up/down actions across the traversal and samples
	# every physics frame (the underlay navigator reads exactly these
	# actions in its _physics_process); waits for Fx-path silence before
	# each press so every blip's start is countable
	var state := {"starts": 0, "peak": FLOOR, "was": {}, "moves_seen": 0, "prev": null}
	for p in _fx_players():
		state["was"][p.get_instance_id()] = p.playing
	for i in moves:
		for dir in ["down", "up"]:
			var quiet := 0
			while _any_sfx_playing() and quiet < 240:
				await _tick(state)
				quiet += 1
			Input.action_press(dir)
			await _tick(state)
			Input.action_release(dir)
			for j in 3:
				await _tick(state)
	for j in 10:
		await _tick(state)
	return {"starts": state["starts"], "peak": state["peak"], "moves_seen": state["moves_seen"]}

func _present(flow: Node, presser: String) -> void:
	# presents the sub-menu surface through the menu flow itself (the
	# swap-fade deferral carries the open, the #63 precedent's window)
	flow.call(presser)
	await _wait_frames(OPEN_FRAMES)
	assert_object(flow.sub_menu).is_not_null() \
		.override_failure_message("the presented sub-menu never opened")

func _boot_flow() -> Node:
	var flow: Node = auto_free(load("res://scenes/menus/main_menu/main_menu.tscn").instantiate())
	get_tree().root.add_child(flow)
	await _wait_frames(BOOT_FRAMES)
	return flow

func test_how_to_play_scroll_is_silent() -> void:
	var flow := await _boot_flow()
	await _present(flow, "_on_how_to_play_button_pressed")
	var res := await _drive_scroll(flow, MOVES)
	# the mechanism actually ran: the navigated grabs moved focus during
	# the scroll (the grabs whose sound the gate must suppress)
	assert_int(res["moves_seen"]).is_greater(0) \
		.override_failure_message("scroll drove no navigator grab - the drive is inert")
	assert_int(res["starts"]).is_equal(0) \
		.override_failure_message("SC-1: %d Fx playback starts during the how-to-play scroll traversal" % res["starts"])
	assert_float(res["peak"]).is_less_equal(SILENCE_FLOOR_DB) \
		.override_failure_message("SC-1: Fx bus peak %.1f dB above the %.0f dB silence floor during the how-to-play scroll" % [res["peak"], SILENCE_FLOOR_DB])

func test_about_scroll_is_silent() -> void:
	var flow := await _boot_flow()
	await _present(flow, "_on_credits_button_pressed")
	var res := await _drive_scroll(flow, MOVES)
	assert_int(res["moves_seen"]).is_greater(0) \
		.override_failure_message("scroll drove no navigator grab - the drive is inert")
	assert_int(res["starts"]).is_equal(0) \
		.override_failure_message("SC-2: %d Fx playback starts during the about scroll traversal" % res["starts"])
	assert_float(res["peak"]).is_less_equal(SILENCE_FLOOR_DB) \
		.override_failure_message("SC-2: Fx bus peak %.1f dB above the %.0f dB silence floor during the about scroll" % [res["peak"], SILENCE_FLOOR_DB])

func test_main_menu_move_sound_persists() -> void:
	# SC-3 negative control: no sub-menu presented - the delivered move
	# sound fires per focus move (the gate never fires on the presented
	# surface)
	var flow := await _boot_flow()
	assert_object(flow.sub_menu).is_null()
	var res := await _drive_scroll(flow, MOVES)
	assert_int(res["starts"]).is_greater_equal(MOVES * 3 / 4) \
		.override_failure_message("SC-3: only %d Fx playback starts across %d moves - the delivered move sound did not persist" % [res["starts"], MOVES])
	assert_float(res["peak"]).is_greater(AUDIBLE_DB) \
		.override_failure_message("SC-3: Fx bus peak %.1f dB stayed inaudible across the move sequence" % res["peak"])
