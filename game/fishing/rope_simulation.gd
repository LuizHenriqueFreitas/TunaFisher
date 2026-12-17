class_name RopeSimulation
extends RefCounted
## Verlet rope (pure rules): a row of points pinned at both ends. With slack, it falls in a curve
## under gravity; taut, it stays straight. It only measures and draws the line; HookRules is what
## limits the hook.

## The rope's points, from the rod (0) to the hook (last).
var points: PackedVector3Array = PackedVector3Array()

var _previous: PackedVector3Array = PackedVector3Array()
var _segment_length: float = 0.0


## Creates the rope with [param point_count] points (at least 2), stretched from [param start] to
## [param end], with the total length [param total_length].
func _init(point_count: int, start: Vector3, end: Vector3, total_length: float) -> void:
	var count: int = maxi(point_count, 2)
	points.resize(count)
	for index: int in count:
		points[index] = start.lerp(end, float(index) / float(count - 1))
	_previous = points.duplicate()
	set_length(total_length)


## Changes the rope's total length. Shorter than before, it reels in; longer, it lets out.
func set_length(total_length: float) -> void:
	_segment_length = maxf(total_length, 0.0) / float(points.size() - 1)


## The rope's total length.
func length() -> float:
	return _segment_length * float(points.size() - 1)


## Sum of the rope's segments as it is now.
func polyline_length() -> float:
	var total: float = 0.0
	for index: int in range(1, points.size()):
		total += points[index - 1].distance_to(points[index])
	return total


## Advances the rope: pins the ends at [param start] and [param end], lets the middle points fall
## with [param gravity] and restores the segments' lengths [param iterations] times.
## [param damping] is the fraction of the velocity lost per second. The middle points do not go
## below [param floor_height]: the line rests on the sea's surface instead of sinking into it.
func step(
	delta: float,
	start: Vector3,
	end: Vector3,
	gravity: Vector3,
	damping: float = 1.0,
	iterations: int = 24,
	floor_height: float = -INF,
) -> void:
	if delta <= 0.0:
		return
	var keep: float = clampf(1.0 - damping * delta, 0.0, 1.0)
	for index: int in range(1, points.size() - 1):
		var current: Vector3 = points[index]
		points[index] = current + (current - _previous[index]) * keep + gravity * delta * delta
		_previous[index] = current
	points[0] = start
	points[points.size() - 1] = end
	_previous[0] = start
	_previous[points.size() - 1] = end
	for _pass: int in iterations:
		_relax_segments()
		_lift_above(floor_height)


## Brings each pair of points closer to the rest length; the pinned ends do not move.
func _relax_segments() -> void:
	var last: int = points.size() - 1
	for index: int in last:
		var offset: Vector3 = points[index + 1] - points[index]
		var distance: float = offset.length()
		if distance <= 0.0001:
			continue
		var correction: Vector3 = offset * ((distance - _segment_length) / distance)
		var first_free: bool = index > 0
		var second_free: bool = index + 1 < last
		if first_free and second_free:
			points[index] += correction * 0.5
			points[index + 1] -= correction * 0.5
		elif first_free:
			points[index] += correction
		elif second_free:
			points[index + 1] -= correction


## Raises to [param floor_height] the middle points that ended up below it.
func _lift_above(floor_height: float) -> void:
	for index: int in range(1, points.size() - 1):
		if points[index].y < floor_height:
			points[index].y = floor_height
