class_name NightTimeRules
extends RefCounted
## Pure rules of the night's time: progress, game time and the clock's hands.

## The night goes from 23:00 to 06:00.
const START_MINUTES: int = 23 * 60
const LENGTH_MINUTES: int = 7 * 60
const MINUTES_PER_DAY: int = 24 * 60
const MINUTES_PER_HALF_DAY: int = 12 * 60
const MINUTES_PER_HOUR: int = 60


## Fraction of the night already passed, from 0 (23:00) to 1 (06:00). A non-positive duration is
## already dawn.
static func progress(elapsed_seconds: float, duration_seconds: float) -> float:
	if duration_seconds <= 0.0:
		return 1.0
	return clampf(elapsed_seconds / duration_seconds, 0.0, 1.0)


## Game time in minutes since midnight, from 0 to 1439.
static func clock_minutes(night_progress: float) -> float:
	return fposmod(START_MINUTES + night_progress * LENGTH_MINUTES, MINUTES_PER_DAY)


## The hands' angles in radians, clockwise from 12.
## x = hour hand, y = minute hand.
static func hand_angles(minutes: float) -> Vector2:
	var hour_turn: float = fposmod(minutes, MINUTES_PER_HALF_DAY) / MINUTES_PER_HALF_DAY
	var minute_turn: float = fposmod(minutes, MINUTES_PER_HOUR) / MINUTES_PER_HOUR
	return Vector2(hour_turn * TAU, minute_turn * TAU)
