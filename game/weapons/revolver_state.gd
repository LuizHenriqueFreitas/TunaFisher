class_name RevolverState
extends RefCounted
## Ammo, fire rate and reload of the revolver. The reserve is infinite: reloading always fills the
## cylinder.

signal changed

var capacity: int
var loaded: int
## Minimum seconds between two shots.
var fire_interval: float
var reload_seconds: float

var _cooldown: float = 0.0
var _reloading: bool = false
var _reload_elapsed: float = 0.0


## Creates the revolver with the cylinder full. Negative values become zero.
func _init(cylinder_size: int, interval: float, reload_time: float) -> void:
	capacity = maxi(cylinder_size, 0)
	loaded = capacity
	fire_interval = maxf(interval, 0.0)
	reload_seconds = maxf(reload_time, 0.0)


## It is reloading.
func is_reloading() -> bool:
	return _reloading


## There is a round, the fire rate allows it and it is not reloading.
func can_fire() -> bool:
	return loaded > 0 and _cooldown <= 0.0 and not _reloading


## Spends a round. Returns false when it cannot shoot now.
func fire() -> bool:
	if not can_fire():
		return false
	loaded -= 1
	_cooldown = fire_interval
	changed.emit()
	return true


## Starts reloading. Returns false with the cylinder full or already reloading.
func start_reload() -> bool:
	if _reloading or loaded >= capacity:
		return false
	_reloading = true
	_reload_elapsed = 0.0
	changed.emit()
	return true


## Interrupts the reload (switched tools, for example). The rounds in the cylinder stay.
func cancel_reload() -> void:
	if not _reloading:
		return
	_reloading = false
	changed.emit()


## Passes the time: counts the wait between shots and finishes the reload, filling the cylinder.
func update(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	if not _reloading:
		return
	_reload_elapsed += delta
	if _reload_elapsed >= reload_seconds:
		_reloading = false
		loaded = capacity
		changed.emit()
