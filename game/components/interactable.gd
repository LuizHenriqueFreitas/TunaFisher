class_name Interactable
extends Area3D
## Something the player interacts with by aiming and pressing E. Each object extends this class and
## decides, from the player's hands, whether there is an action available and what it does.
## It sits on the interactable layer, where the interaction crosshair (Interactor) looks.


## Text of the action available now, or empty when there is no action with these hands.
func get_prompt(_hands: Hands) -> String:
	return ""


## Seconds holding the key until the action happens. 0 is instant.
func get_hold_seconds(_hands: Hands) -> float:
	return 0.0


## Runs the action. The Interactor only calls it when [method get_prompt] is not empty.
func interact(_hands: Hands) -> void:
	pass


## Called when the interaction crosshair stops pointing at this object.
func focus_exited() -> void:
	pass
