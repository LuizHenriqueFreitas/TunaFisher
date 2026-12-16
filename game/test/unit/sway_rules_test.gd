extends GdUnitTestSuite
## Rule of the boat's sway.

const PITCH_AMPLITUDE: float = 0.03
const PITCH_PERIOD: float = 9.0
const ROLL_AMPLITUDE: float = 0.05
const ROLL_PERIOD: float = 7.0
const TOLERANCE: float = 0.0001


func test_angles_stay_within_amplitude() -> void:
	var intensity: float = 2.0
	for step: int in 300:
		var sway: Vector3 = _angles(step * 0.1, intensity)
		assert_float(absf(sway.x)).is_less_equal(PITCH_AMPLITUDE * intensity + TOLERANCE)
		assert_float(absf(sway.z)).is_less_equal(ROLL_AMPLITUDE * intensity + TOLERANCE)
		assert_float(sway.y).is_equal(0.0)


func test_zero_intensity_keeps_boat_still() -> void:
	for step: int in 50:
		var sway: Vector3 = _angles(step * 0.37, 0.0)
		assert_vector(sway).is_equal_approx(Vector3.ZERO, Vector3.ONE * TOLERANCE)


func test_each_axis_repeats_after_its_period() -> void:
	var time: float = 2.3

	var pitch_now: float = _angles(time, 1.0).x
	var pitch_later: float = _angles(time + PITCH_PERIOD, 1.0).x
	var roll_now: float = _angles(time, 1.0).z
	var roll_later: float = _angles(time + ROLL_PERIOD, 1.0).z

	assert_float(pitch_later).is_equal_approx(pitch_now, TOLERANCE)
	assert_float(roll_later).is_equal_approx(roll_now, TOLERANCE)


func test_non_positive_period_keeps_axis_still() -> void:
	var sway: Vector3 = SwayRules.angles(3.0, PITCH_AMPLITUDE, 0.0, ROLL_AMPLITUDE, -1.0, 1.0)

	assert_vector(sway).is_equal(Vector3.ZERO)


func _angles(time: float, intensity: float) -> Vector3:
	return SwayRules.angles(
		time, PITCH_AMPLITUDE, PITCH_PERIOD, ROLL_AMPLITUDE, ROLL_PERIOD, intensity
	)


func test_view_tilt_without_compensation_does_nothing() -> void:
	var tilt: Basis = SwayRules.view_tilt(Vector3(0.02, 0.0, 0.05), 0.0)

	assert_bool(tilt.is_equal_approx(Basis.IDENTITY)).is_true()


func test_full_compensation_cancels_the_outside_world_rotation() -> void:
	var sway: Vector3 = Vector3(0.02, 0.0, 0.05)
	var world: Basis = Basis.from_euler(-sway)

	var seen: Basis = SwayRules.view_tilt(sway, 1.0).inverse() * world

	assert_bool(seen.is_equal_approx(Basis.IDENTITY)).is_true()


func test_partial_compensation_leaves_the_rest_of_the_rotation() -> void:
	var sway: Vector3 = Vector3(0.02, 0.0, 0.05)
	var world: Basis = Basis.from_euler(-sway)
	var compensation: float = 0.4

	var seen: Basis = SwayRules.view_tilt(sway, compensation).inverse() * world

	var full_angle: float = world.get_rotation_quaternion().get_angle()
	var seen_angle: float = seen.get_rotation_quaternion().get_angle()
	assert_float(seen_angle).is_equal_approx(full_angle * (1.0 - compensation), 0.002)


func test_compensation_outside_zero_to_one_is_limited() -> void:
	var sway: Vector3 = Vector3(0.02, 0.0, 0.05)

	(
		assert_bool(SwayRules.view_tilt(sway, 3.0).is_equal_approx(SwayRules.view_tilt(sway, 1.0)))
		. is_true()
	)
	assert_bool(SwayRules.view_tilt(sway, -1.0).is_equal_approx(Basis.IDENTITY)).is_true()


func test_to_local_keeps_the_rotation_axis_for_any_look_direction() -> void:
	# The boat's roll (the boat's Z axis), seen by someone looking to the side and backwards.
	var tilt: Basis = Basis(Vector3.BACK, 0.05)
	for yaw: float in [0.0, PI * 0.5, PI, PI * 1.25]:
		var head: Basis = Basis(Vector3.UP, yaw)

		var local: Basis = SwayRules.to_local(tilt, head)

		var local_axis: Vector3 = head.inverse() * Vector3.BACK
		assert_vector(local * local_axis).is_equal_approx(local_axis, Vector3.ONE * 0.0001)
		assert_float(local.get_rotation_quaternion().get_angle()).is_equal_approx(0.05, 0.0001)
