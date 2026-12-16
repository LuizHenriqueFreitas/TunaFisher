class_name CastMeter
extends RefCounted
## The cast's power meter (pure rules). The value rises from 0 to 1 and falls back, nonstop,
## until the player locks it with the second click.

## Current value, from 0 (bottom) to 1 (top).
var value: float = 0.0
## How much the value moves per second (1 = the whole track in 1 s).
var speed: float
var _locked: bool = false
var _rising: bool = true


## Creates the meter still at the bottom, with the speed in tracks per second.
func _init(meter_speed: float) -> void:
	speed = meter_speed


## Says whether the player has already locked the power.
func is_locked() -> bool:
	return _locked


## Advances the value, turning back on reaching an end. Once locked, it does not change.
func update(delta: float) -> void:
	if _locked:
		return
	var step: float = speed * delta if _rising else -speed * delta
	value += step
	# The leftover of a long frame is returned in the opposite direction, so the value does not
	# stick to the end.
	if value > 1.0:
		value = 2.0 - value
		_rising = false
	elif value < 0.0:
		value = -value
		_rising = true
	value = clampf(value, 0.0, 1.0)


## Locks the current value and returns it as the cast's power.
func lock() -> float:
	_locked = true
	return value
