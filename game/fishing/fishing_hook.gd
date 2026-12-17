class_name FishingHook
extends RigidBody3D
## Hook with a bobber, a physical body: flies with gravity and air drag, enters the water with the
## water's buoyancy and drag, floats following the waves and is tied to the rod by the line. The
## math lives in HookRules; here the world is only read and the result applied. It is a child of the
## rod with top_level, so the camera does not carry it.

## Landed on the water; [param position] is where it touched the surface.
signal landed(position: Vector3)
## Stopped on the boat without reaching the water: the cast did not count.
signal landed_on_boat
## Flew too long without reaching the water.
signal lost

enum State { STOWED, FLYING, FLOATING }

## Maximum flight time, in seconds, before the cast is given up as lost.
const MAX_FLIGHT_SECONDS: float = 10.0
## Line length treated as unlimited during the flight.
const UNLIMITED_LINE: float = 1.0e6
## Shortest line length, in meters.
const MIN_LINE_LENGTH: float = 0.5
## Speed, in m/s, below which the hook in contact with the boat counts as still.
const REST_SPEED: float = 0.5
## How long, in seconds, still in contact with the boat until the cast is given up as lost.
const REST_SECONDS: float = 0.6

## The rod's tip, where the line is tied.
@export var line_anchor: Node3D
## The bobber's radius, in meters, used in the buoyancy and drag math. The mass is the body's.
@export var bobber_radius: float = 0.08
@export_group("Water")
## Force, in newtons, with which the fish pulls the bobber down during the bite.
@export var bite_pull_force: float = 14.0
## How many meters above and below the hook to look for the surface.
@export var probe_range: float = 3.0
@export_group("Line")
## Stiffness of the taut line's spring, in 1/s².
@export var line_stiffness: float = 40.0
## Line slack on landing: length = distance × this value.
@export var line_slack: float = 1.1
## Speed at which the line's length changes when reeling in, in meters per second.
@export var reel_speed: float = 3.0

var state: State = State.STOWED
## The line's maximum length now; the hook does not go past it.
var line_length: float = UNLIMITED_LINE
## Height of the water's surface under the hook at the last query; -INF if not found yet.
var surface_y: float = -INF

var _biting: bool = false
var _flight_time: float = 0.0
var _rest_time: float = 0.0
var _target_line_length: float = UNLIMITED_LINE
## Launch requested and not yet applied to the body (see _integrate_forces).
var _launch_pending: bool = false
var _launch_from: Vector3 = Vector3.ZERO
var _launch_velocity: Vector3 = Vector3.ZERO
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var _shape: CollisionShape3D = $CollisionShape3D


## Starts stowed.
func _ready() -> void:
	stow()


## Looks for the water, lands the hook that reached it, applies drag, buoyancy and the line's limit
## and, in flight, gives the cast up as lost if the hook settled on the boat or flew too long. With
## the launch not yet applied to the body, does nothing: the body is still where it was stowed.
func _physics_process(delta: float) -> void:
	if state == State.STOWED or _launch_pending:
		return
	if not visible:
		show()
	var immersion: float = _immersion()
	if state == State.FLYING:
		if immersion > 0.0:
			_land()
		elif _has_failed_flight(delta):
			return
	var accel: Vector3 = Vector3.ZERO
	if immersion > 0.0:
		var pull: float = bite_pull_force if _biting else 0.0
		accel += HookRules.water_acceleration(
			immersion, linear_velocity, bobber_radius, mass, _gravity * gravity_scale, pull, delta
		)
	else:
		accel += HookRules.air_acceleration(linear_velocity, bobber_radius, mass, delta)
	if state == State.FLOATING:
		line_length = move_toward(line_length, _target_line_length, reel_speed * delta)
		var anchor: Vector3 = line_anchor.global_position
		accel += HookRules.pull_acceleration(global_position, anchor, line_length, line_stiffness)
		linear_velocity = HookRules.limit_velocity(
			global_position, linear_velocity, anchor, line_length
		)
	apply_central_force(accel * mass)


## Applies the requested launch in the physics step: puts the body at _launch_from with
## _launch_velocity.
func _integrate_forces(body_state: PhysicsDirectBodyState3D) -> void:
	if not _launch_pending:
		return
	# Moving the node (global_position) is not enough: the engine sometimes synced the old position
	# back before receiving the new one, and the hook left from where it had been stowed, with the
	# new velocity. Here, inside the step, the position always holds.
	body_state.transform = Transform3D(Basis.IDENTITY, _launch_from)
	body_state.linear_velocity = _launch_velocity
	body_state.angular_velocity = Vector3.ZERO
	_launch_pending = false


## Says whether the hook is off the rod (flying or in the water), already at the point it was cast
## from.
func is_deployed() -> bool:
	return state != State.STOWED and not _launch_pending


## Throws the hook from [param from] with [param velocity]; the line starts unlimited. The body is
## only moved on the next physics step, and until then the hook is invisible and is_deployed() is
## false.
func launch(from: Vector3, velocity: Vector3) -> void:
	state = State.FLYING
	_biting = false
	_flight_time = 0.0
	_rest_time = 0.0
	line_length = UNLIMITED_LINE
	_target_line_length = UNLIMITED_LINE
	surface_y = -INF
	# Deferred like stow(): deferred calls run in order, so the last request wins.
	_shape.set_deferred("disabled", false)
	freeze = false
	_launch_from = from
	_launch_velocity = velocity
	_launch_pending = true


## Reels the hook back to the rod: hides it, stops it and discards the launch not yet applied.
func stow() -> void:
	state = State.STOWED
	_biting = false
	_launch_pending = false
	freeze = true
	_shape.set_deferred("disabled", true)
	hide()


## Turns the bite's sinking on or off.
func set_biting(biting: bool) -> void:
	_biting = biting


## Asks the line to shorten to [param length]; the hook is pulled close to the rod.
func reel_to(length: float) -> void:
	_target_line_length = maxf(length, MIN_LINE_LENGTH)


## How much of the bobber is below the surface (0 if it is above or there is no water nearby). Keeps
## the surface's height in surface_y.
func _immersion() -> float:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		global_position + Vector3.UP * probe_range,
		global_position + Vector3.DOWN * probe_range,
		PhysicsLayers.WATER
	)
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return 0.0
	var surface: Vector3 = hit["position"]
	surface_y = surface.y
	return HookRules.immersion(surface_y, global_position.y, bobber_radius)


## Starts floating and announces where it touched the water; the line gets the line_slack slack.
func _land() -> void:
	state = State.FLOATING
	var anchor: Vector3 = line_anchor.global_position
	line_length = maxf(global_position.distance_to(anchor) * line_slack, MIN_LINE_LENGTH)
	_target_line_length = line_length
	landed.emit(global_position)


## Says whether the flight failed and announces it: the hook flew too long or sat still on the boat.
## Hitting the boat and falling on is not a failure: the hook just bounces and may still fall in the
## sea.
func _has_failed_flight(delta: float) -> bool:
	_flight_time += delta
	if _flight_time > MAX_FLIGHT_SECONDS:
		lost.emit()
		return true
	var resting: bool = HookRules.is_resting(linear_velocity.length(), REST_SPEED)
	if get_contact_count() > 0 and resting:
		_rest_time += delta
	else:
		_rest_time = 0.0
	if _rest_time >= REST_SECONDS:
		landed_on_boat.emit()
		return true
	return false
