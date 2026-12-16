class_name InteractionHold
extends RefCounted
## Progress of an action that requires holding the interaction key (replacing a bulb, repairing the
## generator). Whoever holds calls [method advance] every frame; releasing or changing target
## cancels.

var duration: float = 0.0
var elapsed: float = 0.0

var _active: bool = false


## Starts counting an action that lasts seconds, from zero.
func start(seconds: float) -> void:
	duration = maxf(seconds, 0.0)
	elapsed = 0.0
	_active = true


## Cancels the action and resets the progress.
func cancel() -> void:
	_active = false
	elapsed = 0.0


## There is an action being held.
func is_active() -> bool:
	return _active


## Adds the held time. Returns true only once, on the frame the action completes.
func advance(delta: float) -> bool:
	if not _active:
		return false
	elapsed = minf(elapsed + delta, duration)
	if elapsed < duration:
		return false
	_active = false
	return true


## Fraction already held, from 0 to 1.
func ratio() -> float:
	if duration <= 0.0:
		return 0.0
	return clampf(elapsed / duration, 0.0, 1.0)
