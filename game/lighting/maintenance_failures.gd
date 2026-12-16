class_name MaintenanceFailures
extends Node
## Draws the maintenance failures: the generator breaks down while running and the lit bulbs
## burn out. The storm shortens the intervals; each night's difficulty (M7) will change
## the base values.

## Mean interval, in seconds of running, between generator breakdowns. 0 turns it off.
@export var generator_mean_seconds: float = 240.0
## Mean life of each bulb, in seconds lit. 0 turns it off.
@export var bulb_mean_seconds: float = 720.0
## How many times more frequent the failures become at the storm's peak.
@export var storm_failure_multiplier: float = 3.0

var _generator: Generator
var _bulbs: Array[Bulb] = []
var _storm_strength: float = 0.0
# The night's difficulty: how many times more frequent the failures become (1 changes nothing).
var _frequency_multiplier: float = 1.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


## Draws the seed of the random number generator.
func _ready() -> void:
	_rng.randomize()


## Each step draws the generator's breakdown, if it is running, and the burnout of each lit bulb.
## Does nothing before watch().
func _process(delta: float) -> void:
	if _generator == null:
		return
	var generator_mean: float = LightingRules.storm_mean(
		generator_mean_seconds / _frequency_multiplier, _storm_strength, storm_failure_multiplier
	)
	var breakdown_chance: float = LightingRules.failure_chance(delta, generator_mean)
	if _generator.is_running() and _rng.randf() < breakdown_chance:
		_generator.break_down()
	var bulb_mean: float = LightingRules.storm_mean(
		bulb_mean_seconds / _frequency_multiplier, _storm_strength, storm_failure_multiplier
	)
	var burnout_chance: float = LightingRules.failure_chance(delta, bulb_mean)
	for bulb: Bulb in _bulbs:
		if bulb.is_lit() and _rng.randf() < burnout_chance:
			bulb.burn_out()


## Starts drawing failures for this generator and these bulbs. Called by the BoatLighting.
func watch(generator: Generator, bulbs: Array[Bulb]) -> void:
	_generator = generator
	_bulbs = bulbs


## The night's difficulty: failures [param multiplier] times more frequent.
func set_frequency_multiplier(multiplier: float) -> void:
	_frequency_multiplier = maxf(multiplier, 0.01)


## The storm's strength, from 0 to 1.
func set_storm_strength(strength: float) -> void:
	_storm_strength = clampf(strength, 0.0, 1.0)
