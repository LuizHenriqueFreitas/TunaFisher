extends Node
## Meta progress between runs (decision 0015): points and upgrade levels, saved to a user file on
## every change. It is the project's only autoload; the state of a run lives in the
## Run (decision 0013).

signal changed

const DEFAULT_SAVE_PATH: String = "user://meta_progress.cfg"
const UPGRADES: Array[UpgradeData] = [
	preload("res://meta/upgrades/health.tres"),
	preload("res://meta/upgrades/damage.tres"),
	preload("res://meta/upgrades/rod_power.tres"),
]

var state: MetaState

var _save_path: String = DEFAULT_SAVE_PATH


## Loads the default save on entering the tree.
func _ready() -> void:
	use_save_path(DEFAULT_SAVE_PATH)


## Swaps the save file and loads from it. The tests use their own path, so they do not touch the
## player's save.
func use_save_path(path: String) -> void:
	if state != null and state.changed.is_connected(_on_state_changed):
		state.changed.disconnect(_on_state_changed)
	_save_path = path
	state = MetaState.load_from(path)
	state.changed.connect(_on_state_changed)
	changed.emit()


## Adds points to the player's balance (zero or negative values are ignored) and saves.
func add_points(amount: int) -> void:
	state.add_points(amount)


## Buys the upgrade's next level and saves. Returns false if the points do not cover the cost or if
## the upgrade is already at the maximum.
func buy(upgrade: UpgradeData) -> bool:
	return state.buy(upgrade)


## Percentage of the purchased upgrades, per attribute.
func upgrade_percents() -> Dictionary[StatModifier.Stat, float]:
	return state.percents(UPGRADES)


## Saves on every change of the state (if writing fails, only warns in the console) and emits
## changed.
func _on_state_changed() -> void:
	var error: Error = state.save(_save_path)
	if error != OK:
		push_warning("MetaProgress could not save to %s (error %d)." % [_save_path, error])
	changed.emit()
