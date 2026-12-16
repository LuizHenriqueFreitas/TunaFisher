# Storm

## Purpose
A time-limited threat in a night: the boat sways hard, the sky closes up, the maintenance fails more and the flyers show up.

## Components
- `night/storm_settings.gd` + `night/storm_settings.tres`: `StormSettings` (Resource), the settings of the draw and of the pace. The difficulty curve changes the chance and the duration each night, in a copy.
- `night/storm_plan.gd`: `StormPlan` (`RefCounted`), the storm drawn for the night: `has_storm`, `start_seconds` and `duration_seconds`.
- `night/storm_rules.gd`: `StormRules`, pure rules for the draw (`plan`) and the strength over time (`strength`).
- `night/storm.gd`: `Storm`, node of the `Night`, linked to the `NightClock`, the `StormSettings` and `HudEvents` through `@export`. The `Night` calls `roll(night_number, rng)` in `_ready`. Emits `started`, `ended` and `strength_changed(strength)`.
- `night/storm_weather.tscn` / `storm_weather.gd`: `StormWeather`, node of the `Night` with the weather:
  - `Rain`: `GPUParticles3D` 9 m above the boat, covering 24×32 m, up to 2500 drops slanted by the wind (+X), with the amount (`amount_ratio`) equal to the strength;
  - `Lightning`: a bluish `DirectionalLight3D`, off outside the flash.
- `night/rain_drop.gdshader`: the drop's shader, an upright streak turned to the camera. Discards the pixels inside the cabin's interior (`shelter_min` and `shelter_max`), so it never rains in there.

## Rules
- Draw, once per night:
  - only from night 2 on (`first_night`). Each night's chance and duration come from the difficulty curve (50% on night 2, growing; see `docs/systems/difficulty.md`), which the `Night` applies to a copy of the `StormSettings`;
  - starts at a point drawn between 15% and 70% of the night and lasts 60 to 90 s;
  - always ends before 95% of the night; on a night that is too short, it shrinks to fit.
- Strength from 0 to 1: rises over 8 s (`ramp_seconds`) after the start, stays at 1 and drops over the last 8 s, with smoothing. The `Storm` only announces changes of at least 0.01, because each announcement redoes the sky's lighting.
- HUD hints for 3 s: "The wind is picking up..." at the start and "The storm is passing." at the end.
- The `Night` passes on the strength (`_on_storm_strength_changed`):
  - `SkyDriver.set_storm_strength`: Sky3D's sky closes up. The clouds go from 25% to 100% coverage, the fog thickens, the moon goes out and the sky's brightness drops to 35% (see `docs/systems/night.md`);
  - `BoatSway.set_storm_strength`: the sway goes from 1× to 3× (`storm_intensity`), only in the amplitude;
  - `BoatLighting.set_storm_strength`: the generator's and bulbs' failures become up to 3× more frequent (`storm_failure_multiplier`);
  - `StormWeather.set_strength`: the amount of rain.
- Flyers: show up only during the storm and leave when it ends (see `docs/systems/enemies.md`).
- Lightning: with the strength at 0.6 or more, one strikes every 5–14 s (drawn), in a double flash of about 0.5 s.
- At dawn and on death, the storm stops wherever it is, together with the characters.
- To test: `first_night` = 1 and `chance` = 1 in `night/storm_settings.tres` force a storm on every night.

## Signals
- `Storm.strength_changed(strength)` → `Night._on_storm_strength_changed`.
- `Storm.started` and `Storm.ended` → `FlyerSpawner`.

## Tests
- `test/unit/storm_rules_test.gd`: no storm before the allowed night, the chance decides, start and duration within the intervals and before the end, a short night shrinks the storm, zero strength outside it, rise ramp, peak and drop, never above 1.
- `test/scenes/storm_test.gd`: with the storm forced and short, at the peak the sway goes past normal, the strength in the `SkyDriver` goes past 0.9, the clouds increase and the moon goes out; at the end everything goes back to normal.
- Checked with a screenshot: the deck in the storm and outside it, the rain on the deck, the cabin dry inside (with rain only seen through the windows and the door) and the deck lit by the lightning.
