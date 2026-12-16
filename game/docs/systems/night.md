# Night

## Purpose
Control the time of a night (23:00 to 06:00), generate the order at the start and end the characters' action at dawn or with the player's death.

## Components
- `night/night.tscn` / `night/night.gd`: `Night`. In `_ready`, generates the order (`OrderRules`, `NightOrder`) and hands it to the journal and the helm. At dawn or through the helm, turns off the processing of `Actors` and emits `night_finished(order)`.
- `boat/helm.tscn` / `boat/helm.gd`: `Helm` (`Interactable`), the helm at the center of the cabin's front wall, under the window. Receives the order from the `Night` and emits `steered`.
- `night/night_clock.gd`: `NightClock`. Advances the time, exposes `progress` (0 to 1) and `clock_minutes()`, and emits `dawn_reached` only once.
- `night/night_time_rules.gd`: `NightTimeRules`, pure rules for progress, game time and the hands' angles.
- `night/storm.gd`: `Storm`, the night's storm; the `Night` draws it and passes on the strength (see `docs/systems/storm.md`).
- `Actors` (node of the night scene): everything that must freeze at dawn (the player and, in the next milestones, enemies).
- `night/wall_clock.tscn` / `night/wall_clock.gd`: `WallClock`, an analog clock on the cabin's front wall. Reads the `NightClock` through `@export` (decision 0006). It is the only way to know the time: the journal does not show it.
- `Sky3D` (node of the Sky3D addon, a `WorldEnvironment`; decision 0016): sky with sun, moon with phases, stars, clouds and fog. It creates the `SunLight`, `MoonLight`, `SkyDome` and `TimeOfDay` children on its own when it enters the tree. Uses `night/sky_environment.tres`, an `Environment` without a sky of its own (the addon builds the material), shared with the `BoatSway`.
- `night/sky_driver.gd`: `SkyDriver`, the bridge between the game and Sky3D. Turns off the addon's clock, writes the `NightClock`'s time into `Sky3D.current_time` every frame, applies the storm (`set_storm_strength`) and the moon's size (`moon_size`, 0.02 by default, about 2.3° in diameter; the addon's default, 0.07, gives 8° and makes the moon look close).
- `Sea` (`Ocean` node of the Boujie Water Shader addon, child of `OutsideWorld`; decision 0016): mesh rings in levels of detail up to 1000 m, with `night/sea/ocean_material.tres`, a material of our own over the addon's `water.gdshader` (night colors, low waves, foam on the hull's waterline). The water physics stays in `Water`, a plane at the sea's height (`BoatSway.sea_level`, -0.6 by default).
- `night/drown_zone.gd`: `DrownZone` (`Area3D` in `OutsideWorld`, `player` mask), a 2000×50×2000 m box with its top 0.2 m below the sea. Emits `player_drowned` when the player enters.

## Rules
- The night lasts 7 real minutes (`duration_seconds` = 420 on the `NightClock`), which stand for the game's 7 hours. To test, reduce this value in the inspector.
- `night_number` (`@export` on the `Night`, 1 by default) sets the order size. The `Run` fills in this value, the table note (`table_note_text`, `table_note_pin`) and the card bonuses (`player_stats`, see `docs/systems/cards.md`) before the night enters the tree.
- `fish_species` (`@export` on the `Night`) lists the species that can be drawn for the order.
- Dawn: `Actors` and the boat's `Lighting` switch to `PROCESS_MODE_DISABLED`, so the player stops walking and looking. Sea, sky and sway go on.
- Return to port: with the order complete, the helm shows "Head back to port (hold)" and, holding E for 1.5 s (`hold_seconds`), ends the night before dawn, the same way as dawn does: same freeze, same transition ("6:00 AM / The night is over.") and same evaluation of the order. With the order incomplete, the helm shows no action.
- Player death: the same freeze, and the `NightClock` also stops. Only the first ending counts: after death there is no dawn, and vice versa.
- Drowning: entering the `DrownZone` takes all the player's health (`Night._on_drown_zone_player_drowned`), and the death follows the usual path ("YOU DIED"). Today the 1.1 m railing and the 0.53 m jump prevent falling; the boat is going to change, so the trigger is ready and is tested by teleport.
- Sky (provisional, decision 0016): the game time (23:00 to 06:00) becomes Sky3D's time. The sky is calculated for the equator, longitude 0, no time zone, on 03/14/2025 (full moon near the equinox): the full moon crosses the whole night, passes near the zenith and the sun rises near 06:00. The stars and the Milky Way turn with the hour; the sky brightens and reddens from about 05:30 on.
- Sea (provisional, decision 0016): in the addon's shader, the waves' height comes from `WaveSteepnesses`, not from `WaveAmplitudes` (which only pushes the water sideways), and the displacement is the average of the waves. The crest has to stay well below the deck (y = 1), counting the sway's tilt in the storm: today the average gives at most 0.35 m over the sea at y = -0.6 (1.6 m freeboard).
## Signals
- `NightClock.dawn_reached` → `Night._on_night_clock_dawn_reached`.
- `Helm.steered` → `Night._on_helm_steered`: ends the night as at dawn.
- `Night.night_finished(order: NightOrder)` → `Run._on_night_night_finished`: dawn, evaluation of the order and next night (see `docs/systems/run.md`).
- `Player.health.died` → `Night._on_player_health_died` → `Night.player_died` → `Run._on_night_player_died`: run over by death.
- `DrownZone.player_drowned` → `Night._on_drown_zone_player_drowned`: kills the player.

## Tests
- `test/unit/night_time_rules_test.gd`: progress and limits, zero duration, 23:00, 02:30 and 06:00, hands at 06:00 and at 23:30.
- Sky checked with a screenshot: stars at 23:00, 00:30 and 03:00, full moon high up, dawn at 05:30 and 05:55, and the storm without stars.
- Sea checked with a screenshot: waves and foam on the hull, no water on the deck, with and without storm.
- `test/scenes/drowning_test.gd`: taking the player below the surface, outside the hull, kills them and ends the run.
- `test/scenes/night_dawn_test.gd`: with a 0.5 s night, `night_finished` is emitted with a 3-fish order, and the player no longer walks after dawn.
- `test/unit/helm_test.gd`: the helm has no action without an order or with it incomplete; with it complete, it offers the return with a hold time and only then emits `steered`.
- `test/scenes/night_helm_test.gd`: holding E at the helm with the order incomplete does nothing; with it complete, it emits `night_finished`.
