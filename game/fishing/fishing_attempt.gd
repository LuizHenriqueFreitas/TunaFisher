class_name FishingAttempt
extends RefCounted
## One fishing attempt, from the power meter to the end (pure rules): the player locks the cast's
## power, the hook flies, the wait for the bite depends on the distance reached, there is a short
## window to set the hook and, with the fish hooked, the reel runs with QTEs.

signal state_changed(state: State)

enum State { CHARGING, CASTING, WAITING, BITING, REELING, CAUGHT, ESCAPED, CANCELLED }

## Time to set the hook after the bite, in seconds.
const HOOK_WINDOW_SECONDS: float = 1.2

var state: State = State.CHARGING
var fish: FishData
## Power meter; it only exists for the HUD and the rod while the attempt is in CHARGING.
var cast_meter: CastMeter
## Power locked on the second click, from 0 to 1.
var cast_power: float = 0.0
## The reel with QTEs; it only exists from the hook set on.
var fight: FishingFight

var _fishing_power: float
var _rng: RandomNumberGenerator
var _bite_half_distance: float
var _min_bite_multiplier: float
var _time_left: float = 0.0


## Creates the attempt with the meter moving. The wait for the bite drops by half at
## [param bite_half_distance] meters and never goes below the floor [param min_bite_multiplier].
func _init(
	target_fish: FishData,
	fishing_power: float,
	rng: RandomNumberGenerator,
	meter_speed: float,
	bite_half_distance: float,
	min_bite_multiplier: float,
) -> void:
	fish = target_fish
	_fishing_power = fishing_power
	_rng = rng
	_bite_half_distance = bite_half_distance
	_min_bite_multiplier = min_bite_multiplier
	cast_meter = CastMeter.new(meter_speed)


## The attempt is over: the fish was caught, escaped or the player gave up.
func is_finished() -> bool:
	return state in [State.CAUGHT, State.ESCAPED, State.CANCELLED]


## Advances the attempt: the power meter, the wait for the bite, the hook set window or the
## reel.
func update(delta: float) -> void:
	match state:
		State.CHARGING:
			cast_meter.update(delta)
		State.WAITING:
			_time_left -= delta
			if _time_left <= 0.0:
				_time_left = HOOK_WINDOW_SECONDS
				_set_state(State.BITING)
		State.BITING:
			_time_left -= delta
			if _time_left <= 0.0:
				_set_state(State.ESCAPED)
		State.REELING:
			fight.update(delta)
			_end_if_fight_finished()


## Main click: locks the cast's power; sets the hook during the bite; during the wait, reels in the
## line; during the reel, answers the QTE in progress. With the hook in the air, does nothing.
func press() -> void:
	match state:
		State.CHARGING:
			cast_power = cast_meter.lock()
			_set_state(State.CASTING)
		State.BITING:
			fight = FishingFight.new(fish, _fishing_power, _rng)
			_set_state(State.REELING)
		State.WAITING:
			_set_state(State.CANCELLED)
		State.REELING:
			fight.press()
			_end_if_fight_finished()


## The hook landed on the water [param distance] meters from the player; the farther, the sooner the
## fish bites. The meter's power does not count here, only where the hook landed. Only applies with
## the hook in the air.
func land(distance: float) -> void:
	if state != State.CASTING:
		return
	var base_delay: float = _rng.randf_range(fish.bite_delay_min, fish.bite_delay_max)
	_time_left = (
		base_delay
		* CastRules.bite_delay_multiplier(distance, _bite_half_distance, _min_bite_multiplier)
	)
	_set_state(State.WAITING)


## Give up: reels in the line. During the reel, the fish escapes.
func cancel() -> void:
	if state == State.REELING:
		_set_state(State.ESCAPED)
	elif state in [State.CHARGING, State.CASTING, State.WAITING, State.BITING]:
		_set_state(State.CANCELLED)


## Ends the attempt if the reel is over: caught or escaped.
func _end_if_fight_finished() -> void:
	if fight.state == FishingFight.State.CAUGHT:
		_set_state(State.CAUGHT)
	elif fight.state == FishingFight.State.ESCAPED:
		_set_state(State.ESCAPED)


## Changes the state and announces it through the state_changed signal.
func _set_state(new_state: State) -> void:
	state = new_state
	state_changed.emit(state)
