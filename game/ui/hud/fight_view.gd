class_name FightView
extends Control
## Draws the fish's reel: the QTE wheel with the hit zone and the marker, and above it one dot
## per QTE (green hit, red miss, gray still to come). It only reads the model; the rules live in
## FishingFight and SkillCheck.

const RING_COLOR: Color = Color(0.08, 0.12, 0.16, 0.85)
const ZONE_COLOR: Color = Color(0.95, 0.85, 0.3, 1.0)
const MARKER_COLOR: Color = Color(1.0, 1.0, 1.0, 1.0)
const PIP_PENDING_COLOR: Color = Color(0.45, 0.45, 0.45, 0.8)
const PIP_HIT_COLOR: Color = Color(0.3, 0.85, 0.4, 1.0)
const PIP_MISS_COLOR: Color = Color(0.9, 0.25, 0.2, 1.0)
## Measurements in pixels.
const RING_WIDTH: float = 10.0
const MARKER_WIDTH: float = 3.0
const MARKER_OVERSHOOT: float = 6.0
const ZONE_SEGMENTS: int = 24
const PIP_SIZE: float = 10.0
const PIP_GAP: float = 6.0

var _fight: FishingFight


## Redraws while there is a reel to show.
func _process(_delta: float) -> void:
	if _fight != null:
		queue_redraw()


## Starts drawing the reel and shows itself.
func show_fight(fight: FishingFight) -> void:
	_fight = fight
	show()


## Lets go of the reel and hides itself.
func hide_fight() -> void:
	_fight = null
	hide()


## Draws the reel's dots and, with a QTE in progress, the wheel.
func _draw() -> void:
	if _fight == null:
		return
	_draw_pips()
	var check: SkillCheck = _fight.current_check
	if check == null:
		return
	var radius: float = minf(size.x, size.y) / 2.0 - RING_WIDTH
	var center: Vector2 = Vector2(size.x / 2.0, size.y - radius - RING_WIDTH)
	draw_arc(center, radius, 0.0, TAU, 64, RING_COLOR, RING_WIDTH)
	draw_arc(
		center,
		radius,
		_angle_of(check.zone_start),
		_angle_of(check.zone_start + check.zone_size),
		ZONE_SEGMENTS,
		ZONE_COLOR,
		RING_WIDTH
	)
	var direction: Vector2 = Vector2.from_angle(_angle_of(check.marker))
	draw_line(
		center + direction * (radius - RING_WIDTH),
		center + direction * (radius + MARKER_OVERSHOOT),
		MARKER_COLOR,
		MARKER_WIDTH
	)


## Draws a row of dots centered at the top, one per QTE of the reel.
func _draw_pips() -> void:
	var row_width: float = _fight.total * PIP_SIZE + (_fight.total - 1) * PIP_GAP
	var left: float = (size.x - row_width) / 2.0
	for index: int in _fight.total:
		var color: Color = PIP_PENDING_COLOR
		if index < _fight.history.size():
			color = PIP_HIT_COLOR if _fight.history[index] else PIP_MISS_COLOR
		draw_rect(Rect2(left + index * (PIP_SIZE + PIP_GAP), 0.0, PIP_SIZE, PIP_SIZE), color)


## Screen angle of a position in turns: 0 is the top and it grows clockwise.
func _angle_of(turns: float) -> float:
	return -PI / 2.0 + turns * TAU
