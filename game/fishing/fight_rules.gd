class_name FightRules
extends RefCounted
## Pure rules of the reel's difficulty: from the fish's level and the fishing power to the number of
## QTEs, the marker's speed, the zone's size and the wait between one QTE and the next.

## QTEs of a level 1 fish; each extra level adds one.
const BASE_QTE_COUNT: int = 2
## Hit zone, in turns, at level 1 (before the fishing power) and how much it shrinks per level.
const BASE_ZONE_SIZE: float = 0.2
const ZONE_SHRINK_PER_LEVEL: float = 0.025
const MIN_BASE_ZONE_SIZE: float = 0.08
## The marker's speed, in turns per second, at level 1 and how much it grows per level.
const BASE_MARKER_SPEED: float = 0.7
const MARKER_SPEED_PER_LEVEL: float = 0.12
## Wait between QTEs, in seconds: the minimum is fixed, the maximum drops per level down to a floor.
const MIN_WAIT_SECONDS: float = 1.2
const BASE_MAX_WAIT_SECONDS: float = 3.5
const MAX_WAIT_DROP_PER_LEVEL: float = 0.25
const MAX_WAIT_FLOOR_SECONDS: float = 2.0


## How many QTEs a fish of the level asks for.
static func qte_count(level: int) -> int:
	return BASE_QTE_COUNT + maxi(level, 1)


## Size of the hit zone, in turns: shrinks with the level and grows with the fishing power.
static func zone_size(level: int, fishing_power: float) -> float:
	var base: float = clampf(
		BASE_ZONE_SIZE - ZONE_SHRINK_PER_LEVEL * (maxi(level, 1) - 1),
		MIN_BASE_ZONE_SIZE,
		BASE_ZONE_SIZE
	)
	return clampf(
		base * maxf(fishing_power, 0.0), SkillCheck.MIN_ZONE_SIZE, SkillCheck.MAX_ZONE_SIZE
	)


## The marker's speed, in turns per second.
static func marker_speed(level: int) -> float:
	return BASE_MARKER_SPEED + MARKER_SPEED_PER_LEVEL * (maxi(level, 1) - 1)


## Interval, in seconds, from which the wait until the next QTE is drawn: x is the minimum, y the
## maximum.
static func wait_range(level: int) -> Vector2:
	var max_wait: float = maxf(
		BASE_MAX_WAIT_SECONDS - MAX_WAIT_DROP_PER_LEVEL * (maxi(level, 1) - 1),
		MAX_WAIT_FLOOR_SECONDS
	)
	return Vector2(MIN_WAIT_SECONDS, max_wait)
