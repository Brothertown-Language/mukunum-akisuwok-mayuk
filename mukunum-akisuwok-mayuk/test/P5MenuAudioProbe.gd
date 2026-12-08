extends GdUnitTestSuite
## P5 menu-audio/settings probes (#46). Tier: regression (default-run,
## mark-on-creation). The R-6 amendment: the move-effect audibility through
## the shared listener (the Fx bus peak above -40 dB), the main menu's move
## hook (a focus change rides the same chain). The R-7 amendment: the stored
## percent settings ride the boot-apply setters to the buses.

const AUDIBILITY_DB := -40.0

func _sample_fx_peak(frames: int) -> float:
	var fx := AudioServer.get_bus_index("Fx")
	var peak := -100.0
	for i in frames:
		await get_tree().process_frame
		var p := AudioServer.get_bus_peak_volume_left_db(fx, 0)
		if p > peak:
			peak = p
	return peak

func _controlled_levels() -> void:
	Utils.setMasterVolume(100)
	Utils.setFxVolume(75)

func _restore_stored_levels() -> void:
	var gs := GameSettings.new()
	Utils.setMasterVolume(gs.volume_master)
	Utils.setMusicVolume(gs.volume_music)
	Utils.setFxVolume(gs.volume_fx)

func test_sfx_chain_audible_through_shared_listener() -> void:
	# the R-6 chain: the shared menu base carries the listener; the move
	# effect plays and the Fx bus's peak rides above the audibility bound
	_controlled_levels()
	var menu: Node = auto_free((load("res://scenes/menus/menu_shell/menu_shell.tscn") as PackedScene).instantiate())
	get_tree().root.add_child(menu)
	await get_tree().process_frame
	assert_object(menu.get_node_or_null("MenuListener")).is_not_null()
	menu.sfx()
	var peak := await _sample_fx_peak(12)
	assert_float(peak).is_greater(AUDIBILITY_DB)
	menu.get_node("_SoundFx").stop()
	await get_tree().process_frame

func test_main_menu_focus_move_hook_blips() -> void:
	# the R-6 hook on the framework main menu: a focus change plays the
	# same effect through the same chain
	_controlled_levels()
	var menu: Node = auto_free((load("res://scenes/menus/main_menu/main_menu.tscn") as PackedScene).instantiate())
	get_tree().root.add_child(menu)
	await get_tree().process_frame
	await get_tree().process_frame
	var sfx: Node = menu.get_node_or_null("_SoundFx")
	assert_object(sfx).is_not_null()
	# the boot focus lands on NewGame; a focus move to the next entry blips
	var next: Button = menu.get_node("%OptionsButton")
	next.grab_focus()
	var peak := await _sample_fx_peak(12)
	assert_float(peak).is_greater(AUDIBILITY_DB)
	sfx.stop()
	await get_tree().process_frame

func test_boot_settings_setters_reach_buses() -> void:
	# the R-7 semantic: the stored percent values drive the buses through
	# the same setters the boot applies
	Utils.setMasterVolume(55)
	assert_float(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master"))).is_equal_approx(linear_to_db(0.55), 0.01)
	Utils.setMusicVolume(35)
	assert_float(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))).is_equal_approx(linear_to_db(0.35), 0.01)
	Utils.setFxVolume(75)
	assert_float(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Fx"))).is_equal_approx(linear_to_db(0.75), 0.01)
	_restore_stored_levels()
