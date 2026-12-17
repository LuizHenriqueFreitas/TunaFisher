class_name SkyDriver
extends Node
## Links the Sky3D addon's sky to the game (decision 0016): the time comes from the NightClock, not
## from the addon's clock, and the storm closes up the sky (clouds, fog, moon and sky brightness).
## Sky3D's nodes only exist after it enters the tree, so everything is set in _ready.

@export var sky_3d: Sky3D
@export var night_clock: NightClock
@export_group("Sky date")
## Date and place of the sky: full moon near the equinox, at the equator and with no time zone, so
## the moon crosses the whole night and the sun rises near 06:00.
@export var year: int = 2025
@export var month: int = 3
@export var day: int = 14
@export_group("Moon")
## The moon's radius, as a fraction of the distance to the sky: the apparent diameter is
## 2·asin(moon_size). 0.02 gives about 2.3°, a little bigger than the real moon (0.5°), which would
## be only about 4 px at the low resolution. Sky3D's default (0.07) gives 8° and makes the moon look
## close.
@export_range(0.001, 0.2, 0.001) var moon_size: float = 0.02
@export_group("Storm")
@export var clear_cloud_coverage: float = 0.25
@export var storm_cloud_coverage: float = 1.0
@export var clear_fog_density: float = 0.0007
@export var storm_fog_density: float = 0.01
## The sky's brightness at the storm's peak, as a fraction of the normal brightness.
@export var storm_sky_brightness: float = 0.35

## The storm strength applied now, from 0 to 1.
var storm_strength: float = 0.0

var _clear_moon_energy: float = 0.0
var _clear_skydome_energy: float = 0.0


## Without Sky3D or NightClock, warns and turns off the processing. Otherwise, turns off Sky3D's own
## clock, sets the date, place and moon size and applies the clear sky and the current time.
func _ready() -> void:
	if sky_3d == null or night_clock == null:
		push_warning("SkyDriver without Sky3D or NightClock: the sky does not follow the night.")
		set_process(false)
		return
	sky_3d.game_time_enabled = false
	sky_3d.editor_time_enabled = false
	var time_of_day: TimeOfDay = sky_3d.tod
	time_of_day.latitude = 0.0
	time_of_day.longitude = 0.0
	time_of_day.utc = 0.0
	time_of_day.year = year
	time_of_day.month = month
	time_of_day.day = day
	sky_3d.sky.moon_size = moon_size
	_clear_moon_energy = sky_3d.moon_energy
	_clear_skydome_energy = sky_3d.skydome_energy
	set_storm_strength(0.0)
	_apply_time()


## Updates the sky's time every frame.
func _process(_delta: float) -> void:
	_apply_time()


## The sky's Environment, so the sway turns the sky together with the sea.
func environment() -> Environment:
	return sky_3d.environment


## The storm's strength, from 0 to 1: more clouds and fog, the moon off and a darker sky.
func set_storm_strength(strength: float) -> void:
	storm_strength = clampf(strength, 0.0, 1.0)
	var dome: SkyDome = sky_3d.sky
	dome.cumulus_coverage = lerpf(clear_cloud_coverage, storm_cloud_coverage, storm_strength)
	dome.fog_density = lerpf(clear_fog_density, storm_fog_density, storm_strength)
	sky_3d.moon_energy = _clear_moon_energy * (1.0 - storm_strength)
	sky_3d.skydome_energy = _clear_skydome_energy * lerpf(1.0, storm_sky_brightness, storm_strength)


## Passes the NightClock's time (minutes since midnight; 23:00 = 1380) to Sky3D, which asks for
## hours.
func _apply_time() -> void:
	sky_3d.current_time = night_clock.clock_minutes() / 60.0
