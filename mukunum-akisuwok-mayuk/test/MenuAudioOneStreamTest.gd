extends GdUnitTestSuite
## Menu-audio one-stream discipline (#63). Tier: pr-validation (runs at
## PR-check time only, dispositioned at merge - never a default suite run).
## Drives the main-menu flow's options open/close cycles headless and samples
## every playing menu-stream player in the tree frame by frame; SC-1's pair,
## settle, and no-accumulation bounds assert in-test. "Menu-stream player" =
## an AudioStreamPlayer playing with bus == the controller's Music bus or the
## controller's blend bus (the adoption path moves adopted players onto the
## blend bus - the delivered blend design). SC-2's instrument is the runner
## run's engine error output: this test's cycle drives the not-in-tree play
## chain, and the run's captured console log is grepped for
## "Playback can only happen when a node is inside the scene tree" - zero rows
## is the SC-2 pass bar.

const CYCLES := 4
const TRANSITION_FRAMES := 90
const CLOSE_FRAMES := 8
const SETTLE_FRAMES := 60

func _wait_frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func _collect_playing(node: Node, found: Array) -> void:
	for child in node.get_children():
		if child is AudioStreamPlayer and child.playing and child.is_inside_tree():
			var blend_bus: StringName = get_node("/root/ProjectMusicController").blend_audio_bus
			if child.bus == &"Music" or child.bus == blend_bus:
				found.append(child)
		_collect_playing(child, found)

func _playing_music_players() -> Array:
	var found: Array = []
	_collect_playing(get_tree().root, found)
	return found

func _stream_paths(players: Array) -> Array:
	var out: Array = []
	for p: AudioStreamPlayer in players:
		out.append(p.stream.resource_path if p.stream != null else "")
	out.sort()
	return out

func _drive_options_cycle(flow: Node, samples: Array) -> Dictionary:
	# the open leg through the flow: the 0.25s swap fade spans the swap, the
	# sub-menu's music entry runs inside it; sample every frame across the
	# transition window (realtime-scaled: headless frames run above 60 fps)
	flow._on_options_button_pressed()
	for i in TRANSITION_FRAMES:
		await get_tree().process_frame
		samples.append(_playing_music_players().size())
	# the open-state identity: the sub-menu surface plays the menu-shell
	# track its menu_music() selected (the 3.x per-menu selection)
	var open_streams: Array = _stream_paths(_playing_music_players())
	# the close leg: the template close (the sub-menu frees; its shell
	# _exit_tree stop runs), then the settle window
	flow._close_sub_menu()
	await _wait_frames(CLOSE_FRAMES)
	var settle: Array = _playing_music_players()
	await _wait_frames(SETTLE_FRAMES)
	var hold: Array = _playing_music_players()
	return {"settle": settle.size(), "hold": hold.size(),
		"open_streams": open_streams,
		"settle_streams": _stream_paths(settle), "hold_streams": _stream_paths(hold)}

func _reset_controller_state() -> void:
	var pc: Node = get_node("/root/ProjectMusicController")
	pc.stop()
	pc.music_stream_player = null
	for child in pc.get_children():
		child.free()

func test_options_open_close_cycles_carry_one_stream() -> void:
	_reset_controller_state()
	var flow: Node = auto_free(load("res://scenes/menus/main_menu/main_menu.tscn").instantiate())
	# one flow across the whole cycle sequence: the delivered flow keeps the
	# main menu underlying every sub-menu open/close cycle
	get_tree().root.add_child(flow)
	await _wait_frames(60)
	# the boot adoption leaves the main menu's own track playing - the
	# settle base the cycle sequence rides on
	assert_int(_playing_music_players().size()).is_equal(1) \
		.override_failure_message("boot: %d playing menu streams, expected 1" % _playing_music_players().size())
	var max_playing := 0
	for cycle in CYCLES:
		var samples: Array = []
		var cycle_result: Dictionary = await _drive_options_cycle(flow, samples)
		for s in samples:
			max_playing = maxi(max_playing, s)
		assert_int(cycle_result["settle"]) \
			.override_failure_message("cycle %d settle carries %d playing menu streams" % [cycle, cycle_result["settle"]]) \
			.is_equal(1)
		assert_int(cycle_result["hold"]) \
			.override_failure_message("cycle %d settle hold carries %d playing menu streams" % [cycle, cycle_result["hold"]]) \
			.is_equal(1)
		# the per-menu track selection: the sub-menu's open carries the
		# menu-shell track, and the settle stream is the underneath surface's
		# own track (the main menu's start-menu track)
		assert_bool(cycle_result["open_streams"].has("res://audio/music/DoKashiteru_-_Yiourgh.ogg")) \
			.override_failure_message("cycle %d open plays %s, expected the menu-shell track" % [cycle, cycle_result["open_streams"]]).is_true()
		assert_bool(cycle_result["settle_streams"].has("res://audio/music-startmenu/George_Ellinas_-_Pulse_(George_Ellinas_remix).ogg")) \
			.override_failure_message("cycle %d settle plays %s, expected the start-menu track" % [cycle, cycle_result["settle_streams"]]).is_true()
		assert_bool(cycle_result["hold_streams"].has("res://audio/music-startmenu/George_Ellinas_-_Pulse_(George_Ellinas_remix).ogg")) \
			.override_failure_message("cycle %d settle hold plays %s, expected the start-menu track" % [cycle, cycle_result["hold_streams"]]).is_true()
		await _wait_frames(CLOSE_FRAMES)
	# SC-1's pair bound: at most the designed blend pair (2) inside a
	# replacement transition at every sampled frame, never more, never
	# accumulating across the sequence
	assert_int(max_playing) \
		.override_failure_message("peak %d simultaneous playing menu streams across the cycle sequence" % max_playing) \
		.is_less_equal(2)
	_reset_controller_state()
