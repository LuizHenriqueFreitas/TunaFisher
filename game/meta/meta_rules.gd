class_name MetaRules
extends RefCounted
## Pure rules of the meta progress: points earned in a run and the upgrades' cost.

const POINTS_PER_NIGHT: int = 10
const POINTS_PER_FISH: int = 1


## Points paid at the end of a run: per completed night and per delivered fish.
static func run_points(nights_completed: int, fish_delivered: int) -> int:
	return maxi(nights_completed, 0) * POINTS_PER_NIGHT + maxi(fish_delivered, 0) * POINTS_PER_FISH


## Cost of the next level: the base cost times the level being bought (20, 40, 60...).
static func upgrade_cost(base_cost: int, current_level: int) -> int:
	return base_cost * (current_level + 1)


## The next level can be bought: the upgrade is not at the maximum and the points cover the cost.
static func can_buy(points: int, current_level: int, max_level: int, cost: int) -> bool:
	return current_level < max_level and points >= cost
