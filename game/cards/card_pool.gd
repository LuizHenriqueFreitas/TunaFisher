class_name CardPool
extends Resource
## The cards each run starts with and the rarity chances of each card in the selection.

@export var cards: Array[CardData] = []
@export var common_chance: float = 0.6
@export var rare_chance: float = 0.3
## Cards per selection.
@export var selection_size: int = 3
