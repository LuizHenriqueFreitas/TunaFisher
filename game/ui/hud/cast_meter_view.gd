class_name CastMeterView
extends Control
## Draws the cast's power meter: a vertical track that fills from bottom to top.
## It only reads the CastMeter; the rules live there.

const TRACK_COLOR: Color = Color(0.08, 0.12, 0.16, 0.85)
const LOW_COLOR: Color = Color(0.3, 0.85, 0.4, 0.9)
const HIGH_COLOR: Color = Color(0.95, 0.3, 0.2, 0.9)
const MARKER_COLOR: Color = Color(1.0, 1.0, 1.0, 1.0)
## Measurements in pixels.
const MARKER_HEIGHT: float = 4.0

var _meter: CastMeter


## Redraws while there is a meter to show.
func _process(_delta: float) -> void:
	if _meter != null:
		queue_redraw()


## Starts drawing the meter and shows itself.
func show_meter(meter: CastMeter) -> void:
	_meter = meter
	show()


## Lets go of the meter and hides itself.
func hide_meter() -> void:
	_meter = null
	hide()


## Draws the track, the fill (green at the bottom, red at the top) and the mark at the current
## value.
func _draw() -> void:
	if _meter == null:
		return
	draw_rect(Rect2(Vector2.ZERO, size), TRACK_COLOR)
	var filled: float = _meter.value * size.y
	draw_rect(Rect2(0.0, size.y - filled, size.x, filled), LOW_COLOR.lerp(HIGH_COLOR, _meter.value))
	draw_rect(
		Rect2(0.0, size.y - filled - MARKER_HEIGHT / 2.0, size.x, MARKER_HEIGHT), MARKER_COLOR
	)
