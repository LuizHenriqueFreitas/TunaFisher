extends GdUnitTestSuite
## Rules of the cast: speed from the power and the wait for the bite from the distance.

const MIN_SPEED: float = 6.0
const MAX_SPEED: float = 20.0
const ANGLE_DEGREES: float = 30.0
const TOLERANCE: float = 0.001


func test_launch_speed_goes_from_min_to_max() -> void:
	assert_float(CastRules.launch_speed(0.0, MIN_SPEED, MAX_SPEED)).is_equal(MIN_SPEED)
	assert_float(CastRules.launch_speed(1.0, MIN_SPEED, MAX_SPEED)).is_equal(MAX_SPEED)
	assert_float(CastRules.launch_speed(0.5, MIN_SPEED, MAX_SPEED)).is_between(
		13.0 - TOLERANCE, 13.0 + TOLERANCE
	)


func test_launch_speed_clamps_the_power() -> void:
	assert_float(CastRules.launch_speed(-1.0, MIN_SPEED, MAX_SPEED)).is_equal(MIN_SPEED)
	assert_float(CastRules.launch_speed(3.0, MIN_SPEED, MAX_SPEED)).is_equal(MAX_SPEED)


func test_velocity_points_forward_and_up_at_the_given_angle() -> void:
	var velocity: Vector3 = CastRules.launch_velocity(
		Vector3.FORWARD, 1.0, MIN_SPEED, MAX_SPEED, ANGLE_DEGREES
	)

	assert_float(velocity.length()).is_between(MAX_SPEED - TOLERANCE, MAX_SPEED + TOLERANCE)
	assert_float(velocity.y).is_between(
		MAX_SPEED * sin(deg_to_rad(ANGLE_DEGREES)) - TOLERANCE,
		MAX_SPEED * sin(deg_to_rad(ANGLE_DEGREES)) + TOLERANCE
	)
	assert_float(velocity.z).is_less(0.0)
	assert_float(absf(velocity.x)).is_less(TOLERANCE)


func test_velocity_ignores_the_vertical_part_of_the_look() -> void:
	var level: Vector3 = CastRules.launch_velocity(
		Vector3(1.0, 0.0, -1.0), 0.7, MIN_SPEED, MAX_SPEED, ANGLE_DEGREES
	)
	var looking_down: Vector3 = CastRules.launch_velocity(
		Vector3(1.0, -2.0, -1.0), 0.7, MIN_SPEED, MAX_SPEED, ANGLE_DEGREES
	)

	assert_vector(looking_down).is_equal_approx(level, Vector3.ONE * TOLERANCE)


func test_velocity_looking_straight_down_still_has_a_direction() -> void:
	var velocity: Vector3 = CastRules.launch_velocity(
		Vector3.DOWN, 1.0, MIN_SPEED, MAX_SPEED, ANGLE_DEGREES
	)

	assert_float(velocity.length()).is_between(MAX_SPEED - TOLERANCE, MAX_SPEED + TOLERANCE)


func test_bite_delay_is_full_at_the_feet_and_halves_at_the_half_distance() -> void:
	assert_float(CastRules.bite_delay_multiplier(0.0, 30.0, 0.2)).is_equal(1.0)
	assert_float(CastRules.bite_delay_multiplier(30.0, 30.0, 0.2)).is_equal_approx(0.5, TOLERANCE)


func test_farther_casts_bite_sooner_without_a_distance_limit() -> void:
	var near: float = CastRules.bite_delay_multiplier(10.0, 30.0, 0.2)
	var far: float = CastRules.bite_delay_multiplier(60.0, 30.0, 0.2)
	var farther: float = CastRules.bite_delay_multiplier(90.0, 30.0, 0.2)

	assert_float(far).is_less(near)
	assert_float(farther).is_less(far)


func test_bite_delay_never_goes_below_the_minimum() -> void:
	assert_float(CastRules.bite_delay_multiplier(5000.0, 30.0, 0.2)).is_equal(0.2)


func test_negative_distance_counts_as_zero() -> void:
	assert_float(CastRules.bite_delay_multiplier(-8.0, 30.0, 0.2)).is_equal(1.0)


func test_release_point_is_the_rod_tip_when_nothing_is_in_the_way() -> void:
	var tip: Vector3 = Vector3(0.0, 0.0, -1.0)

	assert_vector(CastRules.release_point(Vector3.ZERO, tip, false, Vector3.ZERO, 0.1)).is_equal(
		tip
	)


func test_release_point_stays_before_a_wall_between_the_eye_and_the_tip() -> void:
	var tip: Vector3 = Vector3(0.0, 0.0, -1.0)
	var wall: Vector3 = Vector3(0.0, 0.0, -0.5)

	var point: Vector3 = CastRules.release_point(Vector3.ZERO, tip, true, wall, 0.1)

	assert_vector(point).is_equal_approx(Vector3(0.0, 0.0, -0.4), Vector3.ONE * TOLERANCE)


func test_release_point_never_goes_behind_the_eye() -> void:
	var tip: Vector3 = Vector3(0.0, 0.0, -1.0)
	var wall: Vector3 = Vector3(0.0, 0.0, -0.05)

	var point: Vector3 = CastRules.release_point(Vector3.ZERO, tip, true, wall, 0.1)

	assert_vector(point).is_equal(Vector3.ZERO)
