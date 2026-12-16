class_name ItemData
extends Resource
## Something the player carries with both hands: a fish, a fuel can, a spare bulb.
## New items come in as new .tres files.

@export var id: StringName
@export var display_name: String
## Mesh shown in the player's hands and on the deck when the item is dropped.
@export var held_mesh: Mesh
