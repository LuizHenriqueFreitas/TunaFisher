extends GdUnitTestSuite
## Main behavior of the night: at dawn, the night ends and the player freezes.

const NIGHT_SCENE: String = "res://night/night.tscn"
const SHORT_NIGHT_SECONDS: float = 0.5
const SIGNAL_TIMEOUT_MS: int = 3000


func test_dawn_finishes_night_and_freezes_player() -> void:
	var runner: GdUnitSceneRunner = scene_runner(NIGHT_SCENE)
	var night: Night = runner.scene() as Night
	var clock: NightClock = runner.find_child("NightClock") as NightClock
	var player: Player = runner.find_child("Player") as Player
	clock.duration_seconds = SHORT_NIGHT_SECONDS

	await runner.await_signal("night_finished", [night.order], SIGNAL_TIMEOUT_MS)

	# The order was generated with the species configured in the scene.
	assert_int(night.order.missing_total()).is_equal(OrderRules.fish_count(night.night_number))
	var frozen_at: Vector3 = player.global_position
	runner.simulate_action_press("move_forward")
	await await_millis(500)
	runner.simulate_action_release("move_forward")
	assert_vector(player.global_position).is_equal_approx(frozen_at, Vector3.ONE * 0.01)
