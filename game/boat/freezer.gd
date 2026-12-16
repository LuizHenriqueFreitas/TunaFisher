class_name Freezer
extends Interactable
## The cabin's freezer. A fish only counts toward the order after it is stored here.

signal fish_stored(fish: FishData, amount: int)


## Interaction hint: store the carried fish. Empty if the hands are not carrying a fish.
func get_prompt(hands: Hands) -> String:
	var fish: FishData = hands.state.carried_item as FishData
	if not hands.state.is_carrying() or fish == null:
		return ""
	return "Store %s" % fish.display_name


## Stores the carried fish, with the quantity, and emits fish_stored.
func interact(hands: Hands) -> void:
	var fish: FishData = hands.state.carried_item as FishData
	if not hands.state.is_carrying() or fish == null:
		return
	var amount: int = hands.state.carried_amount
	hands.state.stop_carrying()
	fish_stored.emit(fish, amount)
