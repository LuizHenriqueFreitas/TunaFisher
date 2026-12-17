class_name SkillCheck
extends RefCounted
## A wheel QTE (pure rules): a marker goes around once and the player clicks when it is over the
## hit zone. Outside the zone or without clicking by the end of the turn, it is a miss.
## Positions are in turns: 0 is the top of the wheel and the marker turns clockwise up to 1.

enum State { RUNNING, HIT, MISSED }

## Where the zone can start, in turns: never in the first 30% (reaction time) nor right at the
## end of the turn.
const MIN_ZONE_START: float = 0.3
const END_MARGIN: float = 0.05
## Limits of the zone's size, in turns.
const MIN_ZONE_SIZE: float = 0.02
const MAX_ZONE_SIZE: float = 0.6

var state: State = State.RUNNING
## The marker's position, from 0 to 1.
var marker: float = 0.0
var zone_start: float
var zone_size: float
## Turns per second.
var speed: float

var _travelled: float = 0.0


## Creates the wheel with the zone drawn. [param marker_speed] is in turns per second and
## [param size_in_turns] the size of the hit zone, in turns.
func _init(rng: RandomNumberGenerator, marker_speed: float, size_in_turns: float) -> void:
	speed = marker_speed
	zone_size = clampf(size_in_turns, MIN_ZONE_SIZE, MAX_ZONE_SIZE)
	zone_start = rng.randf_range(MIN_ZONE_START, 1.0 - END_MARGIN - zone_size)


## Says whether the marker is over the hit zone, edges included.
func is_marker_in_zone() -> bool:
	return marker >= zone_start and marker <= zone_start + zone_size


## Turns the marker. On completing the turn without a click, it is a miss.
func update(delta: float) -> void:
	if state != State.RUNNING:
		return
	_travelled += speed * delta
	marker = minf(_travelled, 1.0)
	if _travelled >= 1.0:
		state = State.MISSED


## The player's click: hits if the marker is in the zone, otherwise misses. After the end, does
## nothing.
func press() -> void:
	if state != State.RUNNING:
		return
	state = State.HIT if is_marker_in_zone() else State.MISSED
