class_name LightStun
extends ShapeCast3D
## The part of the flashlight's beam that stuns: while on (enabled), notifies the LightSensors it
## reaches up to stun_range meters, if no wall is in the way. The flashlight turns it on and
## off together with the light.

@export var stun_range: float = 8.0


## Points the beam's reach forward, with stun_range meters.
func _ready() -> void:
	target_position = Vector3(0.0, 0.0, -stun_range)


## With the beam on, exposes to the light each LightSensor reached with no wall in the way.
func _physics_process(_delta: float) -> void:
	if not enabled:
		return
	force_shapecast_update()
	for i: int in get_collision_count():
		var sensor: LightSensor = get_collider(i) as LightSensor
		if sensor != null and _can_see(sensor.global_position):
			sensor.expose_to_light()


## There is no wall between the beam and the point.
func _can_see(point: Vector3) -> bool:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		global_position, point, PhysicsLayers.WORLD
	)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()
