class_name StormWeather
extends Node3D
## The storm's weather: rain falling on the boat (without raining inside the cabin) and lightning.
## The Night sets the strength from 0 to 1; the rain follows the strength, and lightning only
## strikes near the peak.

## Minimum storm strength for lightning to strike.
@export var lightning_min_strength: float = 0.6
@export var lightning_min_seconds: float = 5.0
@export var lightning_max_seconds: float = 14.0
@export var lightning_energy: float = 2.5

var _strength: float = 0.0
var _until_lightning: float = 0.0
var _flash: Tween
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

@onready var _rain: GPUParticles3D = $Rain
@onready var _lightning: DirectionalLight3D = $Lightning


## Draws the seed, hides the lightning, zeroes the rain and schedules the first lightning.
func _ready() -> void:
	_rng.randomize()
	_lightning.visible = false
	set_strength(0.0)
	_schedule_lightning()


## With a strength of at least lightning_min_strength, counts the interval and strikes a lightning,
## drawing the next one.
func _process(delta: float) -> void:
	if _strength < lightning_min_strength:
		return
	_until_lightning -= delta
	if _until_lightning <= 0.0:
		_strike()
		_schedule_lightning()


## The storm's strength, limited to 0 to 1: sets the amount of rain, which stops at 0.
## Lightning only strikes from lightning_min_strength on.
func set_strength(strength: float) -> void:
	_strength = clampf(strength, 0.0, 1.0)
	_rain.amount_ratio = _strength
	_rain.emitting = _strength > 0.0


## Draws how long until the next lightning.
func _schedule_lightning() -> void:
	_until_lightning = _rng.randf_range(lightning_min_seconds, lightning_max_seconds)


## Makes the lightning's double flash (rises, falls, rises and fades) and hides the light at the
## end, so it does not render shadows needlessly.
func _strike() -> void:
	if _flash != null:
		_flash.kill()
	_lightning.visible = true
	_lightning.light_energy = 0.0
	_flash = create_tween()
	_flash.tween_property(_lightning, "light_energy", lightning_energy, 0.05)
	_flash.tween_property(_lightning, "light_energy", lightning_energy * 0.15, 0.08)
	_flash.tween_property(_lightning, "light_energy", lightning_energy * 0.8, 0.05)
	_flash.tween_property(_lightning, "light_energy", 0.0, 0.3)
	_flash.tween_callback(_lightning.hide)
