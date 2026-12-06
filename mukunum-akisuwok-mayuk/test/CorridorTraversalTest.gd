# The corridor traversal suite — #40 item 1 (SC-1). The source scratch-harness
# pattern (the retired scratch driver; its read-only sibling
# NumbersMaze.godot keeps the original) ported onto the committed gdUnit
# surface: seeded generation (map.level=16, rng.seed contract), the portal
# walk (randomPortal, player placed at the walked portal), dice spawned at
# portals, and the dieTracker.in_play()/chain_completed() observation points
# — with the P3 loop-state anchors (tracker accounting, chain completion,
# challenge advance) asserted at the traversal's states, plus #30's recorded
# corridor riders (SC-7): the Challenges wrap branch past level 1000 and the
# player's 4-item carry-cap growl boundary. Asserts ride deterministic
# accounting (in-play counts, chain values, challenge matching), never layout
# coordinates. Template-neutral — no menu path.
# Tier: regression (default gate).
extends GdUnitTestSuite

const TELEPORT_TOLERANCE := Vector2(48.0, 48.0)
const CORRIDOR_LEVEL := 16


class TraversalRecorder:
	var challenges: Array = []
	var scores: Array = []

	func watch(level_map: LevelMap) -> void:
		level_map.challenge_changed.connect(func (n: int) -> void: challenges.append(n))
		level_map.score_add.connect(func (n: int) -> void: scores.append(n))


func after_test() -> void:
	for action in ["btn_x", "btn_y", "btn_a", "right", "left", "up", "down",
			"move_to"]:
		Input.action_release(action)


func _boot_corridor(level: int = CORRIDOR_LEVEL) -> WorldNode:
	# the Main.tscn $World subtree shape the scratch driver mirrors, booting
	# the seeded level (the scratch pattern's map.level=16) through the real
	# World wiring
	var world_node: WorldNode = WorldNode.new()
	world_node.name = "CorridorWorld"
	world_node.slot = 0
	auto_free(world_node)
	var camera := Camera2D.new()
	auto_free(camera)
	get_tree().root.add_child(camera)
	get_tree().root.add_child(world_node)
	world_node.camera = camera
	world_node.load_level(level)
	for _i in range(1200):
		if is_instance_valid(world_node.map) and world_node.map.mg != null \
				and is_instance_valid(world_node.player):
			break
		await get_tree().physics_frame
	assert_that(is_instance_valid(world_node.map)).is_true()
	assert_that(world_node.map.mg).is_not_null()
	assert_that(is_instance_valid(world_node.player)).is_true()
	return world_node


func _spawn_die(world_node: WorldNode) -> DieNode:
	# dice spawn through the real addDie flow (the seeded portal walk's other
	# half: addDie places at randomPortal), gated on the tracker's dieTime
	var known: Dictionary = {}
	for die in get_tree().get_nodes_in_group(Consts.GROUP_DICE):
		known[die] = true
	dieTracker.dieTime = true
	for _i in range(600):
		for die in get_tree().get_nodes_in_group(Consts.GROUP_DICE):
			if not known.has(die):
				return die
		await get_tree().physics_frame
	return null


func _teleport(world_node: WorldNode, position: Vector2) -> void:
	world_node.player.setGlobalPosition(position)
	for _i in range(240):
		if world_node.player.global_position.distance_to(position) \
				< TELEPORT_TOLERANCE.length():
			return
		await get_tree().physics_frame
	assert_that(world_node.player.global_position.distance_to(position)) \
			.is_less(48.0)


func _place_die(lm: LevelMap, position: Vector2, value: int) -> DieNode:
	# the scratch pattern's direct dice-at-portals placement (the carry-cap
	# rider tests the player's pickup cap, which is independent of the
	# tracker's pacing — isDieTime gates real spawns on the in-play sum vs
	# challengeMax, so paced spawns cannot supply five dice at this level)
	var die: DieNode = PackedScenes.DieNode.instantiate()
	lm.itemsGroup.add_child(die)
	die.add_to_group(Consts.GROUP_DICE)
	die.value = value
	die.global_position = position
	return die


func _pickup_with_ray(world_node: WorldNode, die: DieNode) -> bool:
	# the simulated-input pickup: hold the die in the pickup-ray beam through
	# the freeze -> set -> tap window (a RigidBody2D's body transform sync
	# overwrites a position set every physics step)
	var ray: RayCast2D = null
	for r in world_node.player.rays:
		var local: Vector2 = r.target_position
		if local.y > 0 and absf(r.rotation) < 0.1:
			ray = r
			break
	assert_that(ray).is_not_null()
	for _attempt in range(3):
		die.freeze = true
		die.global_position = ray.to_global(ray.target_position * 0.9)
		Input.action_press("btn_x")
		await get_tree().physics_frame
		Input.action_release("btn_x")
		await get_tree().physics_frame
		if world_node.player.items.has(die):
			break
	return world_node.player.items.has(die)


func test_seeded_generation_runs_the_corridor_and_the_portal_walk_lands_at_cell_centers() -> void:
	# the scratch pattern's seeded generation: map.level=16 (rng.seed=map.level)
	var world_node := await _boot_corridor()
	var lm := world_node.map
	assert_that(lm.level).is_equal(CORRIDOR_LEVEL)
	assert_that(lm.mg.rseed).is_equal(CORRIDOR_LEVEL)
	assert_that(lm.rng.seed).is_equal(CORRIDOR_LEVEL)
	assert_that(lm.portals.is_empty()).is_false()
	# trap row 1's anchor at corridor scale: portals are cell centers (the
	# map_to_local center semantics) and lie on floor cells
	for portal in lm.portals:
		var cell: Vector2i = lm.map.local_to_map(portal)
		assert_that(lm.map.map_to_local(cell)).is_equal(portal)
	# the portal walk: randomPortal() hands out members of the portal set
	var walked: Vector2 = lm.randomPortal()
	assert_that(walked == Vector2.ZERO).is_false()
	assert_that(lm.portals.has(walked)).is_true()
	# the scratch driver's placement: the player lands at the walked portal
	await _teleport(world_node, walked)
	assert_that(world_node.player.global_position.distance_to(walked)) \
			.is_less(48.0)
	# seed determinism: an independent generator at the same seed paints the
	# same maze as the corridor's (the scratch pattern's rng.seed contract)
	var repro: MazeGenerator = MazeGenerator.new()
	repro.rseed = CORRIDOR_LEVEL
	repro.level = CORRIDOR_LEVEL
	repro.generate()
	assert_that(repro.width).is_equal(lm.mg.width)
	assert_that(repro.height).is_equal(lm.mg.height)
	for y in range(0, repro.height):
		for x in range(0, repro.width):
			var a: MazeGenerator.MazeCell = repro.maze[x][y]
			var b: MazeGenerator.MazeCell = lm.mg.maze[x][y]
			assert_that(a.wall.s == b.wall.s and a.wall.w == b.wall.w \
					and a.wall.n == b.wall.n and a.wall.e == b.wall.e).is_true()


func test_dice_spawn_at_portals_and_the_tracker_accounting_observes_them() -> void:
	# the scratch driver's dice-at-portals pass, through the real addDie flow
	# (each die lands on a randomPortal cell center — the walk's placement)
	var world_node := await _boot_corridor()
	var lm := world_node.map
	var spawned: Array = []
	for _i in range(3):
		var die := await _spawn_die(world_node)
		assert_that(die).is_not_null()
		spawned.append(die)
		# each die settles at a portal cell center (a rigid body: within a
		# 1px settle tolerance of the center, never a wall cell)
		var cell: Vector2i = lm.map.local_to_map(die.global_position)
		assert_that(die.global_position.distance_to(lm.map.map_to_local(cell)) \
				).is_less(1.0)
	# the observation points, at corridor scale: in_play() sums every in-play
	# die's face, in_play_count() counts them, has_in_play() matches a value
	var expected_sum: int = 0
	var dice_in_play: Array = get_tree().get_nodes_in_group(Consts.GROUP_DICE)
	for die in dice_in_play:
		expected_sum += die.value
	assert_that(dieTracker.in_play()).is_equal(expected_sum)
	assert_that(dieTracker.in_play_count()).is_equal(dice_in_play.size())
	assert_that(dieTracker.in_play_count()).is_greater_equal(spawned.size())
	assert_that(dieTracker.has_in_play(spawned[0].value)).is_true()
	# chain observation baseline: with no chained explosions, the observation
	# point the scratch driver polls reads false and the chain sum is zero
	assert_that(dieTracker.chain_completed()).is_false()
	assert_that(dieTracker.in_chain()).is_equal(0)
	# the challenge budget accounting the seeded corridor initialized
	assert_that(dieTracker.getChallengeTotal()) \
			.is_equal(dieTracker.remaining + dieTracker.in_play()
					+ dieTracker.in_chain())


func test_portal_dice_chain_completes_and_advances_the_corridor_challenge() -> void:
	# the scratch driver's chain_completed() branch, driven through the real
	# detonation path: a portal die's value matched to the corridor challenge
	# detonates, the chain completes, the challenge advances
	var world_node := await _boot_corridor()
	var lm := world_node.map
	# align the corridor challenge with a valid face (the seeded corridor's
	# current challenge drives nextDie's matching)
	for _i in range(9):
		if lm.currentChallenge in dieTracker.valid_die_faces:
			break
		lm.nextChallenge()
	var challenge_before: int = lm.currentChallenge
	# the recorder watches after alignment: nextChallenge's own emissions must
	# not pre-fill the challenge history (the wait loop reads it)
	var recorder := TraversalRecorder.new()
	recorder.watch(lm)
	var die := await _spawn_die(world_node)
	assert_that(die).is_not_null()
	die.value = challenge_before
	var play_before: int = dieTracker.in_play()
	# the real detonation contact path: a PlayerFireball crossing the portal
	# die calls the die's explode(true) through the scene-wired contact
	# handler (the die is frozen in place so the crossing does not depend on
	# the corridor's portal adjacency or the rigid body's settle drift — the
	# pickup freeze-window precedent)
	die.freeze = true
	var fireball: PlayerFireballNode = PackedScenes.PlayerFireball.instantiate()
	auto_free(fireball)
	get_tree().root.add_child(fireball)
	fireball.global_position = die.global_position + Vector2(40, 0)
	fireball.apply_impulse(Vector2.LEFT * 1000, Vector2.ZERO)
	# the chain-handling math fires when the explosions finish
	for _i in range(1200):
		if not recorder.scores.is_empty():
			break
		await get_tree().physics_frame
	# the P3 anchors at the traversal's chain-completion state: the chain
	# matched the challenge — the corridor advanced it and scored the chain
	assert_that(recorder.scores.is_empty()).is_false()
	assert_that(recorder.scores[0]).is_equal(challenge_before)
	assert_that(lm.currentChallenge).is_not_equal(challenge_before)
	assert_that(recorder.challenges.back()).is_equal(lm.currentChallenge)
	# the chain observation point resets: the detonated die is freed and the
	# loop consumed the chain (the loop's own pacing keeps spawning corridor
	# dice, so in-play totals may grow — accounting stays the asserted fact)
	assert_that(is_instance_valid(die)).is_false()
	assert_that(dieTracker.chained_explosions.is_empty()).is_true()


func test_challenges_wrap_branch_resolves_wrapped_levels_deterministically() -> void:
	# #30's recorded rider (its §9 row, "never silent"): the Challenges wrap
	# branch at levels past 1000 — the range recomputes under the modulo and
	# the seeded shuffle keeps the resolution deterministic. 3.x-identical
	# behavior, asserted on the wrapped level's own values.
	var wrapped: Challenges = Challenges.new(1001, 999)
	auto_free(wrapped)
	assert_that(wrapped.challengeList.is_empty()).is_false()
	assert_that(wrapped.challengeList.size()).is_greater(0)
	for value in wrapped.challengeList:
		assert_that(value).is_between(1, 999)
	# the branch's own accounting identity: the constructor-computed total
	# equals the resolved challenge list's sum
	var sum_check: int = 0
	for value in wrapped.challengeList:
		sum_check += value
	assert_that(wrapped.challengeTotalValue).is_equal(sum_check)
	assert_that(wrapped.challengeMax).is_greater_equal(wrapped.challengeMin)
	# determinism at the same wrapped level: a second resolution with the
	# same seed resolves to the identical list (rng.seed=level)
	var wrapped_again: Challenges = Challenges.new(1001, 999)
	auto_free(wrapped_again)
	assert_that(wrapped_again.challengeList.size()).is_equal(wrapped.challengeList.size())
	for _i in wrapped.challengeList.size():
		assert_that(wrapped_again.challengeList[_i]).is_equal(wrapped.challengeList[_i])


func test_player_carry_cap_growl_boundary_holds_at_and_beyond_the_cap() -> void:
	# #30's recorded rider (its §9 row, "never silent"): the 4-item carry
	# cap — the growl branch fires and the 5th die does not attach. The
	# branch's observable on the wired surfaces is the no-attach boundary:
	# carried count stays at the cap, the 5th die's joint never exists.
	var world_node := await _boot_corridor()
	var lm := world_node.map
	var portal_spot: Vector2 = lm.randomPortal()
	await _teleport(world_node, portal_spot)
	# place 5 dice right at the player (the scratch pattern's direct
	# dice-at-portals shape), then attach 4 through the real pickup flow
	var carried: int = 0
	for _i in range(4):
		var die := _place_die(lm, world_node.player.global_position, _i % 6 + 1)
		var attached: bool = await _pickup_with_ray(world_node, die)
		assert_that(attached).is_true()
		carried = world_node.player.items.size()
		assert_that(carried).is_equal(_i + 1)
		# stash the carried dice beyond the rays' reach so the next beam
		# window's ray reads only the next die (a jointed die in the beam is
		# skipped by pickup_check — parked dice would blind it)
		for item in world_node.player.items:
			item.freeze = true
			item.global_position = world_node.player.global_position \
					+ Vector2(0, 600)
	assert_that(carried).is_equal(4)
	assert_that(world_node.player.items.size()).is_equal(4)
	# the 5th die: at the cap, the growl branch returns before any joint
	# exists — no attach, count unchanged
	var capped: DieNode = _place_die(lm, world_node.player.global_position, 6)
	var attached: bool = await _pickup_with_ray(world_node, capped)
	assert_that(attached).is_false()
	assert_that(world_node.player.items.size()).is_equal(4)
	assert_that(capped.joint == null or not is_instance_valid(capped.joint)) \
			.is_true()
	assert_that(world_node.player.items.has(capped)).is_false()
	# suite-safe teardown: the carried surface drains through the real drop
	# flow (btn_y) — joints released, carried list cleared — before the
	# world teardown, and the frozen stash returns to the drop flow's reach
	for item in world_node.player.items:
		item.freeze = false
		item.global_position = world_node.player.global_position + Vector2(0, 32)
	Input.action_press("btn_y")
	await get_tree().physics_frame
	Input.action_release("btn_y")
	await get_tree().physics_frame
	assert_that(world_node.player.items.is_empty()).is_true()
