class_name FlashlightBattery
extends RefCounted
## Charge of the flashlight's battery, in seconds of light. It only drains with the flashlight lit
## and only recharges all at once, with new batteries (no gradual recharge in the MVP).

var capacity_seconds: float
var charge_seconds: float


## Creates the battery full. A negative capacity becomes zero.
func _init(capacity: float) -> void:
	capacity_seconds = maxf(capacity, 0.0)
	charge_seconds = capacity_seconds


## The charge is at zero.
func is_empty() -> bool:
	return charge_seconds <= 0.0


## The charge is at the maximum.
func is_full() -> bool:
	return charge_seconds >= capacity_seconds


## Charge as a fraction of the capacity, from 0 to 1. Zero if the capacity is zero.
func ratio() -> float:
	if capacity_seconds <= 0.0:
		return 0.0
	return charge_seconds / capacity_seconds


## Drains [param delta] seconds of light. Returns true only on the step in which the charge runs
## out.
func drain(delta: float) -> bool:
	if is_empty() or delta <= 0.0:
		return false
	charge_seconds = maxf(charge_seconds - delta, 0.0)
	return is_empty()


## New batteries: the charge goes back to the maximum.
func recharge() -> void:
	charge_seconds = capacity_seconds
