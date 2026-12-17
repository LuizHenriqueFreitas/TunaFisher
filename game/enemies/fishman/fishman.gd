class_name Fishman
extends CharacterBody3D
## Fishman: climbs over the railing when the boat goes dark, chases the player along the navigation
## mesh and attacks up close. Stunned, it closes its eyes; with the light back, it flees over the
## nearest railing; dead, it falls and disappears. The decisions live in FishmanBrain; movement,
## visuals and damage come in here.

signal removed

## Horizontal distance, in meters, to consider it has reached the flight point.
const ARRIVAL_DISTANCE: float = 0.4

@export var move_speed: float = 2.6
@export var flee_speed: float = 3.5
@export var attack_damage: float = 20.0
@export var climb_seconds: float = 1.5
@export var attack_range: float = 1.4
@export var windup_seconds: float = 0.6
@export var recover_seconds: float = 1.0
@export var stun_seconds: float = 1.0
@export var stun_immunity_seconds: float = 2.0
## How often, in seconds, the path to the destination is recalculated.
@export var repath_seconds: float = 0.2
@export var death_seconds: float = 0.6
## How far the body leans back in the blow's wind-up, in degrees.
@export var windup_lean_degrees: float = 20.0

var brain: FishmanBrain = FishmanBrain.new()
## The water's height, in global y: where it climbs from and where it dives to when fleeing. The
## FishmanSpawner sets it before it climbs.
var sea_level: float = 0.0

var _target: Node3D
var _target_health: Health
## The boat's climb points: one of them is where it climbs, the nearest is where it flees.
var _climb_points: Array[Marker3D] = []
var _climb_point: Marker3D
var _tween: Tween
var _repath_left: float = 0.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var _collision: CollisionShape3D = $CollisionShape3D
@onready var _model: Node3D = $Model
@onready var _eyes: Node3D = $Model/Eyes
@onready var _health: Health = $Health
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _light_sensor: LightSensor = $LightSensor
@onready var _agent: NavigationAgent3D = $NavigationAgent3D


## Passes the inspector's parameters to the FishmanBrain and connects the signals: blow, death,
## light on the face and state change.
func _ready() -> void:
	brain.climb_seconds = climb_seconds
	brain.attack_range = attack_range
	brain.windup_seconds = windup_seconds
	brain.recover_seconds = recover_seconds
	brain.stun_seconds = stun_seconds
	brain.stun_immunity_seconds = stun_immunity_seconds
	brain.state_changed.connect(_on_brain_state_changed)
	brain.attack_landed.connect(_on_brain_attack_landed)
	_health.died.connect(brain.kill)
	_light_sensor.lit.connect(stun)


## Moves the body according to the brain's state: chases or flees; stays still and facing the target
## when winding up, recovering or stunned. While climbing, the climb_aboard tween moves it; without
## a target or dead, does nothing.
func _physics_process(delta: float) -> void:
	if _target == null or brain.state == FishmanBrain.State.DEAD:
		return
	brain.update(delta, _flat_distance_to(_target.global_position))
	match brain.state:
		FishmanBrain.State.CLIMBING:
			return
		FishmanBrain.State.CHASING:
			_walk_toward(_target.global_position, move_speed, delta)
			_face(_target.global_position)
		FishmanBrain.State.FLEEING:
			_flee(delta)
			return
		_:
			velocity.x = 0.0
			velocity.z = 0.0
			_face(_target.global_position)
	_apply_gravity_and_move(delta)


## Climbs over the railing at the given point and starts chasing the target. Called by the
## FishmanSpawner right after entering the tree.
func climb_aboard(
	point: Marker3D, climb_points: Array[Marker3D], target: Node3D, target_health: Health
) -> void:
	_target = target
	_target_health = target_health
	_climb_points = climb_points
	_climb_point = point
	# While climbing, it goes through the railing: no collision until it steps on the deck.
	_collision.disabled = true
	global_position = _water_point(point)
	_face(point.global_position)
	_tween = create_tween()
	_tween.tween_property(self, "global_position", _crest_point(point), climb_seconds * 0.7)
	_tween.tween_property(self, "global_position", point.global_position, climb_seconds * 0.3)


## Flashlight light on the face (the LightSensor's lit signal).
func stun() -> void:
	brain.stun()


## Multiplies the health and the damage (the night's difficulty). Called right after entering the
## tree.
func strengthen(health_multiplier: float, damage_multiplier: float) -> void:
	_health.set_max_health(_health.max_health * health_multiplier)
	attack_damage *= damage_multiplier


## The boat's light came back.
func flee() -> void:
	brain.flee()


## Sets the horizontal velocity to follow the navigation mesh to the destination, recalculating the
## path every repath_seconds.
func _walk_toward(destination: Vector3, speed: float, delta: float) -> void:
	_repath_left -= delta
	if _repath_left <= 0.0:
		_agent.target_position = destination
		_repath_left = repath_seconds
	var direction: Vector3 = _agent.get_next_path_position() - global_position
	direction.y = 0.0
	if direction.length() < 0.05:
		direction = Vector3.ZERO
	velocity.x = direction.normalized().x * speed
	velocity.z = direction.normalized().z * speed


## Walks to the nearest railing and goes over it. Without climb points, disappears.
func _flee(delta: float) -> void:
	if _tween != null and _tween.is_running():
		return
	var exit_point: Marker3D = _nearest_climb_point()
	if exit_point == null:
		_remove()
		return
	if _flat_distance_to(exit_point.global_position) > ARRIVAL_DISTANCE:
		_walk_toward(exit_point.global_position, flee_speed, delta)
		_face(exit_point.global_position)
		_apply_gravity_and_move(delta)
		return
	_leave_over_side(exit_point)


## Goes over the railing at the given point, falls back into the sea and is then removed.
func _leave_over_side(point: Marker3D) -> void:
	if _tween != null:
		_tween.kill()
	_collision.disabled = true
	_tween = create_tween()
	_tween.tween_property(self, "global_position", _crest_point(point), climb_seconds * 0.3)
	_tween.tween_property(self, "global_position", _water_point(point), climb_seconds * 0.3)
	_tween.tween_callback(_remove)


## Applies gravity off the ground and moves the body.
func _apply_gravity_and_move(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta
	move_and_slide()


## Stops the movement, removes the collision and turns off the hurtbox and the light sensor (the
## body stops receiving shots and light), tips the model over and then removes the node.
func _die() -> void:
	if _tween != null:
		_tween.kill()
	_collision.disabled = true
	# So the next shot goes through the fallen body and the flashlight no longer finds it.
	_hurtbox.collision_layer = 0
	_light_sensor.collision_layer = 0
	_tween = create_tween().set_parallel()
	_tween.tween_property(_model, "rotation:x", deg_to_rad(-90.0), death_seconds)
	_tween.tween_property(_model, "position:y", -0.6, death_seconds)
	_tween.chain().tween_callback(_remove)


## Announces through the removed signal and frees the node.
func _remove() -> void:
	removed.emit()
	queue_free()


## Turns horizontally toward the point.
func _face(point: Vector3) -> void:
	var flat_target: Vector3 = Vector3(point.x, global_position.y, point.z)
	if flat_target.distance_to(global_position) > 0.01:
		look_at(flat_target, Vector3.UP)


## Horizontal distance to the point, ignoring the height.
func _flat_distance_to(point: Vector3) -> float:
	return Vector2(point.x, point.z).distance_to(Vector2(global_position.x, global_position.z))


## Nearest climb point horizontally, or null if there is none.
func _nearest_climb_point() -> Marker3D:
	var nearest: Marker3D = null
	for point: Marker3D in _climb_points:
		if (
			nearest == null
			or _flat_distance_to(point.global_position) < _flat_distance_to(nearest.global_position)
		):
			nearest = point
	return nearest


## Point in the sea, at the water's height (sea_level), next to a climb point (its +Z points
## to the sea).
func _water_point(point: Marker3D) -> Vector3:
	var outward: Vector3 = point.global_basis.z
	var depth: float = point.global_position.y - sea_level
	return point.global_position + outward * 1.4 + Vector3.DOWN * depth


## Point at the top of the railing, above a climb point, which it passes when climbing and leaving.
func _crest_point(point: Marker3D) -> Vector3:
	var outward: Vector3 = point.global_basis.z
	return point.global_position + outward * 0.45 + Vector3.UP * 1.3


## Adjusts eyes, tilt and collision to the new state: end of the climb, flight during the climb and
## death.
func _on_brain_state_changed(state: FishmanBrain.State) -> void:
	_eyes.visible = state != FishmanBrain.State.STUNNED
	var lean: float = (
		deg_to_rad(windup_lean_degrees) if state == FishmanBrain.State.WINDING_UP else 0.0
	)
	_model.rotation.x = lean
	match state:
		FishmanBrain.State.CHASING:
			# End of the climb: ends at the arrival point even if the tween has not finished yet.
			if _collision.disabled:
				if _tween != null:
					_tween.kill()
				global_position = _climb_point.global_position
				_collision.disabled = false
		FishmanBrain.State.FLEEING:
			# Fleeing during the climb: goes back down the same railing.
			if _tween != null and _tween.is_running():
				_leave_over_side(_climb_point)
		FishmanBrain.State.DEAD:
			_die()


## Deals the blow's damage to the target's health.
func _on_brain_attack_landed() -> void:
	if _target_health != null:
		_target_health.damage(attack_damage)
