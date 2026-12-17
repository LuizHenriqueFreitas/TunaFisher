# Lighting

## Purpose
Give the boat a light level that depends on maintenance: the generator burns fuel and breaks down, and the bulbs burn out. The light level is what the darkness enemies (M5) will query.

## Components
- `lighting/boat_lighting.tscn` / `boat_lighting.gd`: `BoatLighting`, instanced in the `Boat` as `Lighting`. Children:
  - `Generator`, at the stern;
  - `Bulbs`, with the 6 bulbs: cabin ceiling, above the cabin door and 4 on the railing posts (middle of the deck and stern);
  - `EmergencyLights`, two dim red `OmniLight3D` (cabin and deck);
  - `MaintenanceFailures`.

  Links the bulbs' power to the generator, shows the emergency light when it stops and calculates `light_level`, announcing it with `light_level_changed(level)`.
- `lighting/generator.tscn` / `generator.gd`: `Generator` (`Interactable`, with a `StaticBody3D` that blocks the player). Keeps a `GeneratorState` in `state` and burns fuel in `_process`.
  - On the face turned to the cabin are the status light (green running, red broken, off without fuel) and the fuel gauge (yellow bar).
- `lighting/bulb.tscn` / `bulb.gd`: `Bulb` (`Interactable`). Lights up when it is good and gets power (`set_powered`); `burn_out()` burns it out (through the failure draw or a flyer's dive). The glass glows when lit, turns gray without power and black when burned out. The light's range and energy are in `@export`.
- `lighting/maintenance_failures.gd`: `MaintenanceFailures`, the draw for the generator breaking down and the bulbs burning out. Receives the generator and the bulbs from `BoatLighting` through `watch()`.
- `lighting/lighting_rules.gd`: `LightingRules`, pure rules for the light level and the failure chance.
- `lighting/generator_state.gd`: `GeneratorState` (`RefCounted`), the generator's fuel and breakdown. Announces with `running_changed(running)` when it starts running or stops.
- Supplies in the cabin, on both sides of the door: `FuelCans` and `SpareBulbs`, instances of `SupplyCrate` (see `docs/systems/hands.md`) with `items/data/fuel_can.tres` and `items/data/spare_bulb.tres`. The stock is infinite.

## Rules
- Light level = good bulbs ÷ total, with the generator running. Without the generator, the level is 0 and only the emergency light stays on; it does not count toward the level.
- The generator runs with fuel and without a breakdown. It only burns fuel while running; broken or empty, it stops.
- A full tank lasts `fuel_capacity_seconds` (150 s) of running. Each night starts with a full tank, the generator intact and the bulbs good.
- Maintenance, always by holding E (`get_hold_seconds`):
  - refuel: with the fuel can in hand and the tank not full, 3 s. Fills the tank, and the fuel can leaves the hands;
  - repair: broken generator and free hands (rod idle), 4 s. Without fuel, the generator stays stopped;
  - replace a bulb: burned-out bulb and a spare bulb in hand, 2 s.
- Failures by draw, only with the generator running:
  - the generator breaks down on average every `generator_mean_seconds` (240 s);
  - each lit bulb burns out on average every `bulb_mean_seconds` (720 s). With 6 lit, one burns out every ~2 min.
- The chance in a time step is `1 - e^(-delta / mean)`, so the draw does not depend on the frame rate. A zero or negative mean turns the failure off. In the storm, the means are divided by up to `storm_failure_multiplier` (3) according to the strength (`LightingRules.storm_mean`); the difficulty curve multiplies the frequency each night (`BoatLighting.set_failure_frequency`; see `docs/systems/difficulty.md`).
- At dawn, the `Night` turns off the `Lighting`'s processing: the fuel stops burning and the failures stop.

## Flashlight
- `flashlight/flashlight.tscn` / `flashlight.gd`: `Flashlight`, child of the player's `Camera3D`, on the left. It has a `Model` and a `Beam` (a 16 m, 22° `SpotLight3D`, with shadow).
- `flashlight/light_stun.gd`: `LightStun` (`ShapeCast3D`), child of the `Flashlight`. The flashlight turns it on and off together with the beam. On, it casts a 0.35 m sphere up to `stun_range` (8 m) on the `light_sensor` layer and notifies each `LightSensor` reached (`expose_to_light()`), if a ray to it does not hit a wall (`world` layer).
- `flashlight/flashlight_battery.gd`: `FlashlightBattery` (`RefCounted`), charge in seconds of light.
- `flashlight/battery_box.tscn` / `battery_box.gd`: `BatteryBox` (`Interactable`), a battery box on the cabin table, with infinite stock.
- Rules:
  - F (`toggle_flashlight`) turns it on and off, with the hands in any mode;
  - a full battery gives `battery_seconds` (90 s) of light and only drains when lit. Each night starts with it full;
  - when the charge runs out, the flashlight turns off and "The flashlight died." shows up; trying to turn it on without charge shows "The batteries are dead.";
  - recharging only at the battery box: holding E for 1 s, with free hands and the battery not full, the battery comes back full. There is no gradual recharge or stored batteries;
  - the flashlight does not count toward the boat's light level. Lit, it stuns the fishman with its face in the beam (see `docs/systems/enemies.md`). The battery gets smaller each night through the difficulty curve (see `docs/systems/difficulty.md`).
- The `BatteryBox` reaches the flashlight through `Hands.flashlight` (`@export`), because the interaction receives the player's hands.
- The HUD shows the charge in the `Battery` bar (`battery_changed` channel), announced only when the whole percentage changes.

## Signals
- `GeneratorState.running_changed` → `Generator` → `Generator.running_changed` → `BoatLighting`: bulb power, emergency light and light level.
- `Bulb.changed` (burned out or was replaced) → `BoatLighting._refresh_light_level`.
- `BoatLighting.light_level_changed(level)` → `FishmanSpawner`: the fishmen climb up below the threshold and flee when the light comes back (see `docs/systems/enemies.md`).

## Tests
- `test/unit/lighting_rules_test.gd`: full, partial, no power and no bulbs level; null failure chance without time or without a mean, growing with time, 1 - 1/e over a mean interval and equal over split steps; mean without storm equal, divided at the peak and a turned-off failure stays off.
- `test/unit/generator_state_test.gd`: starts full, burns while running, empty stops and announces once, refueling restarts it, broken does not burn, repair restarts it, repair without fuel stays stopped and zero capacity never runs.
- `test/unit/flashlight_battery_test.gd`: starts full, drains, runs out only once without going negative, new batteries fill it and zero capacity always stays empty.
- `test/scenes/lighting_maintenance_test.gd`: with the generator empty, the level is 0 and the emergency light turns on. Holding E at the generator with the fuel can in hand, the level goes back to 1, the emergency light turns off and the hands are free.
- Checked with a screenshot: cabin with the crates, lit deck, deck with only the emergency light, burned-out bulbs, broken generator, fuel can in hand in front of the empty generator, flashlight lit in the dark with the battery bar and the battery box.
