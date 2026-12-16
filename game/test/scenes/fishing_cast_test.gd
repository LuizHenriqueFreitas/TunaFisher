extends GdUnitTestSuite
## Main behavior of the cast: the first click raises the rod and opens the meter, the second swings
## it, and the hook leaves the tip when it stops, flies over the railing, lands in the sea and stays
## waiting for the bite.

const NIGHT_SCENE: String = "res://night/night.tscn"
const PLAYER_ON_DECK: Vector3 = Vector3(0.0, 1.0, 1.0)
## A point in the sea, to starboard, at the player's head height: the camera looks at the horizon.
const SEA_LOOK_POINT: Vector3 = Vector3(40.0, 2.6, 1.0)
const WAITING_HINT: String = "Waiting for a bite..."


func test_two_clicks_cast_the_hook_into_the_sea() -> void:
	var runner: GdUnitSceneRunner = scene_runner(NIGHT_SCENE)
	var player: Player = runner.find_child("Player") as Player
	var camera: Camera3D = runner.find_child("Camera3D") as Camera3D
	var hook: FishingHook = runner.find_child("FishingHook") as FishingHook
	var hud_events: HudEvents = (runner.find_child("FishingRod") as FishingRod).hud_events
	var hints: Array[String] = []
	hud_events.hint_requested.connect(
		func(text: String, _seconds: float) -> void: hints.append(text)
	)
	var meters: Array[int] = [0, 0]
	hud_events.cast_meter_started.connect(func(_meter: CastMeter) -> void: meters[0] += 1)
	hud_events.cast_meter_finished.connect(func() -> void: meters[1] += 1)
	player.global_position = PLAYER_ON_DECK
	await await_millis(100)
	camera.look_at(SEA_LOOK_POINT)
	await await_millis(100)

	runner.simulate_action_pressed("primary_action")
	await await_millis(200)
	assert_int(meters[0]).is_equal(1)
	assert_bool(player.hands.state.tool_busy).is_true()
	assert_bool(hook.is_deployed()).is_false()

	runner.simulate_action_pressed("primary_action")
	await await_millis(4000)

	assert_int(meters[1]).is_equal(1)
	assert_int(hook.state).is_equal(FishingHook.State.FLOATING)
	# The hook is in the sea, to starboard and far from the player.
	assert_float(hook.global_position.x).is_greater(3.0)
	assert_float(hook.global_position.y).is_between(-1.5, 0.5)
	assert_array(hints).contains([WAITING_HINT])
	# The drawn line goes from the rod's tip to the hook, in the world.
	var line: Node3D = runner.find_child("FishingLine") as Node3D
	var tip: Node3D = runner.find_child("Tip") as Node3D
	var drawn: MeshInstance3D = line.get_child(0) as MeshInstance3D
	var vertices: PackedVector3Array = drawn.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var first: Vector3 = drawn.global_transform * vertices[0]
	var last: Vector3 = drawn.global_transform * vertices[vertices.size() - 1]
	assert_float(first.distance_to(tip.global_position)).is_less(0.05)
	assert_float(last.distance_to(hook.global_position)).is_less(0.3)


func test_every_cast_leaves_from_the_rod_tip_even_after_the_hook_was_stowed_far_away() -> void:
	var runner: GdUnitSceneRunner = scene_runner(NIGHT_SCENE)
	var player: Player = runner.find_child("Player") as Player
	var camera: Camera3D = runner.find_child("Camera3D") as Camera3D
	var hook: FishingHook = runner.find_child("FishingHook") as FishingHook
	var tip: Node3D = runner.find_child("Tip") as Node3D
	player.global_position = PLAYER_ON_DECK
	await await_millis(100)
	camera.look_at(SEA_LOOK_POINT)
	await await_millis(100)

	# Different times between the clicks, because the failure depended on when the input arrived
	# relative to the physics step.
	var gaps_ms: Array[int] = [30, 120, 260, 410, 560, 700]
	var starts: Array[float] = []
	for gap_ms: int in gaps_ms:
		runner.simulate_action_pressed("primary_action")
		await await_millis(gap_ms)
		runner.simulate_action_pressed("primary_action")
		for _frame: int in 120:
			await get_tree().physics_frame
			if hook.is_deployed():
				break
		await get_tree().physics_frame
		starts.append(hook.global_position.distance_to(tip.global_position))
		# Lets it fly a few meters and reels in: the next cast starts with the hook stowed far away.
		await await_millis(500)
		runner.simulate_action_pressed("secondary_action")
		await await_millis(100)

	# One frame of flight at 40 m/s covers less than 0.7 m.
	for start: float in starts:
		assert_float(start).is_less(1.5)


func test_the_rod_rises_while_charging_and_the_hook_leaves_only_when_the_swing_ends() -> void:
	var runner: GdUnitSceneRunner = scene_runner(NIGHT_SCENE)
	var player: Player = runner.find_child("Player") as Player
	var camera: Camera3D = runner.find_child("Camera3D") as Camera3D
	var hook: FishingHook = runner.find_child("FishingHook") as FishingHook
	var grip: Node3D = runner.find_child("Grip") as Node3D
	var swing: RodSwing = runner.find_child("RodSwing") as RodSwing
	var hud_events: HudEvents = (runner.find_child("FishingRod") as FishingRod).hud_events
	var closed: Array[int] = [0]
	hud_events.cast_meter_finished.connect(func() -> void: closed[0] += 1)
	var rest: float = grip.rotation.x
	player.global_position = PLAYER_ON_DECK
	await await_millis(100)
	camera.look_at(SEA_LOOK_POINT)
	await await_millis(100)

	runner.simulate_action_pressed("primary_action")
	await await_millis(400)
	# With the meter open, the rod is raised backwards.
	assert_float(rad_to_deg(grip.rotation.x - rest)).is_between(
		swing.raise_degrees - 5.0, swing.raise_degrees + 5.0
	)

	runner.simulate_action_pressed("primary_action")
	await await_millis(60)
	# The second click has already locked the power (the meter closed), but the rod is still in the
	# swing.
	assert_int(closed[0]).is_equal(1)
	assert_bool(hook.is_deployed()).is_false()

	await await_millis(int(swing.swing_seconds * 1000.0) + 200)
	assert_bool(hook.is_deployed()).is_true()
	assert_float(grip.rotation.x).is_between(rest - 0.01, rest + 0.01)


func test_cancelling_while_charging_frees_the_hands_and_closes_the_meter() -> void:
	var runner: GdUnitSceneRunner = scene_runner(NIGHT_SCENE)
	var player: Player = runner.find_child("Player") as Player
	var hud_events: HudEvents = (runner.find_child("FishingRod") as FishingRod).hud_events
	var closed: Array[int] = [0]
	hud_events.cast_meter_finished.connect(func() -> void: closed[0] += 1)
	await await_millis(100)

	runner.simulate_action_pressed("primary_action")
	await await_millis(100)
	runner.simulate_action_pressed("secondary_action")
	await await_millis(100)

	assert_bool(player.hands.state.tool_busy).is_false()
	assert_int(closed[0]).is_equal(1)
