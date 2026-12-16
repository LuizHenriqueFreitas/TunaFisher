class_name Hud
extends CanvasLayer
## HUD at native resolution: crosshair, available action and E hold progress, hints, current bait,
## health, flashlight battery, ammo, damage flash, cast meter, fishing reel and
## table note.
## It receives everything through HudEvents (decision 0012).

const INTERACT_KEY_LABEL: String = "[E]"

@export var hud_events: HudEvents

@onready var _prompt: Label = $Prompt
@onready var _hold_bar: ProgressBar = $HoldBar
@onready var _hint: Label = $Hint
@onready var _bait: Label = $Bait
@onready var _ammo: Label = $Ammo
@onready var _battery_bar: ProgressBar = $Battery/Bar
@onready var _health_bar: ProgressBar = $Health/Bar
@onready var _damage_flash: DamageFlash = $DamageFlash
@onready var _hint_timer: Timer = $HintTimer
@onready var _cast_meter_view: CastMeterView = $CastMeterView
@onready var _fight_view: FightView = $FightView
@onready var _note_panel: Control = $NotePanel
@onready var _note_text: Label = $NotePanel/NoteText


## Resets the HUD and starts the hint timer. Connects the HudEvents signals; if it is not set,
## warns and connects none, and nothing from the world shows on screen.
func _ready() -> void:
	_bait.text = ""
	reset()
	_hint_timer.timeout.connect(_on_hint_timer_timeout)
	if hud_events == null:
		push_warning("Hud without HudEvents: nothing from the world shows on screen.")
		return
	hud_events.prompt_changed.connect(_on_hud_events_prompt_changed)
	hud_events.hint_requested.connect(_on_hud_events_hint_requested)
	hud_events.bait_changed.connect(_on_hud_events_bait_changed)
	hud_events.cast_meter_started.connect(_cast_meter_view.show_meter)
	hud_events.cast_meter_finished.connect(_cast_meter_view.hide_meter)
	hud_events.fight_started.connect(_fight_view.show_fight)
	hud_events.fight_finished.connect(_fight_view.hide_fight)
	hud_events.note_opened.connect(_on_hud_events_note_opened)
	hud_events.note_closed.connect(_note_panel.hide)
	hud_events.hold_progress_changed.connect(_on_hud_events_hold_progress_changed)
	hud_events.battery_changed.connect(_on_hud_events_battery_changed)
	hud_events.health_changed.connect(_on_hud_events_health_changed)
	hud_events.player_damaged.connect(_damage_flash.flash)
	hud_events.ammo_changed.connect(_on_hud_events_ammo_changed)


## Clears what was left from the previous night and shows the HUD. The bait is kept: the new night's
## rod announces it again.
func reset() -> void:
	_prompt.text = ""
	_hold_bar.hide()
	_hint.text = ""
	_hint_timer.stop()
	_cast_meter_view.hide_meter()
	_fight_view.hide_fight()
	_note_panel.hide()
	_damage_flash.clear()
	show()


## Shows the notice of the available action with the interaction key, or clears it if the text is
## empty.
func _on_hud_events_prompt_changed(text: String) -> void:
	_prompt.text = "" if text.is_empty() else "%s %s" % [INTERACT_KEY_LABEL, text]


## Fills the E hold bar, hidden when the progress is zero.
func _on_hud_events_hold_progress_changed(ratio: float) -> void:
	_hold_bar.value = ratio
	_hold_bar.visible = ratio > 0.0


## Shows the hint on screen for the requested time. Zero time leaves the hint until the next one.
func _on_hud_events_hint_requested(text: String, seconds: float) -> void:
	_hint.text = text
	if seconds > 0.0:
		_hint_timer.start(seconds)
	else:
		_hint_timer.stop()


## Shows the current bait's name.
func _on_hud_events_bait_changed(bait_name: String) -> void:
	_bait.text = "Bait: %s" % bait_name


## Updates the flashlight battery bar.
func _on_hud_events_battery_changed(ratio: float) -> void:
	_battery_bar.value = ratio


## Updates the health bar.
func _on_hud_events_health_changed(current: float, maximum: float) -> void:
	_health_bar.value = current / maximum if maximum > 0.0 else 0.0


## Shows the ammo in the cylinder or the reload notice.
func _on_hud_events_ammo_changed(loaded: int, capacity: int, reloading: bool) -> void:
	_ammo.text = "Reloading..." if reloading else "Ammo: %d/%d" % [loaded, capacity]


## Shows the panel with the note's text.
func _on_hud_events_note_opened(text: String) -> void:
	_note_text.text = text
	_note_panel.show()


## Clears the hint when its time runs out.
func _on_hint_timer_timeout() -> void:
	_hint.text = ""
