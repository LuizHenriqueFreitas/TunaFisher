extends GdUnitTestSuite
## Fishing attempt: the cast's power, wait, bite, hook set, reel with QTEs and end.

const STEP: float = 1.0 / 60.0
const BITE_DELAY: float = 1.0
const METER_SPEED: float = 2.0
const HALF_DISTANCE: float = 30.0
const MIN_MULTIPLIER: float = 0.2
const TOLERANCE: float = 0.01

var _fish: FishData
var _attempt: FishingAttempt


func before_test() -> void:
	# Bite at a fixed time, for predictable times.
	_fish = FishData.new()
	_fish.bite_delay_min = BITE_DELAY
	_fish.bite_delay_max = BITE_DELAY
	_fish.level = 1
	_attempt = _new_attempt(_fish, 5)


func test_starts_charging_with_the_meter_moving() -> void:
	assert_int(_attempt.state).is_equal(FishingAttempt.State.CHARGING)

	_run(0.25)

	assert_float(_attempt.cast_meter.value).is_between(0.5 - TOLERANCE, 0.5 + TOLERANCE)


func test_pressing_locks_the_power_and_starts_the_cast() -> void:
	_run(0.25)

	_attempt.press()

	assert_int(_attempt.state).is_equal(FishingAttempt.State.CASTING)
	assert_float(_attempt.cast_power).is_between(0.5 - TOLERANCE, 0.5 + TOLERANCE)


func test_no_bite_while_the_hook_is_in_the_air() -> void:
	_attempt.press()

	_run(BITE_DELAY * 5.0)

	assert_int(_attempt.state).is_equal(FishingAttempt.State.CASTING)


func test_landing_starts_the_wait_and_the_bite_follows_the_species_delay() -> void:
	_cast(0.0)

	_run(BITE_DELAY - 0.1)
	assert_int(_attempt.state).is_equal(FishingAttempt.State.WAITING)

	_run(0.2)
	assert_int(_attempt.state).is_equal(FishingAttempt.State.BITING)


func test_a_far_cast_bites_sooner() -> void:
	_cast(HALF_DISTANCE)

	# At the half-wait distance, the wait drops to half (1 s × 0.5).
	_run(BITE_DELAY * 0.5 - 0.1)
	assert_int(_attempt.state).is_equal(FishingAttempt.State.WAITING)

	_run(0.2)
	assert_int(_attempt.state).is_equal(FishingAttempt.State.BITING)


func test_a_very_far_cast_still_waits_the_minimum() -> void:
	_cast(HALF_DISTANCE * 1000.0)

	_run(BITE_DELAY * MIN_MULTIPLIER - 0.05)
	assert_int(_attempt.state).is_equal(FishingAttempt.State.WAITING)

	_run(0.1)
	assert_int(_attempt.state).is_equal(FishingAttempt.State.BITING)


func test_the_bite_wait_depends_on_where_the_hook_lands_not_on_the_meter_power() -> void:
	var waits: Array[float] = []
	for meter_ticks: int in [1, 8]:
		var attempt: FishingAttempt = _new_attempt(_fish, 5)
		for _tick: int in meter_ticks:
			attempt.update(0.05)
		attempt.press()
		attempt.land(HALF_DISTANCE)
		var waited: float = 0.0
		while attempt.state == FishingAttempt.State.WAITING and waited < 10.0:
			attempt.update(STEP)
			waited += STEP
		waits.append(waited)

	assert_float(waits[0]).is_equal_approx(waits[1], STEP)


func test_bite_delay_stays_inside_the_species_range() -> void:
	_fish.bite_delay_min = 2.0
	_fish.bite_delay_max = 5.0
	for seed_value: int in 20:
		var attempt: FishingAttempt = _new_attempt(_fish, seed_value)
		attempt.press()
		attempt.land(0.0)
		var waited: float = 0.0
		while attempt.state == FishingAttempt.State.WAITING and waited < 10.0:
			attempt.update(STEP)
			waited += STEP
		assert_float(waited).is_between(2.0 - STEP, 5.0 + STEP)


func test_landing_outside_the_cast_is_ignored() -> void:
	_attempt.land(15.0)

	assert_int(_attempt.state).is_equal(FishingAttempt.State.CHARGING)


func test_hooking_during_the_bite_starts_the_fight() -> void:
	_cast_and_wait_for_the_bite()

	_attempt.press()

	assert_int(_attempt.state).is_equal(FishingAttempt.State.REELING)
	assert_object(_attempt.fight).is_not_null()


func test_missing_the_hook_window_lets_the_fish_escape() -> void:
	_cast_and_wait_for_the_bite()

	_run(FishingAttempt.HOOK_WINDOW_SECONDS + 0.1)

	assert_int(_attempt.state).is_equal(FishingAttempt.State.ESCAPED)


func test_pressing_before_the_bite_just_reels_in() -> void:
	_cast(0.0)

	_attempt.press()

	assert_int(_attempt.state).is_equal(FishingAttempt.State.CANCELLED)
	assert_bool(_attempt.is_finished()).is_true()


func test_cancelling_at_any_stage_before_the_fight_reels_in() -> void:
	for stage: int in 3:
		var attempt: FishingAttempt = _new_attempt(_fish, 5)
		if stage >= 1:
			attempt.press()
		if stage >= 2:
			attempt.land(0.0)

		attempt.cancel()

		assert_int(attempt.state).is_equal(FishingAttempt.State.CANCELLED)


func test_cancelling_while_reeling_lets_the_fish_escape() -> void:
	_cast_and_wait_for_the_bite()
	_attempt.press()

	_attempt.cancel()

	assert_int(_attempt.state).is_equal(FishingAttempt.State.ESCAPED)


func test_hitting_every_qte_catches_the_fish() -> void:
	_cast_and_wait_for_the_bite()
	_attempt.press()

	for _qte: int in _attempt.fight.total:
		_hit_the_next_qte()

	assert_int(_attempt.state).is_equal(FishingAttempt.State.CAUGHT)


func test_missing_the_first_qte_loses_the_fish() -> void:
	_cast_and_wait_for_the_bite()
	_attempt.press()
	_run_until_the_qte()

	# Click right at the start of the turn, far from the zone.
	_attempt.press()

	assert_int(_attempt.state).is_equal(FishingAttempt.State.ESCAPED)


func test_clicking_between_qtes_does_nothing() -> void:
	_cast_and_wait_for_the_bite()
	_attempt.press()

	_attempt.press()

	assert_int(_attempt.state).is_equal(FishingAttempt.State.REELING)
	assert_int(_attempt.fight.misses).is_equal(0)


func test_each_state_change_is_announced() -> void:
	var states: Array[FishingAttempt.State] = []
	_attempt.state_changed.connect(func(state: FishingAttempt.State) -> void: states.append(state))

	_cast_and_wait_for_the_bite()
	_attempt.press()
	_attempt.cancel()

	(
		assert_array(states)
		. is_equal(
			[
				FishingAttempt.State.CASTING,
				FishingAttempt.State.WAITING,
				FishingAttempt.State.BITING,
				FishingAttempt.State.REELING,
				FishingAttempt.State.ESCAPED,
			]
		)
	)


func _new_attempt(fish: FishData, seed_value: int) -> FishingAttempt:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	return FishingAttempt.new(fish, 1.0, rng, METER_SPEED, HALF_DISTANCE, MIN_MULTIPLIER)


## Locks the power and lands the hook at the requested distance, in meters.
func _cast(distance: float) -> void:
	_attempt.press()
	_attempt.land(distance)


## Waits, with the attempt running, for the next QTE to show up.
func _run_until_the_qte() -> void:
	var guard: int = 0
	while _attempt.fight.state == FishingFight.State.WAITING and guard < 2000:
		_attempt.update(STEP)
		guard += 1


## Waits for the QTE, turns the marker to the middle of the zone and clicks.
func _hit_the_next_qte() -> void:
	_run_until_the_qte()
	var check: SkillCheck = _attempt.fight.current_check
	var middle: float = check.zone_start + check.zone_size / 2.0
	while check.marker + check.speed * STEP < middle:
		_attempt.update(STEP)
	_attempt.press()


func _cast_and_wait_for_the_bite() -> void:
	_cast(0.0)
	_run(BITE_DELAY + 0.1)


func _run(seconds: float) -> void:
	for _step: int in roundi(seconds / STEP):
		_attempt.update(STEP)
