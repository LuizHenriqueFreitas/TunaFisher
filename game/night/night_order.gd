class_name NightOrder
extends RefCounted
## A night's order: how many fish of each species were ordered and how many have already been
## stored in the freezer.

signal changed

var _required: Dictionary[FishData, int] = {}
var _delivered: Dictionary[FishData, int] = {}


## Creates the order with the required quantities of each species.
func _init(required: Dictionary[FishData, int]) -> void:
	_required.assign(required)


## Species that are part of the order.
func species() -> Array[FishData]:
	var result: Array[FishData] = []
	result.assign(_required.keys())
	return result


## How many fish of the species the order requires.
func required_count(fish: FishData) -> int:
	return _required.get(fish, 0)


## How many fish of the species have already been stored.
func delivered_count(fish: FishData) -> int:
	return _delivered.get(fish, 0)


## Records fish stored in the freezer. Extra fish or fish of a species outside the order are also
## recorded, but do not reduce what is missing.
func deliver(fish: FishData, amount: int = 1) -> void:
	if amount <= 0:
		return
	_delivered[fish] = delivered_count(fish) + amount
	changed.emit()


## Total fish stored in the freezer, of any species (they count toward the run's points).
func delivered_total() -> int:
	var total: int = 0
	for fish: FishData in _delivered:
		total += _delivered[fish]
	return total


## Total fish still missing, summing all the order's species.
func missing_total() -> int:
	var missing: int = 0
	for fish: FishData in _required:
		missing += maxi(required_count(fish) - delivered_count(fish), 0)
	return missing


## No fish of the order is missing.
func is_complete() -> bool:
	return missing_total() == 0
