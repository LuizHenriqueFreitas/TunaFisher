extends GdUnitTestSuite
## Pure physics of the hook: air drag, buoyancy, water drag, settling and the line's limit.

const GRAVITY: float = 9.8
const RADIUS: float = 0.08
const MASS: float = 0.2
const DELTA: float = 1.0 / 120.0
const TOLERANCE: float = 0.001


func test_immersion_is_zero_above_the_surface_and_capped_at_the_diameter() -> void:
	assert_float(HookRules.immersion(0.0, 0.5, RADIUS)).is_equal(0.0)
	assert_float(HookRules.immersion(0.0, RADIUS, RADIUS)).is_equal(0.0)
	assert_float(HookRules.immersion(0.0, 0.0, RADIUS)).is_equal_approx(RADIUS, TOLERANCE)
	assert_float(HookRules.immersion(0.0, -3.0, RADIUS)).is_equal_approx(2.0 * RADIUS, TOLERANCE)


func test_submerged_volume_goes_from_nothing_to_the_whole_sphere() -> void:
	var sphere: float = 4.0 / 3.0 * PI * pow(RADIUS, 3.0)

	assert_float(HookRules.submerged_volume(0.0, RADIUS)).is_equal(0.0)
	assert_float(HookRules.submerged_volume(RADIUS, RADIUS)).is_equal_approx(sphere / 2.0, 1.0e-7)
	assert_float(HookRules.submerged_volume(2.0 * RADIUS, RADIUS)).is_equal_approx(sphere, 1.0e-7)


func test_submerged_areas_match_the_sphere_cross_section_at_the_equator() -> void:
	var cross_section: float = PI * RADIUS * RADIUS

	assert_float(HookRules.lateral_area(0.0, RADIUS)).is_equal(0.0)
	assert_float(HookRules.lateral_area(RADIUS, RADIUS)).is_equal_approx(
		cross_section / 2.0, 1.0e-6
	)
	assert_float(HookRules.lateral_area(2.0 * RADIUS, RADIUS)).is_equal_approx(
		cross_section, 1.0e-6
	)
	assert_float(HookRules.vertical_area(RADIUS, RADIUS)).is_equal_approx(cross_section, 1.0e-6)
	assert_float(HookRules.vertical_area(0.01, RADIUS)).is_less(cross_section / 4.0)


func test_buoyancy_of_a_whole_sphere_is_the_weight_of_the_displaced_water() -> void:
	var sphere: float = 4.0 / 3.0 * PI * pow(RADIUS, 3.0)

	var accel: float = HookRules.buoyancy_acceleration(2.0 * RADIUS, RADIUS, MASS, GRAVITY)

	assert_float(accel).is_equal_approx(HookRules.WATER_DENSITY * sphere * GRAVITY / MASS, 0.01)
	# The bobber is much less dense than water: sunk, it rises with much more than gravity.
	assert_float(accel).is_greater(GRAVITY * 5.0)


func test_drag_opposes_the_velocity_and_never_reverses_it() -> void:
	for speed: float in [0.5, 5.0, 30.0, 400.0]:
		var velocity: Vector3 = Vector3(speed, -speed * 0.5, speed * 0.25)

		var accel: Vector3 = HookRules.drag_acceleration(velocity, 24.0, 24.0, DELTA)
		var after: Vector3 = velocity + accel * DELTA

		assert_float(accel.dot(velocity)).is_less(0.0)
		assert_float(after.dot(velocity)).is_greater(0.0)
		assert_float(after.length()).is_less(velocity.length())


func test_vertical_coefficient_only_slows_the_vertical_axis_more() -> void:
	var accel: Vector3 = HookRules.drag_acceleration(Vector3(3.0, 3.0, 0.0), 1.0, 30.0, DELTA)

	assert_float(absf(accel.y)).is_greater(absf(accel.x))


func test_a_falling_hook_in_the_air_tends_to_the_terminal_velocity() -> void:
	var coefficient: float = HookRules.drag_coefficient(
		HookRules.AIR_DENSITY, PI * RADIUS * RADIUS, MASS
	)
	var expected: float = sqrt(GRAVITY / coefficient)
	var velocity: Vector3 = Vector3.ZERO
	for _step: int in 3000:
		velocity += Vector3(0.0, -GRAVITY, 0.0) * DELTA
		velocity += HookRules.air_acceleration(velocity, RADIUS, MASS, DELTA) * DELTA

	assert_float(-velocity.y).is_between(expected * 0.97, expected * 1.01)


func test_a_heavy_hook_follows_the_vacuum_range_and_a_light_one_falls_short() -> void:
	var speed: float = 20.0
	var angle: float = deg_to_rad(30.0)
	var vacuum_range: float = speed * speed * sin(2.0 * angle) / GRAVITY

	var heavy: float = _flight_range(speed, angle, 1.0e6)
	var light: float = _flight_range(speed, angle, MASS)

	assert_float(heavy).is_between(vacuum_range * 0.99, vacuum_range * 1.01)
	assert_float(light).is_less(vacuum_range * 0.85)


func test_a_hook_dropped_in_the_water_settles_where_buoyancy_balances_the_weight() -> void:
	var expected: float = _equilibrium_immersion(0.0)
	var settled: Array[float] = _drop_in_water(0.0)

	# The bobber weighs 0.2 kg and is much less dense than water: it settles with a few cm
	# submerged.
	assert_float(settled[0]).is_between(expected - 0.004, expected + 0.004)
	assert_float(absf(settled[1])).is_less(0.05)
	assert_float(expected).is_between(0.01, 0.06)


func test_a_bite_pull_sinks_the_float_deeper() -> void:
	var resting: Array[float] = _drop_in_water(0.0)
	var pulled: Array[float] = _drop_in_water(14.0)

	assert_float(pulled[0]).is_greater(resting[0] + 0.04)


func test_a_fast_hook_hitting_the_water_slows_down_but_not_in_a_single_step() -> void:
	var velocity: Vector3 = Vector3(12.0, -6.0, 0.0)
	var immersion: float = 0.04

	var accel: Vector3 = HookRules.water_acceleration(
		immersion, velocity, RADIUS, MASS, GRAVITY, 0.0, DELTA
	)
	var after: Vector3 = velocity + accel * DELTA

	assert_float(after.x).is_less(velocity.x)
	assert_float(after.x).is_greater(0.0)


func test_is_resting_only_below_the_speed_limit() -> void:
	assert_bool(HookRules.is_resting(0.1, 0.5)).is_true()
	assert_bool(HookRules.is_resting(0.5, 0.5)).is_true()
	assert_bool(HookRules.is_resting(2.0, 0.5)).is_false()


func test_velocity_unchanged_inside_the_line_length() -> void:
	var velocity: Vector3 = HookRules.limit_velocity(
		Vector3(0.0, 0.0, -5.0), Vector3(0.0, 0.0, -3.0), Vector3.ZERO, 8.0
	)

	assert_vector(velocity).is_equal(Vector3(0.0, 0.0, -3.0))


func test_taut_line_removes_only_the_outward_velocity() -> void:
	var velocity: Vector3 = HookRules.limit_velocity(
		Vector3(0.0, 0.0, -8.0), Vector3(2.0, 0.0, -3.0), Vector3.ZERO, 8.0
	)

	assert_vector(velocity).is_equal_approx(Vector3(2.0, 0.0, 0.0), Vector3.ONE * TOLERANCE)


func test_taut_line_keeps_velocity_toward_the_rod() -> void:
	var velocity: Vector3 = HookRules.limit_velocity(
		Vector3(0.0, 0.0, -8.0), Vector3(0.0, 0.0, 3.0), Vector3.ZERO, 8.0
	)

	assert_vector(velocity).is_equal(Vector3(0.0, 0.0, 3.0))


func test_pull_is_zero_with_slack_and_points_to_the_rod_when_stretched() -> void:
	var slack: Vector3 = HookRules.pull_acceleration(
		Vector3(0.0, 0.0, -5.0), Vector3.ZERO, 8.0, 40.0
	)
	var stretched: Vector3 = HookRules.pull_acceleration(
		Vector3(0.0, 0.0, -9.0), Vector3.ZERO, 8.0, 40.0
	)

	assert_vector(slack).is_equal(Vector3.ZERO)
	assert_float(stretched.z).is_between(40.0 - TOLERANCE, 40.0 + TOLERANCE)
	assert_float(stretched.x).is_equal(0.0)


## Range of a cast at [param speed] at [param angle] (rad) from the arrival level, integrating
## gravity and air drag for a hook of mass [param mass].
func _flight_range(speed: float, angle: float, mass: float) -> float:
	var position: Vector2 = Vector2.ZERO
	var velocity: Vector2 = Vector2(cos(angle), sin(angle)) * speed
	var step: float = 1.0 / 240.0
	for _count: int in 20000:
		var air: Vector3 = HookRules.air_acceleration(
			Vector3(velocity.x, velocity.y, 0.0), RADIUS, mass, step
		)
		velocity += Vector2(air.x, air.y - GRAVITY) * step
		position += velocity * step
		if position.y < 0.0:
			break
	return position.x


## Immersion, in meters, at which the buoyancy equals the weight, found by bisection.
func _equilibrium_immersion(pull_force: float) -> float:
	var low: float = 0.0
	var high: float = 2.0 * RADIUS
	for _count: int in 60:
		var middle: float = (low + high) / 2.0
		var net: float = (
			HookRules.buoyancy_acceleration(middle, RADIUS, MASS, GRAVITY)
			- GRAVITY
			- pull_force / MASS
		)
		if net > 0.0:
			high = middle
		else:
			low = middle
	return low


## Drops the bobber from 0.3 m above the surface and integrates for 6 s. Returns [immersion,
## vertical velocity] at the end.
func _drop_in_water(pull_force: float) -> Array[float]:
	var height: float = 0.3
	var velocity: float = 0.0
	for _step: int in 720:
		var immersion: float = HookRules.immersion(0.0, height, RADIUS)
		var accel: Vector3 = HookRules.water_acceleration(
			immersion, Vector3(0.0, velocity, 0.0), RADIUS, MASS, GRAVITY, pull_force, DELTA
		)
		velocity += (accel.y - GRAVITY) * DELTA
		height += velocity * DELTA
	return [HookRules.immersion(0.0, height, RADIUS), velocity]
