class_name Hands
extends Node3D
## Coordinates the player's hands: switches the right hand's tool (1 rod, 2 revolver), opens and
## closes the journal, carries and drops items. The rod and the revolver check [member state] before
## acting.

signal changed
signal item_dropped(item: ItemData, amount: int, at: Vector3)

@export var journal: Journal
## The left hand's flashlight. The Hands do not use it: it stays here so objects the player
## interacts with, like the battery box, can reach it.
@export var flashlight: Flashlight
## Distance ahead of the player at which the dropped item lands, in meters.
@export var drop_distance: float = 0.7
## How many meters below the hands to look for the deck.
@export var drop_probe_depth: float = 3.0

var state: HandsState = HandsState.new()

@onready var _carried_item_model: MeshInstance3D = $CarriedItemModel


## Warns if the Journal is missing and syncs the journal and the carried item with the state.
func _ready() -> void:
	if journal == null:
		push_warning("Hands without a Journal: Tab does not open the journal.")
	state.changed.connect(_on_state_changed)
	_on_state_changed()


## Tab opens or closes the journal (opening only without an item and without the line in the water);
## 1 and 2 switch the tool; the drop key releases the carried item.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_journal"):
		state.toggle_journal()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"equip_rod"):
		state.select_tool(HandsState.Tool.ROD)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"equip_revolver"):
		state.select_tool(HandsState.Tool.REVOLVER)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"drop_item") and state.is_carrying():
		_drop_carried_item()
		get_viewport().set_input_as_handled()


## Starts carrying an item. Returns false when the hands are not free.
func carry_item(item: ItemData, amount: int = 1) -> bool:
	return state.start_carrying(item, amount)


## Empties the hands and announces through the item_dropped signal where the item lands.
func _drop_carried_item() -> void:
	var item: ItemData = state.carried_item
	var amount: int = state.carried_amount
	state.stop_carrying()
	item_dropped.emit(item, amount, _drop_point())


## Returns where the item lands: the deck ahead or, beyond the railing, at the feet.
func _drop_point() -> Vector3:
	var forward: Vector3 = -global_basis.z
	forward.y = 0.0
	if forward.length() > 0.1:
		var ahead: Vector3 = global_position + forward.normalized() * drop_distance
		var deck_ahead: Variant = _deck_below(ahead)
		if deck_ahead != null:
			return deck_ahead
	var deck_below: Variant = _deck_below(global_position)
	return deck_below if deck_below != null else global_position


## Returns the deck's point right below from, or null if there is no deck within
## drop_probe_depth.
func _deck_below(from: Vector3) -> Variant:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		from, from + Vector3.DOWN * drop_probe_depth, PhysicsLayers.WORLD
	)
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return null
	return hit["position"]


## Opens or closes the journal, shows or hides the carried item and relays the changed signal.
func _on_state_changed() -> void:
	if journal != null:
		if state.mode == HandsState.Mode.JOURNAL:
			journal.open()
		else:
			journal.close()
	_carried_item_model.mesh = state.carried_item.held_mesh if state.is_carrying() else null
	_carried_item_model.visible = state.is_carrying()
	changed.emit()
