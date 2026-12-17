extends GdUnitTestSuite
## Main behavior of the helm: with the order complete, holding E on it ends the night; before
## that, it does nothing.

const NIGHT_SCENE: String = "res://night/night.tscn"
## In the cabin, facing the helm.
const PLAYER_AT_HELM: Vector3 = Vector3(0.0, 1.0, -4.6)
const WHEEL_CENTER: Vector3 = Vector3(0.0, 2.15, -5.55)
const HOLD_MS: int = 2200
const SIGNAL_TIMEOUT_MS: int = 3000


func test_holding_the_helm_with_the_order_complete_finishes_the_night() -> void:
	var runner: GdUnitSceneRunner = scene_runner(NIGHT_SCENE)
	var night: Night = runner.scene() as Night
	var player: Player = runner.find_child("Player") as Player
	var camera: Camera3D = runner.find_child("Camera3D") as Camera3D
	player.global_position = PLAYER_AT_HELM
	await await_millis(200)
	camera.look_at(WHEEL_CENTER)
	await await_millis(100)

	runner.simulate_action_press("interact")
	await await_millis(HOLD_MS)
	runner.simulate_action_release("interact")
	assert_bool(night.is_ended()).is_false()

	for fish: FishData in night.order.species():
		night.order.deliver(fish, night.order.required_count(fish))
	await await_millis(100)
	runner.simulate_action_press("interact")
	await runner.await_signal("night_finished", [night.order], SIGNAL_TIMEOUT_MS)
	runner.simulate_action_release("interact")

	assert_bool(night.is_ended()).is_true()
	assert_bool(night.order.is_complete()).is_true()
