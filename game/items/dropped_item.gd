class_name DroppedItem
extends Interactable
## An item dropped on the deck. It can be picked up again with free hands.

## Set by whoever creates the item, before it enters the tree.
var item: ItemData
var amount: int = 1

@onready var _mesh: MeshInstance3D = $Mesh


## Shows the item's mesh resting on the floor.
func _ready() -> void:
	if item != null and item.held_mesh != null:
		_mesh.mesh = item.held_mesh
		# Meshes centered on the origin would sink into the deck: rests the base on the floor.
		_mesh.position.y = -item.held_mesh.get_aabb().position.y


## Interaction hint: pick up the item. Empty without an item or without free hands.
func get_prompt(hands: Hands) -> String:
	if item == null or not hands.state.can_take_item():
		return ""
	return "Pick up %s" % item.display_name


## Passes the item to the hands and leaves the deck if the pickup worked.
func interact(hands: Hands) -> void:
	if hands.carry_item(item, amount):
		queue_free()
