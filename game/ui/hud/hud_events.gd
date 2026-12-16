class_name HudEvents
extends Resource
## Channel between the 3D world (inside the SubViewport) and the HUD at native resolution (decision
## 0012). The emitters and the HUD receive the same .tres through @export. Only presentation goes
## through here: no game rule depends on these signals.

# The signals are emitted by the world's components, never by this class.
@warning_ignore_start("unused_signal")

## Action available on what is under the crosshair; empty text hides it.
signal prompt_changed(text: String)
## Short message at the bottom of the screen. With [param seconds] 0, it stays until the next
## message.
signal hint_requested(text: String, seconds: float)
signal bait_changed(bait_name: String)
## The HUD draws the cast's power meter by reading the model until it receives cast_meter_finished.
signal cast_meter_started(meter: CastMeter)
signal cast_meter_finished
## The HUD draws the reel (the QTE wheel and the hits) by reading the model until it receives
## fight_finished.
signal fight_started(fight: FishingFight)
signal fight_finished
## Text of the table note, shown until note_closed.
signal note_opened(text: String)
signal note_closed
## Progress, from 0 to 1, of the action that requires holding E. 0 hides the bar.
signal hold_progress_changed(ratio: float)
## Charge of the flashlight's battery, from 0 to 1.
signal battery_changed(ratio: float)
## The player's health.
signal health_changed(current: float, maximum: float)
## The player took damage: the HUD flashes red.
signal player_damaged
## Rounds in the revolver's cylinder and whether it is reloading.
signal ammo_changed(loaded: int, capacity: int, reloading: bool)

@warning_ignore_restore("unused_signal")
