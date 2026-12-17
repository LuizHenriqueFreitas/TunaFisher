class_name OrderRules
extends RefCounted
## Pure rules of each night's fish order.

## Provisional values: the difficulty curve (M7) should take over the growth per night.
const BASE_FISH_COUNT: int = 3
const FISH_PER_NIGHT: int = 1


## How many fish the order requires: 3 on the first night and 1 more on each following night.
static func fish_count(night_number: int) -> int:
	return BASE_FISH_COUNT + maxi(night_number - 1, 0) * FISH_PER_NIGHT


## Draws the species of each fish of the order among the available species.
## Returns how many fish of each species were ordered; species not drawn are left out.
static func generate(
	night_number: int, species: Array[FishData], rng: RandomNumberGenerator
) -> Dictionary[FishData, int]:
	var order: Dictionary[FishData, int] = {}
	if species.is_empty():
		return order
	for _fish: int in fish_count(night_number):
		var picked: FishData = species[rng.randi_range(0, species.size() - 1)]
		var current: int = order.get(picked, 0)
		order[picked] = current + 1
	return order
