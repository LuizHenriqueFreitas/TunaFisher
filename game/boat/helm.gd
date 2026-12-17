class_name Helm
extends Interactable
## The cabin's helm (wheel). With the night's order complete, holding E on it takes the boat back to
## port, and the night ends before dawn.

## The player asked to return to port with the order complete.
signal steered

## Seconds holding E until the boat leaves, so the night does not end with an accidental tap.
@export var hold_seconds: float = 1.5

## The night's order. The Night sets it at its start; without an order, the helm has no action.
var order: NightOrder


## Interaction hint: return to port, only with the order complete; empty before that.
func get_prompt(_hands: Hands) -> String:
	if order == null or not order.is_complete():
		return ""
	return "Head back to port"


## Time holding E until the return to port.
func get_hold_seconds(_hands: Hands) -> float:
	return hold_seconds


## Emits steered, if the order is complete.
func interact(hands: Hands) -> void:
	if get_prompt(hands).is_empty():
		return
	steered.emit()
