class_name FishmanSpawner
extends Node3D
## Makes fishmen climb aboard while the boat's light level is below the threshold,
## more often the darker it is (SpawnRules). When the light goes back to the threshold, sends
## everyone fleeing. It sits inside Actors, so it freezes at dawn together with them.
## The climb points are the Marker3D children of ClimbPoints, with the +Z axis pointing to the sea.

@export var fishman_scene: PackedScene
## Light level (0 to 1) below which they climb.
@export var light_threshold: float = 0.5
## Interval between spawns in total darkness.
@export var min_spawn_seconds: float = 6.0
## Interval between spawns just below the threshold.
@export var max_spawn_seconds: float = 20.0
@export var max_alive: int = 3
## A climb point closer to the player than this is not drawn.
@export var min_distance_to_player: float = 2.0

## The water's height (global y) passed to the fishmen: the Night sets it from the BoatSway's.
var sea_level: float = 0.0

var _lighting: BoatLighting
var _target: Node3D
var _target_health: Health
var _climb_points: Array[Marker3D] = []
var _fishmen: Array[Fishman] = []
var _elapsed: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
# The night's difficulty (set_difficulty): 1 changes nothing.
var _interval_multiplier: float = 1.0
var _health_multiplier: float = 1.0
var _damage_multiplier: float = 1.0

@onready var _climb_points_root: Node3D = $ClimbPoints


## Draws the seed and gathers the climb points that are children of ClimbPoints.
func _ready() -> void:
	_rng.randomize()
	for child: Node in _climb_points_root.get_children():
		var point: Marker3D = child as Marker3D
		if point != null:
			_climb_points.append(point)


## With the light below the threshold, accumulates time; on reaching the interval (shorter the
## darker it is) and with fewer than max_alive fish alive, makes a fishman climb at a drawn point
## far from the player. With the light at the threshold or above, resets the time.
func _process(delta: float) -> void:
	if _lighting == null:
		return
	var interval: float = SpawnRules.spawn_interval(
		_lighting.light_level,
		light_threshold,
		min_spawn_seconds * _interval_multiplier,
		max_spawn_seconds * _interval_multiplier
	)
	if interval == SpawnRules.NO_SPAWN:
		_elapsed = 0.0
		return
	_elapsed += delta
	if _elapsed >= interval and _fishmen.size() < max_alive:
		var point: Marker3D = _pick_climb_point()
		if point != null:
			_elapsed = 0.0
			spawn(point)


## Starts watching the boat's light. Called by the Night.
func start(lighting: BoatLighting, target: Node3D, target_health: Health) -> void:
	_lighting = lighting
	_target = target
	_target_health = target_health
	lighting.light_level_changed.connect(_on_lighting_light_level_changed)


## The night's difficulty: multiplies the intervals between spawns and the health and damage of each
## fishman.
func set_difficulty(
	interval_multiplier: float, health_multiplier: float, damage_multiplier: float
) -> void:
	_interval_multiplier = interval_multiplier
	_health_multiplier = health_multiplier
	_damage_multiplier = damage_multiplier


## Makes a fishman, coming out of the water at sea_level, climb at the given point. Public so the
## tests can choose the point.
func spawn(point: Marker3D) -> Fishman:
	var fishman: Fishman = fishman_scene.instantiate() as Fishman
	add_child(fishman)
	fishman.removed.connect(_on_fishman_removed.bind(fishman))
	fishman.strengthen(_health_multiplier, _damage_multiplier)
	fishman.sea_level = sea_level
	fishman.climb_aboard(point, _climb_points, _target, _target_health)
	_fishmen.append(fishman)
	return fishman


## Returns the climb points gathered in _ready.
func climb_points() -> Array[Marker3D]:
	return _climb_points


## Draws a climb point far from the player, or null if they are all close.
func _pick_climb_point() -> Marker3D:
	var candidates: Array[Marker3D] = []
	for point: Marker3D in _climb_points:
		if _is_far_from_target(point):
			candidates.append(point)
	if candidates.is_empty():
		return null
	return candidates[_rng.randi_range(0, candidates.size() - 1)]


## True if the point is at least min_distance_to_player from the player; without a target, always
## true.
func _is_far_from_target(point: Marker3D) -> bool:
	if _target == null:
		return true
	return point.global_position.distance_to(_target.global_position) >= min_distance_to_player


## Sends all the fishmen fleeing while the light is at the threshold or above, on each level
## change.
func _on_lighting_light_level_changed(level: float) -> void:
	if level < light_threshold:
		return
	for fishman: Fishman in _fishmen:
		fishman.flee()


## Removes from the list the fishman that left.
func _on_fishman_removed(fishman: Fishman) -> void:
	_fishmen.erase(fishman)
