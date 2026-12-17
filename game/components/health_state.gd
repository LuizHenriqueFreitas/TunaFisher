class_name HealthState
extends RefCounted
## Health of a character: damage, death and regeneration after a while without taking damage.

signal changed
signal died

var max_health: float
var current: float
## Health recovered per second after [member regen_delay_seconds] without damage. 0 turns it off.
var regen_per_second: float
var regen_delay_seconds: float

var _since_damage: float = 0.0


## Creates the health full. Negative values become zero.
func _init(maximum: float, regen_rate: float = 0.0, regen_delay: float = 0.0) -> void:
	max_health = maxf(maximum, 0.0)
	current = max_health
	regen_per_second = maxf(regen_rate, 0.0)
	regen_delay_seconds = maxf(regen_delay, 0.0)


## Changes the maximum and fills the health (bonuses applied at the start of the night).
func reset_max(maximum: float) -> void:
	max_health = maxf(maximum, 0.0)
	current = max_health
	_since_damage = 0.0
	changed.emit()


## Says whether the health reached zero.
func is_dead() -> bool:
	return current <= 0.0


## Returns the current health as a fraction of the maximum, from 0 to 1; zero if the maximum is
## zero.
func ratio() -> float:
	if max_health <= 0.0:
		return 0.0
	return current / max_health


## Takes health. Damage after death, zero or negative, is ignored.
func damage(amount: float) -> void:
	if is_dead() or amount <= 0.0:
		return
	current = maxf(current - amount, 0.0)
	_since_damage = 0.0
	changed.emit()
	if is_dead():
		died.emit()


## Passes the time: after the wait without damage, regenerates at the set rate up to the maximum.
func update(delta: float) -> void:
	if is_dead() or regen_per_second <= 0.0 or current >= max_health or delta <= 0.0:
		return
	_since_damage += delta
	# Only counts the part of the step that is already past the wait, so the result does not depend
	# on the step's size.
	var regen_time: float = minf(delta, _since_damage - regen_delay_seconds)
	if regen_time <= 0.0:
		return
	current = minf(current + regen_per_second * regen_time, max_health)
	changed.emit()
