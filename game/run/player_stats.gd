class_name PlayerStats
extends RefCounted
## The run's bonuses on the attributes of the player and the boat, summed per attribute: the
## equipped cards and the permanent upgrades.

var _percents: Dictionary[StatModifier.Stat, float] = {}


## Creates a PlayerStats with only the cards' bonuses, without permanent upgrades.
static func from_cards(cards: Array[CardData]) -> PlayerStats:
	return from_sources(cards, {})


## Sums the cards and the permanent upgrades per attribute: +20% from a card and +10% from an
## upgrade give +30%.
static func from_sources(
	cards: Array[CardData], upgrade_percents: Dictionary[StatModifier.Stat, float]
) -> PlayerStats:
	var stats: PlayerStats = PlayerStats.new()
	for stat: StatModifier.Stat in StatModifier.Stat.values():
		stats._percents[stat] = (
			CardRules.total_percent(cards, stat) + upgrade_percents.get(stat, 0.0)
		)
	return stats


## The attribute's total bonus, as a percentage; zero if the attribute has no bonus.
func percent(stat: StatModifier.Stat) -> float:
	return _percents.get(stat, 0.0)


## Base value with the bonus: +20% over 100 gives 120, -50% over 4 s gives 2 s. It is never
## negative.
func apply(stat: StatModifier.Stat, base: float) -> float:
	return maxf(base * (1.0 + percent(stat) / 100.0), 0.0)


## Bonus read as a chance from 0 to 1 (50% gives 0.5).
func chance(stat: StatModifier.Stat) -> float:
	return clampf(percent(stat) / 100.0, 0.0, 1.0)
