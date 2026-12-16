class_name FishingLine
extends Node3D
## Visible fishing line: a simulated rope (RopeSimulation) between the rod's tip and the hook, drawn
## as a polyline. It only shows with the hook off the rod. It decides nothing about the physics: the
## line's limit belongs to FishingHook.

## Line slack in flight and in the water: the length is the distance × this value, at most the
## length of the hook's line.
const SLACK: float = 1.02

@export var hook: FishingHook
## The rod's tip, where the line is tied.
@export var line_anchor: Node3D
@export var point_count: int = 20
## Acceleration of gravity on the line, in m/s².
@export var gravity: float = 6.0
## Fraction of the velocity the line loses per second.
@export var damping: float = 2.0
@export var color: Color = Color(0.85, 0.85, 0.8)

var _rope: RopeSimulation
var _mesh: ImmediateMesh = ImmediateMesh.new()


## Stays detached from the parent (the camera), at the world's origin, and builds the polyline's
## mesh, hidden.
func _ready() -> void:
	top_level = true
	# top_level keeps the camera's global pose at spawn. The rope's points are already in the world:
	# without resetting the pose, the line was drawn shifted and rotated, far from the rod's tip.
	global_transform = Transform3D.IDENTITY
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = _mesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# A long, thin line: without a margin, visibility culling would hide it at the screen's edges.
	instance.extra_cull_margin = 100.0
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	instance.material_override = material
	add_child(instance)
	hide()


## With the hook out, advances the rope and redraws it; with it stowed, hides and forgets the rope.
func _physics_process(delta: float) -> void:
	if not hook.is_deployed():
		_rope = null
		hide()
		return
	var start: Vector3 = line_anchor.global_position
	var end: Vector3 = hook.global_position
	var length: float = maxf(minf(hook.line_length, start.distance_to(end) * SLACK), 0.1)
	if _rope == null:
		_rope = RopeSimulation.new(point_count, start, end, length)
		show()
	_rope.set_length(length)
	_rope.step(delta, start, end, Vector3.DOWN * gravity, damping, 24, hook.surface_y)
	_redraw()


## Rebuilds the polyline with the rope's current points.
func _redraw() -> void:
	_mesh.clear_surfaces()
	_mesh.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	for point: Vector3 in _rope.points:
		_mesh.surface_add_vertex(point)
	_mesh.surface_end()
