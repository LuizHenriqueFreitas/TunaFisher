class_name BatteryBox
extends Interactable
## A battery box on the cabin table, with infinite stock. Holding E with free hands, the player
## replaces the flashlight's batteries and the battery comes back full. It is the only way to
## recharge.

@export var swap_seconds: float = 1.0


## Interaction hint: replace the batteries. Empty if there is no flashlight, if it is already full
## or if the hands cannot take an item.
func get_prompt(hands: Hands) -> String:
	if not _can_swap(hands):
		return ""
	return "Replace batteries"


## Time, in seconds, the player holds E to replace the batteries.
func get_hold_seconds(_hands: Hands) -> float:
	return swap_seconds


## Fully recharges the flashlight's battery, if there is a flashlight with charge missing and the
## hands can take an item. Otherwise, does nothing.
func interact(hands: Hands) -> void:
	if _can_swap(hands):
		hands.flashlight.recharge()


## There is a flashlight with the battery not full and the hands can take an item (tool mode,
## without the rod with the line in the water).
func _can_swap(hands: Hands) -> bool:
	return (
		hands.flashlight != null
		and not hands.flashlight.battery.is_full()
		and hands.state.can_take_item()
	)
