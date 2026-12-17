class_name CardData
extends Resource
## A boost card. New cards come in as new .tres files, without changing code.

enum Rarity { COMMON, RARE, LEGENDARY }

@export var id: StringName
@export var display_name: String
## Text of the effect shown in the selection.
@export_multiline var description: String
@export var rarity: Rarity = Rarity.COMMON
@export var modifiers: Array[StatModifier] = []
