extends GdUnitTestSuite
## Rules of the player's stance: walking, sprinting and crouching.

const STAND_HEIGHT: float = 1.8
const CROUCH_HEIGHT: float = 1.1
const SPRINT_MULTIPLIER: float = 1.6
const CROUCH_MULTIPLIER: float = 0.5
const TOLERANCE: float = 0.001


func test_stands_by_default() -> void:
	var stance: StanceRules.Stance = _resolve(StanceRules.Stance.STANDING, false, false, true, true)

	assert_int(stance).is_equal(StanceRules.Stance.STANDING)


func test_sprints_only_when_moving_forward() -> void:
	var forward: StanceRules.Stance = _resolve(StanceRules.Stance.STANDING, true, false, true, true)
	var still: StanceRules.Stance = _resolve(StanceRules.Stance.STANDING, true, false, false, true)

	assert_int(forward).is_equal(StanceRules.Stance.SPRINTING)
	assert_int(still).is_equal(StanceRules.Stance.STANDING)


func test_crouch_wins_over_sprint() -> void:
	var stance: StanceRules.Stance = _resolve(StanceRules.Stance.SPRINTING, true, true, true, true)

	assert_int(stance).is_equal(StanceRules.Stance.CROUCHING)


func test_stays_crouched_without_room_to_stand() -> void:
	var stance: StanceRules.Stance = _resolve(
		StanceRules.Stance.CROUCHING, true, false, true, false
	)

	assert_int(stance).is_equal(StanceRules.Stance.CROUCHING)


func test_stands_up_when_there_is_room() -> void:
	var stance: StanceRules.Stance = _resolve(
		StanceRules.Stance.CROUCHING, false, false, true, true
	)

	assert_int(stance).is_equal(StanceRules.Stance.STANDING)


func test_does_not_crouch_in_the_air() -> void:
	var stance: StanceRules.Stance = StanceRules.resolve(
		StanceRules.Stance.STANDING, false, true, true, true, false
	)

	assert_int(stance).is_equal(StanceRules.Stance.STANDING)


func test_does_not_stand_up_in_the_air() -> void:
	var stance: StanceRules.Stance = StanceRules.resolve(
		StanceRules.Stance.CROUCHING, false, false, true, true, false
	)

	assert_int(stance).is_equal(StanceRules.Stance.CROUCHING)


func test_speed_multiplier_per_stance() -> void:
	assert_float(StanceRules.speed_multiplier(StanceRules.Stance.STANDING, 1.6, 0.5)).is_equal(1.0)
	assert_float(StanceRules.speed_multiplier(StanceRules.Stance.SPRINTING, 1.6, 0.5)).is_equal(
		SPRINT_MULTIPLIER
	)
	assert_float(StanceRules.speed_multiplier(StanceRules.Stance.CROUCHING, 1.6, 0.5)).is_equal(
		CROUCH_MULTIPLIER
	)


func test_target_height_per_stance() -> void:
	var crouched: float = StanceRules.target_height(
		StanceRules.Stance.CROUCHING, STAND_HEIGHT, CROUCH_HEIGHT
	)
	var sprinting: float = StanceRules.target_height(
		StanceRules.Stance.SPRINTING, STAND_HEIGHT, CROUCH_HEIGHT
	)

	assert_float(crouched).is_equal(CROUCH_HEIGHT)
	assert_float(sprinting).is_equal(STAND_HEIGHT)


func test_height_moves_toward_target_without_overshoot() -> void:
	var partial: float = StanceRules.next_height(STAND_HEIGHT, CROUCH_HEIGHT, 4.0, 0.05)
	var arrived: float = StanceRules.next_height(STAND_HEIGHT, CROUCH_HEIGHT, 4.0, 10.0)

	assert_float(partial).is_between(CROUCH_HEIGHT + TOLERANCE, STAND_HEIGHT - TOLERANCE)
	assert_float(arrived).is_equal(CROUCH_HEIGHT)


func _resolve(
	current: StanceRules.Stance,
	wants_sprint: bool,
	wants_crouch: bool,
	moving_forward: bool,
	can_stand: bool,
) -> StanceRules.Stance:
	return StanceRules.resolve(current, wants_sprint, wants_crouch, moving_forward, can_stand)
