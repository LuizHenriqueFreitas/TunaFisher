class_name UpgradeData
extends Resource
## A permanent upgrade, bought with points between runs. Each level adds a percentage to the
## attribute, like the cards.

@export var id: StringName
@export var display_name: String
@export var stat: StatModifier.Stat = StatModifier.Stat.MAX_HEALTH
@export var percent_per_level: float = 10.0
@export var max_level: int = 5
## Cost of the first level; each following level costs more (MetaRules.upgrade_cost).
@export var base_cost: int = 20
