class_name NightClock
extends Node
## The night's clock: goes from 23:00 to 06:00 in [member duration_seconds] real seconds and
## announces when dawn comes.

signal dawn_reached

## The night's duration in real seconds: 7 real minutes stand for the game's 7 hours.
@export var duration_seconds: float = 420.0

## Fraction of the night already passed, from 0 to 1.
var progress: float = 0.0

var _elapsed: float = 0.0
var _finished: bool = false


## Passes the night's time and announces it through the dawn_reached signal, only once, at dawn.
func _process(delta: float) -> void:
	if _finished:
		return
	_elapsed += delta
	progress = NightTimeRules.progress(_elapsed, duration_seconds)
	if progress >= 1.0:
		_finished = true
		dawn_reached.emit()


## Game time in minutes since midnight.
func clock_minutes() -> float:
	return NightTimeRules.clock_minutes(progress)
