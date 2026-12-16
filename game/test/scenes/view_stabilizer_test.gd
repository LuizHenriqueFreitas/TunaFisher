extends GdUnitTestSuite
## Main behavior of the sway compensation: with full compensation, the outside world
## appears still to the player's camera, even with an exaggerated sway and the player turned.

const NIGHT_SCENE: String = "res://night/night.tscn"


func test_full_compensation_keeps_the_outside_world_still_on_screen() -> void:
	var runner: GdUnitSceneRunner = scene_runner(NIGHT_SCENE)
	var sway: BoatSway = runner.find_child("OutsideWorld") as BoatSway
	var stabilizer: ViewStabilizer = runner.find_child("ViewStabilizer") as ViewStabilizer
	var camera: Camera3D = runner.find_child("Camera3D") as Camera3D
	sway.intensity = 6.0
	stabilizer.compensation = 1.0
	# The player looking to the side, so the boat's roll becomes pitch in the camera.
	stabilizer.look.rotate_y(PI * 0.5)

	await await_millis(1500)

	# Without sway, the camera would see the world turned only by the Head's orientation (the
	# player's plus the look to the side). With full compensation, that is what is left, at any
	# instant.
	var head: Node3D = stabilizer.look
	var seen: Basis = camera.global_basis.inverse() * sway.global_basis
	var expected: Basis = head.global_basis.inverse()
	(
		assert_float(seen.get_rotation_quaternion().angle_to(expected.get_rotation_quaternion()))
		. is_less(0.01)
	)
