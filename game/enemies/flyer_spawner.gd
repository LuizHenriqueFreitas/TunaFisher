class_name FlyerSpawner
extends Node3D
## Brings flyers from the sea while the storm lasts and sends them all away when it ends.
## It sits inside Actors, so it freezes at dawn together with them.

@export var flyer_scene: PackedScene
## Seconds between the start of the storm and the first flyer.
@export var first_spawn_seconds: float = 4.0
@export var spawn_seconds: float = 12.0
@export var max_alive: int = 2
## Horizontal distance from the boat, over the sea, from which they arrive.
@export var spawn_distance: float = 25.0
@export var spawn_height: float = 10.0

var _player: Node3D
var _player_health: Health
var _lighting: BoatLighting
var _flyers: Array[Flyer] = []
var _active: bool = false
var _until_spawn: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
# The night's difficulty (set_difficulty): 1 changes nothing.
var _interval_multiplier: float = 1.0
var _health_multiplier: float = 1.0
var _damage_multiplier: float = 1.0


## Draws the seed.
func _ready() -> void:
	_rng.randomize()


## During the storm, counts the interval and brings a new flyer if there is a free slot.
func _process(delta: float) -> void:
	if not _active:
		return
	_until_spawn -= delta
	if _until_spawn <= 0.0 and _flyers.size() < max_alive:
		_until_spawn = spawn_seconds * _interval_multiplier
		spawn()


## The night's difficulty: multiplies the interval between flyers and the health and damage of each
## one.
func set_difficulty(
	interval_multiplier: float, health_multiplier: float, damage_multiplier: float
) -> void:
	_interval_multiplier = interval_multiplier
	_health_multiplier = health_multiplier
	_damage_multiplier = damage_multiplier


## Starts listening to the storm. Called by the Night.
func start(storm: Storm, lighting: BoatLighting, player: Node3D, player_health: Health) -> void:
	_lighting = lighting
	_player = player
	_player_health = player_health
	storm.started.connect(_on_storm_started)
	storm.ended.connect(_on_storm_ended)


## Makes a flyer arrive from a point drawn over the sea. Public for the tests.
func spawn() -> Flyer:
	var angle: float = _rng.randf_range(0.0, TAU)
	var flyer: Flyer = flyer_scene.instantiate() as Flyer
	add_child(flyer)
	flyer.global_position = Vector3(
		cos(angle) * spawn_distance, spawn_height, sin(angle) * spawn_distance
	)
	flyer.removed.connect(_on_flyer_removed.bind(flyer))
	flyer.strengthen(_health_multiplier, _damage_multiplier)
	flyer.start(_player, _player_health, _lighting.bulbs())
	_flyers.append(flyer)
	return flyer


## Turns the spawning on and starts the count to the first flyer (first_spawn_seconds).
func _on_storm_started() -> void:
	_active = true
	_until_spawn = first_spawn_seconds


## Turns the spawning off and sends the flyers away.
func _on_storm_ended() -> void:
	_active = false
	for flyer: Flyer in _flyers:
		flyer.leave()


## Removes from the list the flyer that left.
func _on_flyer_removed(flyer: Flyer) -> void:
	_flyers.erase(flyer)
