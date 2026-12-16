class_name Flyer
extends CharacterBody3D
## Storm flyer: arrives from the sea, circles the boat and dives at the player or at a good bulb
## in sight (the walls block the view, so the cabin protects). It warns before
## diving by lighting up its eyes. It ignores the flashlight; it dies from shots and leaves
## when the storm ends. The decisions live in FlyerBrain.

signal removed

## Distance, in meters, to consider it has reached a point of the flight.
const ARRIVAL_DISTANCE: float = 0.5
## Height of the player's eyes above the feet: the dive aims at the head.
const PLAYER_HEAD_HEIGHT: float = 1.6

@export var cruise_speed: float = 5.0
@export var dive_speed: float = 9.0
@export var circle_radius: float = 7.0
## Height, in world y, of the circle above the boat.
@export var circle_height: float = 6.0
@export var circle_seconds_min: float = 3.0
@export var circle_seconds_max: float = 6.0
@export var warning_seconds: float = 0.6
@export var attack_damage: float = 15.0
## The dive hits the player who is still within this distance of the aimed point.
@export var hit_radius: float = 1.2
## Chance of choosing the player when they and a bulb are in sight.
@export var player_chance: float = 0.5
## A dive that does not reach the point within this time (it hit a wall) ends anyway.
@export var max_dive_seconds: float = 3.0
## On moving away to this distance from the boat, while leaving, it disappears.
@export var leave_distance: float = 40.0
@export var death_seconds: float = 1.5
@export var wing_flap_speed: float = 10.0
@export var wing_flap_degrees: float = 40.0
## Scale of the eyes during the warning.
@export var warning_eye_scale: float = 2.0

var brain: FlyerBrain = FlyerBrain.new()

var _player: Node3D
var _player_health: Health
var _bulbs: Array[Bulb] = []
var _orbit_angle: float = 0.0
var _dive_point: Vector3 = Vector3.ZERO
var _dive_bulb: Bulb
var _dive_seconds: float = 0.0
var _flap_time: float = 0.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

@onready var _collision: CollisionShape3D = $CollisionShape3D
@onready var _left_wing: Node3D = $Model/LeftWing
@onready var _right_wing: Node3D = $Model/RightWing
@onready var _eyes: Node3D = $Model/Eyes
@onready var _health: Health = $Health
@onready var _hurtbox: Hurtbox = $Hurtbox


## Draws the seed, passes the warning time to the FlyerBrain and connects the state and death
## signals.
func _ready() -> void:
	_rng.randomize()
	brain.warning_seconds = warning_seconds
	brain.state_changed.connect(_on_brain_state_changed)
	_health.died.connect(brain.kill)


## Without a player (before start), does nothing. Otherwise, flaps its wings, advances the brain and
## acts according to the state: arrives, circles, warns, dives, returns, leaves or falls.
func _physics_process(delta: float) -> void:
	if _player == null:
		return
	_flap(delta)
	brain.update(
		delta,
		_can_see(_player_head()),
		not _visible_bulbs().is_empty(),
		_rng.randf(),
		player_chance
	)
	match brain.state:
		FlyerBrain.State.ARRIVING:
			if _fly_toward(_orbit_point(), cruise_speed):
				brain.arrived(_circle_seconds())
		FlyerBrain.State.CIRCLING:
			_orbit_angle += cruise_speed / circle_radius * delta
			_fly_toward(_orbit_point(), cruise_speed)
		FlyerBrain.State.WARNING:
			velocity = Vector3.ZERO
			_face(_target_point())
		FlyerBrain.State.DIVING:
			_dive(delta)
		FlyerBrain.State.RETURNING:
			if _fly_toward(_orbit_point(), cruise_speed):
				brain.returned(_circle_seconds())
		FlyerBrain.State.LEAVING:
			_leave()
		FlyerBrain.State.DEAD:
			_fall(delta)


## Starts flying to the boat. Called by the FlyerSpawner right after entering the tree.
func start(player: Node3D, player_health: Health, bulbs: Array[Bulb]) -> void:
	_player = player
	_player_health = player_health
	_bulbs = bulbs
	# Enters the circle from the side it came from.
	_orbit_angle = atan2(global_position.z, global_position.x)


## Multiplies the health and the damage (the night's difficulty). Called right after entering the
## tree.
func strengthen(health_multiplier: float, damage_multiplier: float) -> void:
	_health.set_max_health(_health.max_health * health_multiplier)
	attack_damage *= damage_multiplier


## The storm ended.
func leave() -> void:
	brain.leave()


## Flies to the point. Returns true when it arrived.
func _fly_toward(point: Vector3, speed: float) -> bool:
	var to_point: Vector3 = point - global_position
	if to_point.length() <= ARRIVAL_DISTANCE:
		velocity = Vector3.ZERO
		return true
	velocity = to_point.normalized() * speed
	_face(point)
	move_and_slide()
	return false


## Flies to the aimed point and, on arriving or exceeding max_dive_seconds, hits the player only if
## their head is still within hit_radius of the point (whoever moves escapes); if the target is a
## bulb, burns it out. Then notifies the brain.
func _dive(delta: float) -> void:
	_dive_seconds += delta
	var arrived: bool = _fly_toward(_dive_point, dive_speed)
	if not arrived and _dive_seconds < max_dive_seconds:
		return
	if brain.target == FlyerBrain.Target.PLAYER:
		if _player_head().distance_to(_dive_point) <= hit_radius:
			_player_health.damage(attack_damage)
	elif is_instance_valid(_dive_bulb):
		_dive_bulb.burn_out()
	brain.dive_finished()


## Moves away from the boat climbing and disappears on passing leave_distance.
func _leave() -> void:
	var outward: Vector3 = Vector3(global_position.x, 0.0, global_position.z).normalized()
	if outward == Vector3.ZERO:
		outward = Vector3.RIGHT
	velocity = (outward + Vector3.UP * 0.3).normalized() * cruise_speed * 1.5
	_face(global_position + velocity)
	move_and_slide()
	if Vector2(global_position.x, global_position.z).length() >= leave_distance:
		_remove()


## Falls with gravity, without sliding horizontally.
func _fall(delta: float) -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	velocity.y -= _gravity * delta
	global_position += velocity * delta


## Flaps the wings in opposite directions.
func _flap(delta: float) -> void:
	_flap_time += delta * wing_flap_speed
	var angle: float = deg_to_rad(wing_flap_degrees) * sin(_flap_time)
	_left_wing.rotation.z = angle
	_right_wing.rotation.z = -angle


## Returns the point of the circle above the boat at the current angle.
func _orbit_point() -> Vector3:
	return Vector3(
		cos(_orbit_angle) * circle_radius, circle_height, sin(_orbit_angle) * circle_radius
	)


## Returns the position of the player's head, PLAYER_HEAD_HEIGHT above the feet.
func _player_head() -> Vector3:
	return _player.global_position + Vector3.UP * PLAYER_HEAD_HEIGHT


## Returns where the dive aims: the drawn bulb, if it still exists; otherwise, the player's head
## (and the dive deals no damage, because the target is still the bulb).
func _target_point() -> Vector3:
	if brain.target == FlyerBrain.Target.BULB and is_instance_valid(_dive_bulb):
		return _dive_bulb.global_position
	return _player_head()


## Returns the good bulbs in sight, with no wall in the way.
func _visible_bulbs() -> Array[Bulb]:
	var in_sight: Array[Bulb] = []
	for bulb: Bulb in _bulbs:
		if is_instance_valid(bulb) and not bulb.is_broken() and _can_see(bulb.global_position):
			in_sight.append(bulb)
	return in_sight


## Returns true if there is no wall between the flyer and the point.
func _can_see(point: Vector3) -> bool:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		global_position, point, PhysicsLayers.WORLD
	)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## Draws how long it circles before choosing the dive's target.
func _circle_seconds() -> float:
	return _rng.randf_range(circle_seconds_min, circle_seconds_max)


## Turns to face the point, ignoring almost vertical directions.
func _face(point: Vector3) -> void:
	var direction: Vector3 = point - global_position
	# look_at fails with the direction parallel to "up", as in a straight dive.
	if direction.length() < 0.01 or absf(direction.normalized().dot(Vector3.UP)) > 0.99:
		return
	look_at(point, Vector3.UP)


## Announces through the removed signal and frees the node.
func _remove() -> void:
	removed.emit()
	queue_free()


## Reacts to each state change: adjusts the eyes; in the warning draws the target bulb among those
## in sight; in the dive fixes the aimed point; on death turns off the collision and the hurtbox and
## schedules the removal after death_seconds.
func _on_brain_state_changed(state: FlyerBrain.State) -> void:
	var eye_scale: float = warning_eye_scale if state == FlyerBrain.State.WARNING else 1.0
	_eyes.scale = Vector3.ONE * eye_scale
	match state:
		FlyerBrain.State.WARNING:
			# The target is decided at the start of the warning: a bulb drawn among those in sight.
			var bulbs: Array[Bulb] = _visible_bulbs()
			_dive_bulb = (
				bulbs[_rng.randi_range(0, bulbs.size() - 1)] if not bulbs.is_empty() else null
			)
		FlyerBrain.State.DIVING:
			# Aims where the target is now; whoever moves during the dive escapes.
			_dive_point = _target_point()
			_dive_seconds = 0.0
		FlyerBrain.State.DEAD:
			_collision.disabled = true
			_hurtbox.collision_layer = 0
			get_tree().create_timer(death_seconds).timeout.connect(_remove)
