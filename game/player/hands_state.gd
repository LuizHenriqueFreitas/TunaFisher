class_name HandsState
extends RefCounted
## What the player's hands are doing, one thing at a time: the right hand's tool
## (rod or revolver), the journal open or an item carried with both hands (fish, fuel can,
## bulb).

signal changed

enum Mode { TOOL, JOURNAL, CARRYING }
enum Tool { ROD, REVOLVER }

var mode: Mode = Mode.TOOL
## The right hand's tool, used in the TOOL mode.
var tool: Tool = Tool.ROD
## The tool is in use (line in the water): nothing else can occupy the hands until it stops.
var tool_busy: bool = false
var carried_item: ItemData
var carried_amount: int = 0


## The right hand's tool can be used: the hands are in the TOOL mode.
func can_use_tool() -> bool:
	return mode == Mode.TOOL


## The requested tool is the one in hand and can be used.
func is_tool_ready(which: Tool) -> bool:
	return mode == Mode.TOOL and tool == which


## Switches the right hand's tool, only with the hands in the TOOL mode. The tool that was in
## use (line in the water) hears changed and cancels itself.
func select_tool(which: Tool) -> bool:
	if mode != Mode.TOOL or tool == which:
		return false
	tool = which
	changed.emit()
	return true


## Picking something up with both hands requires the hands in the TOOL mode and the tool idle.
func can_take_item() -> bool:
	return mode == Mode.TOOL and not tool_busy


## The hands are carrying an item.
func is_carrying() -> bool:
	return mode == Mode.CARRYING


## The hands are carrying exactly this item.
func is_carrying_item(item: ItemData) -> bool:
	return is_carrying() and item != null and carried_item == item


## Opens or closes the journal. Returns false when the hands are busy.
func toggle_journal() -> bool:
	if mode == Mode.JOURNAL:
		_set_mode(Mode.TOOL)
		return true
	if mode == Mode.TOOL and not tool_busy:
		_set_mode(Mode.JOURNAL)
		return true
	return false


## Starts carrying an item. Returns false when the hands are not free.
func start_carrying(item: ItemData, amount: int) -> bool:
	if not can_take_item() or item == null or amount <= 0:
		return false
	carried_item = item
	carried_amount = amount
	_set_mode(Mode.CARRYING)
	return true


## Empties the hands. The caller reads [member carried_item] and [member carried_amount] first.
func stop_carrying() -> void:
	if mode != Mode.CARRYING:
		return
	carried_item = null
	carried_amount = 0
	_set_mode(Mode.TOOL)


## Changes the hands' mode and announces it through the changed signal.
func _set_mode(new_mode: Mode) -> void:
	mode = new_mode
	changed.emit()
