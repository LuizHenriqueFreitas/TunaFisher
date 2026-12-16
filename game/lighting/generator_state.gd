class_name GeneratorState
extends RefCounted
## State of the boat's generator: fuel and breakdown. It runs with fuel and without a
## breakdown, and only burns fuel while running.

signal running_changed(running: bool)

## How many seconds of running fit in a full tank.
var capacity_seconds: float
var fuel_seconds: float
var broken: bool = false


## Creates the generator's state with a full tank and no breakdown. A negative capacity becomes
## zero.
func _init(capacity: float) -> void:
	capacity_seconds = maxf(capacity, 0.0)
	fuel_seconds = capacity_seconds


## The generator runs: it has fuel and is not broken.
func is_running() -> bool:
	return fuel_seconds > 0.0 and not broken


## Fuel as a fraction of the tank, from 0 to 1. Zero if the capacity is zero.
func fuel_ratio() -> float:
	if capacity_seconds <= 0.0:
		return 0.0
	return fuel_seconds / capacity_seconds


## The tank accepts fuel whenever it is not full.
func needs_fuel() -> bool:
	return fuel_seconds < capacity_seconds


## Burns the fuel of [param delta] seconds of running.
func consume(delta: float) -> void:
	if not is_running() or delta <= 0.0:
		return
	fuel_seconds = maxf(fuel_seconds - delta, 0.0)
	if not is_running():
		running_changed.emit(false)


## Fills the tank; emits running_changed if the generator starts running.
func refuel() -> void:
	var was_running: bool = is_running()
	fuel_seconds = capacity_seconds
	_announce_change(was_running)


## Breaks the generator; emits running_changed if it stops running.
func break_down() -> void:
	var was_running: bool = is_running()
	broken = true
	_announce_change(was_running)


## Repairs the generator; emits running_changed if it starts running again.
func repair() -> void:
	var was_running: bool = is_running()
	broken = false
	_announce_change(was_running)


## Emits running_changed with the current state if it differs from was_running.
func _announce_change(was_running: bool) -> void:
	if is_running() != was_running:
		running_changed.emit(is_running())
