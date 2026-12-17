class_name StatModifier
extends Resource
## A percentage bonus on an attribute of the player or the boat. Bonuses on the same attribute
## add up: +20% and +10% give +30%. Times use negative percentages (-50% is half the time).

enum Stat {
	MAX_HEALTH,
	FISHING_POWER,
	WEAPON_DAMAGE,
	BATTERY_CAPACITY,
	AMMO_CAPACITY,
	MOVE_SPEED,
	DOUBLE_FISH_CHANCE,
	MAINTENANCE_TIME,
	RELOAD_TIME,
	FIRE_RATE,
}

@export var stat: Stat = Stat.MAX_HEALTH
@export var percent: float = 0.0
