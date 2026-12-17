class_name CardRules
extends RefCounted
## Pure rules of the cards: the rarity draw, the building of the selection and the sum of the
## bonuses.


## Rarity of one card of the selection, drawn separately from the others. [param roll] goes from 0
## to 1; whatever goes past common and rare is legendary.
static func roll_rarity(roll: float, common_chance: float, rare_chance: float) -> CardData.Rarity:
	if roll < common_chance:
		return CardData.Rarity.COMMON
	if roll < common_chance + rare_chance:
		return CardData.Rarity.RARE
	return CardData.Rarity.LEGENDARY


## Rarities to try, in order, starting with the drawn one: then the ones below and, last, the ones
## above.
static func fallback_order(rarity: CardData.Rarity) -> Array[CardData.Rarity]:
	match rarity:
		CardData.Rarity.LEGENDARY:
			return [CardData.Rarity.LEGENDARY, CardData.Rarity.RARE, CardData.Rarity.COMMON]
		CardData.Rarity.RARE:
			return [CardData.Rarity.RARE, CardData.Rarity.COMMON, CardData.Rarity.LEGENDARY]
	return [CardData.Rarity.COMMON, CardData.Rarity.RARE, CardData.Rarity.LEGENDARY]


## Builds a selection of up to [param size] cards from the pool, without repeating a card. With
## fewer cards in the pool, the selection gets smaller; with the pool empty, it is empty.
static func draw_selection(
	pool: Array[CardData],
	size: int,
	common_chance: float,
	rare_chance: float,
	rng: RandomNumberGenerator
) -> Array[CardData]:
	var selection: Array[CardData] = []
	var available: Array[CardData] = pool.duplicate()
	for slot: int in size:
		if available.is_empty():
			break
		var rarity: CardData.Rarity = roll_rarity(rng.randf(), common_chance, rare_chance)
		for candidate_rarity: CardData.Rarity in fallback_order(rarity):
			var options: Array[CardData] = _of_rarity(available, candidate_rarity)
			if not options.is_empty():
				var card: CardData = options[rng.randi_range(0, options.size() - 1)]
				selection.append(card)
				available.erase(card)
				break
	return selection


## Sum of the cards' percentages for an attribute.
static func total_percent(cards: Array[CardData], stat: StatModifier.Stat) -> float:
	var total: float = 0.0
	for card: CardData in cards:
		for modifier: StatModifier in card.modifiers:
			if modifier.stat == stat:
				total += modifier.percent
	return total


## Returns the cards of [param cards] with the rarity [param rarity].
static func _of_rarity(cards: Array[CardData], rarity: CardData.Rarity) -> Array[CardData]:
	var matching: Array[CardData] = []
	for card: CardData in cards:
		if card.rarity == rarity:
			matching.append(card)
	return matching
