class_name BoatSway
extends Node3D
## The boat's visual sway (decision 0008). The boat stays still in the physics; this node, which
## contains everything outside the boat, turns by the inverse of the sway, and the sky follows.

## Current sway, in radians (x = pitch, z = roll), every frame. The player uses it to
## offset part of the sway in the camera.
signal sway_changed(angles: Vector3)

## The scene's Environment, so the sky turns together with the sea.
@export var environment: Environment
## The sea's height relative to the boat's origin, in meters. The deck is at y = 1, so -0.6 gives
## 1.6 m of freeboard. It is also the axis around which the outside world turns.
@export var sea_level: float = -0.6
@export_group("Boat movement")
## Pitch (bow rises and falls): amplitude in degrees and period in seconds.
@export var pitch_amplitude_degrees: float = 0.8
@export var pitch_period: float = 6.5
## Roll (side to side). The hull has a 5 m beam, and a boat like that rolls in up to ~5 s.
@export var roll_amplitude_degrees: float = 1.5
@export var roll_period: float = 5.0
## Multiplies the sway outside the storm.
@export var intensity: float = 1.0
## Sway multiplier at the storm's peak.
@export var storm_intensity: float = 3.0

var _time: float = 0.0
var _storm_strength: float = 0.0


## Puts the sea at the sea_level height and warns if the Environment is missing, without which the
## sky does not follow the sway.
func _ready() -> void:
	position.y = sea_level
	if environment == null:
		push_warning("BoatSway without an Environment: the sky will not follow the sway.")


## Turns the outside world, and the sky with it, in the direction opposite to the boat's sway, and
## announces the sway through the sway_changed signal.
func _process(delta: float) -> void:
	_time += delta
	var pitch_amplitude: float = deg_to_rad(pitch_amplitude_degrees)
	var roll_amplitude: float = deg_to_rad(roll_amplitude_degrees)
	var sway: Vector3 = SwayRules.angles(
		_time, pitch_amplitude, pitch_period, roll_amplitude, roll_period, effective_intensity()
	)
	# When the boat tilts to one side, whoever is aboard sees the world tilt to the other.
	rotation = -sway
	if environment != null:
		environment.sky_rotation = -sway
	sway_changed.emit(sway)


## The storm's strength, from 0 to 1: takes the sway from [member intensity] up to
## [member storm_intensity]. Only the amplitude changes, so the motion does not jump.
func set_storm_strength(strength: float) -> void:
	_storm_strength = clampf(strength, 0.0, 1.0)


## Returns the sway's intensity now: [member intensity] without a storm, rising up to [member
## storm_intensity] as it grows.
func effective_intensity() -> float:
	return lerpf(intensity, storm_intensity, _storm_strength)
