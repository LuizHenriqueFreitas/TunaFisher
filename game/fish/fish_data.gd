class_name FishData
extends ItemData
## A fish species. New species come in as new .tres files, without changing code.

@export_group("Fishing")
## Interval, in seconds, between the cast and the bite.
@export var bite_delay_min: float = 2.0
@export var bite_delay_max: float = 5.0
## The fish's level, from 1: more QTEs in the reel, a faster marker and a smaller hit zone.
@export var level: int = 1
