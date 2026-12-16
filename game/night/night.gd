class_name Night
extends Node3D
## A night of fishing: generates the order, hands it to the player's journal, puts the note on the
## table, draws the storm and passes on its strength, records the fish stored in the freezer, kills
## the player who falls into the sea and ends the characters' action at dawn or with their death.

signal night_finished(order: NightOrder)
signal player_died

## The night's number in the run. The Run sets this value before the night starts.
@export var night_number: int = 1
@export var fish_species: Array[FishData] = []
## Scene created on the deck when the player drops an item.
@export var dropped_item_scene: PackedScene
## How the night gets harder by night_number. Without a curve, the night uses the inspector's
## values.
@export var difficulty: DifficultyCurve

var order: NightOrder
## The clients' note on the table. The Run sets it before the night enters the tree; without text,
## the table has no note.
var table_note_text: String = ""
var table_note_pin: RunRules.Pin = RunRules.Pin.BLUE
## The run's bonuses (cards). The Run sets them before the night enters the tree; without them, no
## bonus.
var player_stats: PlayerStats = PlayerStats.new()

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
## The night has already ended, by dawn or by death. Only the first ending counts.
var _ended: bool = false

@onready var _clock: NightClock = $NightClock
@onready var _storm: Storm = $Storm
@onready var _weather: StormWeather = $StormWeather
@onready var _sky_driver: SkyDriver = $SkyDriver
@onready var _sway: BoatSway = $OutsideWorld
@onready var _drown_zone: DrownZone = $OutsideWorld/DrownZone
@onready var _actors: Node3D = $Actors
@onready var _player: Player = $Actors/Player
@onready var _fishman_spawner: FishmanSpawner = $Actors/FishmanSpawner
@onready var _flyer_spawner: FlyerSpawner = $Actors/FlyerSpawner
@onready var _freezer: Freezer = $Boat/Freezer
@onready var _helm: Helm = $Boat/Helm
@onready var _lighting: BoatLighting = $Boat/Lighting
@onready var _items: Node3D = $Items
@onready var _table_note: TableNote = $TableNote


## Generates the order and hands it to the journal and the helm, puts the note on the table,
## connects the signals, starts the spawners (the fishman one receives the sea's height), links the
## drowning and the sway to the player's camera compensation, applies the bonuses and the difficulty
## and draws the storm.
func _ready() -> void:
	_rng.randomize()
	order = NightOrder.new(OrderRules.generate(night_number, fish_species, _rng))
	_player.journal.display(night_number, order)
	_helm.order = order
	_table_note.show_note(table_note_text, table_note_pin)
	_clock.dawn_reached.connect(_on_night_clock_dawn_reached)
	_helm.steered.connect(_on_helm_steered)
	_freezer.fish_stored.connect(_on_freezer_fish_stored)
	_player.hands.item_dropped.connect(_on_hands_item_dropped)
	_player.health.died.connect(_on_player_health_died)
	_drown_zone.player_drowned.connect(_on_drown_zone_player_drowned)
	_fishman_spawner.sea_level = _sway.sea_level
	_fishman_spawner.start(_lighting, _player, _player.health)
	_flyer_spawner.start(_storm, _lighting, _player, _player.health)
	_storm.strength_changed.connect(_on_storm_strength_changed)
	_sway.sway_changed.connect(_player.view_stabilizer.set_sway)
	# Bonuses before the difficulty (the battery gets both) and both before the storm draw,
	# which uses this night's chance.
	_apply_player_stats()
	_apply_difficulty()
	_storm.roll(night_number, _rng)


## The night has already ended, by dawn or by death.
func is_ended() -> bool:
	return _ended


## Ends the night at dawn.
func _on_night_clock_dawn_reached() -> void:
	_finish_night()


## The player returned to port through the helm, with the order complete: the night ends as at dawn.
func _on_helm_steered() -> void:
	_finish_night()


## Ends the night by dawn or by the helm, if it has not ended yet, and announces it through the
## night_finished signal.
func _finish_night() -> void:
	if _ended:
		return
	_end()
	night_finished.emit(order)


## Ends the night with the player's death, if it has not ended yet; stops the clock and announces it
## through the player_died signal.
func _on_player_health_died() -> void:
	if _ended:
		return
	_end()
	# The clock stops too: dawn cannot come during the death screen.
	_clock.process_mode = Node.PROCESS_MODE_DISABLED
	player_died.emit()


## The player fell into the sea: takes all their health, and the death follows the usual path.
func _on_drown_zone_player_drowned() -> void:
	_player.health.damage(_player.health.max_health)


## Marks the night as ended and stops only the characters, the maintenance and the storm: sea, sky
## and sway go on as they are. Without this, the generator could still break down on the dawn
## screen.
func _end() -> void:
	_ended = true
	_actors.process_mode = Node.PROCESS_MODE_DISABLED
	_lighting.process_mode = Node.PROCESS_MODE_DISABLED
	_storm.process_mode = Node.PROCESS_MODE_DISABLED
	_weather.process_mode = Node.PROCESS_MODE_DISABLED


## Applies the run's bonuses to the player and to the maintenance time.
func _apply_player_stats() -> void:
	_player.apply_stats(player_stats)
	_lighting.set_maintenance_time_multiplier(
		player_stats.apply(StatModifier.Stat.MAINTENANCE_TIME, 1.0)
	)


## Applies this night's difficulty to the enemies, the maintenance, the battery and the storm.
## Without a curve, changes nothing.
func _apply_difficulty() -> void:
	if difficulty == null:
		return
	var health: float = DifficultyRules.value(difficulty.enemy_health, night_number)
	var damage: float = DifficultyRules.value(difficulty.enemy_damage, night_number)
	_fishman_spawner.set_difficulty(
		DifficultyRules.value(difficulty.fishman_spawn_interval, night_number), health, damage
	)
	_flyer_spawner.set_difficulty(
		DifficultyRules.value(difficulty.flyer_spawn_interval, night_number), health, damage
	)
	_lighting.set_failure_frequency(
		DifficultyRules.value(difficulty.maintenance_failures, night_number)
	)
	_player.flashlight.set_battery_seconds(
		(
			_player.flashlight.battery_seconds
			* DifficultyRules.value(difficulty.flashlight_battery, night_number)
		)
	)
	# A copy of the storm's settings: the .tres is shared between nights.
	var storm_settings: StormSettings = _storm.settings.duplicate() as StormSettings
	storm_settings.chance = DifficultyRules.value(difficulty.storm_chance, night_number)
	var duration: float = DifficultyRules.value(difficulty.storm_duration, night_number)
	storm_settings.min_duration_seconds *= duration
	storm_settings.max_duration_seconds *= duration
	_storm.settings = storm_settings


## Passes the storm's strength on to the sky, the sway, the weather and the maintenance failures.
func _on_storm_strength_changed(strength: float) -> void:
	_sky_driver.set_storm_strength(strength)
	_sway.set_storm_strength(strength)
	_weather.set_strength(strength)
	_lighting.set_storm_strength(strength)


## Records in the order the fish stored in the freezer.
func _on_freezer_fish_stored(fish: FishData, amount: int) -> void:
	order.deliver(fish, amount)


## Creates on the deck the item the player dropped.
func _on_hands_item_dropped(item: ItemData, amount: int, at: Vector3) -> void:
	var dropped: DroppedItem = dropped_item_scene.instantiate() as DroppedItem
	dropped.item = item
	dropped.amount = amount
	_items.add_child(dropped)
	dropped.global_position = at
