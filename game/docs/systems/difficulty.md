# Difficulty

## Purpose
Make each night of the run harder than the previous one.

## Components
- `difficulty/scaling_value.gd`: `ScalingValue` (Resource), value on night 1 (`first_night_value`), change per night (`per_night`) and limit (`limit`: maximum when it grows, minimum when it drops).
- `difficulty/difficulty_curve.gd` + `difficulty/difficulty_curve.tres`: `DifficultyCurve` (Resource), one `ScalingValue` per parameter. Exported on the `Night` (`difficulty`).
- `difficulty/difficulty_rules.gd`: `DifficultyRules.value(scaling, night)`, the pure rule.

## Rules
- Value on night N = `first_night_value + per_night × (N − 1)`, stopped at the limit.
- MVP values (multipliers over the inspector's values, except the storm chance):

| Parameter | Night 1 | Per night | Limit |
|---|---|---|---|
| Interval between fishmen | 1× | −0.1 | 0.5× |
| Interval between flyers | 1× | −0.08 | 0.6× |
| Enemy health | 1× | +0.12 | 2× |
| Enemy damage | 1× | +0.12 | 2× |
| Maintenance failure frequency | 1× | +0.15 | 2.5× |
| Flashlight battery | 1× | −0.08 | 0.5× |
| Storm chance | 40% | +10 points | 90% |
| Storm duration | 1× | +0.1 | 1.5× |

- The storm only exists from night 2 on, so the chance starts, in practice, at 50%.
- The order size grows on its own (`OrderRules`, see `docs/systems/order.md`).
- Application, in the `Night`'s `_ready`, after the card bonuses and before the storm draw:
  - `FishmanSpawner.set_difficulty` and `FlyerSpawner.set_difficulty`: intervals, and health and damage of each enemy created (`strengthen`);
  - `BoatLighting.set_failure_frequency`: the failure averages are divided by the multiplier;
  - `Flashlight.set_battery_seconds`: the battery, already with the card bonus, is multiplied;
  - `Storm.settings`: a copy of the `StormSettings` with the night's chance and duration. The shared `.tres` does not change.

## Tests
- `test/unit/difficulty_rules_test.gd`: night 1 uses the initial value, the value grows, stops at the limit upwards and downwards, and the MVP curve changes nothing on night 1 (with a 50% storm on night 2).
- `test/scenes/night_difficulty_test.gd`: a night 5 starts with a battery shorter than 90 s, equal to the curve's value, and with more than a 50% storm chance, without touching the shared `.tres`.
