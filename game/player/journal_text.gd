class_name JournalText
extends RefCounted
## Builds the journal's text: the current night and the order's progress. It does not show the time,
## which is only on the cabin's clock.


## One line per species, in alphabetical order, in the format "Name delivered/ordered".
static func compose(night_number: int, order: NightOrder) -> String:
	var lines: PackedStringArray = ["NIGHT %d" % night_number, "ORDER"]
	var species: Array[FishData] = order.species()
	species.sort_custom(_by_display_name)
	for fish: FishData in species:
		lines.append(
			(
				"%s %d/%d"
				% [fish.display_name, order.delivered_count(fish), order.required_count(fish)]
			)
		)
	return "\n".join(lines)


## Compares two species by name: true when first comes before second, in alphabetical order.
static func _by_display_name(first: FishData, second: FishData) -> bool:
	return first.display_name < second.display_name
