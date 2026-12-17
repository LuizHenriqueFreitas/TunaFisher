extends GdUnitTestSuite
## Rules of the player's movement in the Source model (friction, acceleration and air).

const MAX_SPEED: float = 3.5
const ACCELERATION: float = 10.0
const FRICTION: float = 4.0
const STOP_SPEED: float = 2.54
const AIR_ACCELERATION: float = 10.0
const AIR_SPEED_CAP: float = 0.76
const GRAVITY: float = 15.24
const DELTA: float = 1.0 / 60.0
const TOLERANCE: float = 0.001


func test_accelerates_toward_wish_direction() -> void:
	var velocity: Vector3 = _ground(Vector3.ZERO, Vector3.FORWARD, DELTA)

	assert_float(-velocity.z).is_between(TOLERANCE, ACCELERATION * MAX_SPEED * DELTA + TOLERANCE)
	assert_float(absf(velocity.x)).is_less(TOLERANCE)


func test_reaches_but_never_exceeds_max_speed() -> void:
	var velocity: Vector3 = Vector3.ZERO
	for _frame: int in 120:
		velocity = _ground(velocity, Vector3.FORWARD, DELTA)
		assert_float(velocity.length()).is_less_equal(MAX_SPEED + TOLERANCE)

	assert_float(velocity.length()).is_between(MAX_SPEED - TOLERANCE, MAX_SPEED + TOLERANCE)


func test_reaches_full_speed_quickly() -> void:
	var velocity: Vector3 = Vector3.ZERO
	# 0.2 s: Source reaches the maximum speed in a little over 0.1 s.
	for _frame: int in 12:
		velocity = _ground(velocity, Vector3.FORWARD, DELTA)

	assert_float(velocity.length()).is_greater(MAX_SPEED * 0.95)


func test_diagonal_input_is_not_faster() -> void:
	var velocity: Vector3 = Vector3.ZERO
	for _frame: int in 120:
		velocity = _ground(velocity, Vector3(1.0, 0.0, -1.0), DELTA)

	assert_float(velocity.length()).is_less_equal(MAX_SPEED + TOLERANCE)


func test_friction_stops_without_input() -> void:
	var velocity: Vector3 = Vector3(0.0, 0.0, -MAX_SPEED)
	var frames: int = 0
	while velocity.length() > TOLERANCE and frames < 120:
		velocity = _ground(velocity, Vector3.ZERO, DELTA)
		frames += 1

	# With friction 4 and stop_speed 2.54 m/s, it stops in about 0.33 s.
	assert_float(frames * DELTA).is_between(0.25, 0.45)


func test_friction_is_linear_below_stop_speed() -> void:
	var slow: Vector3 = MovementRules.apply_friction(
		Vector3(0.0, 0.0, -1.0), FRICTION, STOP_SPEED, DELTA
	)

	assert_float(1.0 - slow.length()).is_equal_approx(FRICTION * STOP_SPEED * DELTA, TOLERANCE)


func test_reversing_is_faster_than_stopping() -> void:
	var velocity: Vector3 = Vector3(0.0, 0.0, -MAX_SPEED)
	var frames: int = 0
	while velocity.z < MAX_SPEED * 0.9 and frames < 120:
		velocity = _ground(velocity, Vector3.BACK, DELTA)
		frames += 1

	# Friction and acceleration add up: reversing takes less than 0.25 s (it used to be 0.35 s).
	assert_float(frames * DELTA).is_less(0.25)


func test_large_delta_does_not_overshoot_target() -> void:
	var velocity: Vector3 = _ground(Vector3.ZERO, Vector3.FORWARD, 10.0)

	assert_float(velocity.length()).is_between(MAX_SPEED - TOLERANCE, MAX_SPEED + TOLERANCE)


func test_ignores_vertical_components() -> void:
	var velocity: Vector3 = _ground(Vector3(0.0, -5.0, 0.0), Vector3(0.0, 1.0, -1.0), DELTA)

	assert_float(velocity.y).is_equal(0.0)


func test_air_keeps_momentum_without_input() -> void:
	var start: Vector3 = Vector3(0.0, 0.0, -MAX_SPEED)
	var velocity: Vector3 = start
	for _frame: int in 30:
		velocity = _air(velocity, Vector3.ZERO, DELTA)

	assert_vector(velocity).is_equal_approx(start, Vector3.ONE * TOLERANCE)


func test_air_brakes_but_does_not_build_speed_backwards() -> void:
	var velocity: Vector3 = Vector3(0.0, 0.0, -MAX_SPEED)
	for _frame: int in 60:
		velocity = _air(velocity, Vector3.BACK, DELTA)

	# Pulling back in the air brakes, but does not exceed the air limit in the new direction.
	assert_float(velocity.z).is_between(AIR_SPEED_CAP - TOLERANCE, AIR_SPEED_CAP + TOLERANCE)


func test_air_adds_at_most_the_cap_sideways() -> void:
	var velocity: Vector3 = Vector3.ZERO
	for _frame: int in 60:
		velocity = _air(velocity, Vector3.RIGHT, DELTA)

	assert_float(velocity.x).is_between(AIR_SPEED_CAP - TOLERANCE, AIR_SPEED_CAP + TOLERANCE)


func test_jump_speed_reaches_the_height() -> void:
	var speed: float = MovementRules.jump_speed(GRAVITY, 0.53)

	assert_float(speed * speed / (2.0 * GRAVITY)).is_equal_approx(0.53, TOLERANCE)
	assert_float(MovementRules.jump_speed(GRAVITY, -1.0)).is_equal(0.0)


func _ground(current: Vector3, wish_direction: Vector3, delta: float) -> Vector3:
	return MovementRules.ground_velocity(
		current, wish_direction, MAX_SPEED, ACCELERATION, FRICTION, STOP_SPEED, delta
	)


func _air(current: Vector3, wish_direction: Vector3, delta: float) -> Vector3:
	return MovementRules.air_velocity(
		current, wish_direction, MAX_SPEED, AIR_ACCELERATION, AIR_SPEED_CAP, delta
	)
