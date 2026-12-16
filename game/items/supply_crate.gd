class_name SupplyCrate
extends Interactable
## A crate with an infinite stock of an item (fuel cans, spare bulbs). With free hands,
## E takes one. A sample of the item sits on top of the crate to show what it holds.

@export var item: ItemData
## Height of the crate's top, where the item's sample rests.
@export var lid_height: float = 0.5

@onready var _display: MeshInstance3D = $Display
@onready var _label: Label3D = $Label


## Shows the name and a sample of the item on top of the crate. Without an item, warns in the
## console and leaves the crate empty.
func _ready() -> void:
	if item == null:
		push_warning("SupplyCrate without an item: the crate stays empty.")
		return
	_label.text = item.display_name.to_upper()
	_display.mesh = item.held_mesh
	if item.held_mesh != null:
		_display.position.y = lid_height - item.held_mesh.get_aabb().position.y


## Interaction hint: take an item from the crate. Empty without an item or without free hands.
func get_prompt(hands: Hands) -> String:
	if item == null or not hands.state.can_take_item():
		return ""
	return "Take %s" % item.display_name


## Puts a sample of the item in the hands. The stock never runs out.
func interact(hands: Hands) -> void:
	hands.carry_item(item)
