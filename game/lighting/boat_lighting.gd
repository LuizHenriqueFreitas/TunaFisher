class_name BoatLighting
extends Node3D
## The boat's lighting: links the bulbs to the generator's power, turns on the emergency light
## when it stops and calculates the light level the darkness enemies (M5) query.
## The failure draw lives in the MaintenanceFailures child.

signal light_level_changed(level: float)

## Light level from 0 to 1 (LightingRules.light_level).
var light_level: float = 0.0

var _bulbs: Array[Bulb] = []

@onready var _generator: Generator = $Generator
@onready var _bulbs_root: Node3D = $Bulbs
@onready var _emergency_lights: Node3D = $EmergencyLights
@onready var _failures: MaintenanceFailures = $MaintenanceFailures


## Gathers the scene's bulbs, connects the signals, hands the generator and the bulbs to
## MaintenanceFailures (which starts drawing failures) and applies the generator's current state.
func _ready() -> void:
	for child: Node in _bulbs_root.get_children():
		var bulb: Bulb = child as Bulb
		if bulb != null:
			_bulbs.append(bulb)
			bulb.changed.connect(_refresh_light_level)
	_generator.running_changed.connect(_on_generator_running_changed)
	_failures.watch(_generator, _bulbs)
	_on_generator_running_changed(_generator.is_running())


## The boat's bulbs, in scene order. The storm flyers choose among them.
func bulbs() -> Array[Bulb]:
	return _bulbs


## Multiplies the maintenance times of the generator and the bulbs (the run's bonus).
func set_maintenance_time_multiplier(multiplier: float) -> void:
	_generator.hold_multiplier = multiplier
	for bulb: Bulb in _bulbs:
		bulb.hold_multiplier = multiplier


## The night's difficulty: failures [param multiplier] times more frequent.
func set_failure_frequency(multiplier: float) -> void:
	_failures.set_frequency_multiplier(multiplier)


## The storm's strength, from 0 to 1: the failures become more frequent.
func set_storm_strength(strength: float) -> void:
	_failures.set_storm_strength(strength)


## Turns the bulbs' power on or off and lights the emergency light when the generator stops.
func _on_generator_running_changed(running: bool) -> void:
	for bulb: Bulb in _bulbs:
		bulb.set_powered(running)
	_emergency_lights.visible = not running
	_refresh_light_level()


## Recalculates the light level and announces it through the light_level_changed signal when it
## changes.
func _refresh_light_level() -> void:
	var good_bulbs: int = 0
	for bulb: Bulb in _bulbs:
		if not bulb.is_broken():
			good_bulbs += 1
	var level: float = LightingRules.light_level(good_bulbs, _bulbs.size(), _generator.is_running())
	if not is_equal_approx(level, light_level):
		light_level = level
		light_level_changed.emit(level)
