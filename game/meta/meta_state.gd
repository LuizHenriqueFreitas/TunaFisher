class_name MetaState
extends RefCounted
## What survives between runs: points and upgrade levels. Saves and loads a ConfigFile; a missing
## file, one from another version or an invalid one starts from zero, without crashing the game.

signal changed

const SAVE_VERSION: int = 1
const META_SECTION: String = "meta"
const LEVELS_SECTION: String = "levels"

var points: int = 0

var _levels: Dictionary[StringName, int] = {}


## Reads the save at the given path. A missing file, one from another version or an invalid one
## returns a zeroed state.
static func load_from(path: String) -> MetaState:
	var meta: MetaState = MetaState.new()
	var config: ConfigFile = ConfigFile.new()
	if config.load(path) != OK:
		return meta
	if int(config.get_value(META_SECTION, "version", 0)) != SAVE_VERSION:
		return meta
	meta.points = maxi(int(config.get_value(META_SECTION, "points", 0)), 0)
	if config.has_section(LEVELS_SECTION):
		for key: String in config.get_section_keys(LEVELS_SECTION):
			meta._levels[StringName(key)] = maxi(int(config.get_value(LEVELS_SECTION, key, 0)), 0)
	return meta


## Writes points and levels to the path and returns the ConfigFile's error code.
func save(path: String) -> Error:
	var config: ConfigFile = ConfigFile.new()
	config.set_value(META_SECTION, "version", SAVE_VERSION)
	config.set_value(META_SECTION, "points", points)
	for id: StringName in _levels:
		config.set_value(LEVELS_SECTION, String(id), _levels[id])
	return config.save(path)


## Adds points to the balance. Zero or negative values are ignored.
func add_points(amount: int) -> void:
	if amount <= 0:
		return
	points += amount
	changed.emit()


## The upgrade's current level, limited to its maximum.
func level(upgrade: UpgradeData) -> int:
	return mini(_levels.get(upgrade.id, 0), upgrade.max_level)


## Cost of the upgrade's next level.
func cost(upgrade: UpgradeData) -> int:
	return MetaRules.upgrade_cost(upgrade.base_cost, level(upgrade))


## The upgrade's next level can be bought with the current points.
func can_buy(upgrade: UpgradeData) -> bool:
	return MetaRules.can_buy(points, level(upgrade), upgrade.max_level, cost(upgrade))


## Buys the next level. Returns false without enough points or at the maximum level.
func buy(upgrade: UpgradeData) -> bool:
	if not can_buy(upgrade):
		return false
	points -= cost(upgrade)
	_levels[upgrade.id] = level(upgrade) + 1
	changed.emit()
	return true


## Percentage summed per attribute, from the levels of these upgrades.
func percents(upgrades: Array[UpgradeData]) -> Dictionary[StatModifier.Stat, float]:
	var totals: Dictionary[StatModifier.Stat, float] = {}
	for upgrade: UpgradeData in upgrades:
		totals[upgrade.stat] = (
			totals.get(upgrade.stat, 0.0) + level(upgrade) * upgrade.percent_per_level
		)
	return totals
