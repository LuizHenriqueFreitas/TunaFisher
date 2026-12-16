# Cards

## Purpose
Give the player boosts chosen over the run, which change attributes of the player and the boat.

## Components
- `cards/stat_modifier.gd`: `StatModifier` (Resource), a percentage bonus on an attribute (`enum Stat`).
- `cards/card_data.gd`: `CardData` (Resource), with name, description, rarity (`COMMON`, `RARE`, `LEGENDARY`) and the `modifiers`.
- `cards/data/*.tres`: the MVP's 9 cards.
- `cards/card_pool.gd` + `cards/card_pool.tres`: `CardPool` (Resource), the cards each run starts with, the rarity chances (60% common, 30% rare, the rest legendary) and the selection size (3).
- `cards/card_rules.gd`: `CardRules`, pure rules for the rarity draw, the building of the selection and the sum of the percentages.
- `run/run_state.gd`: the `RunState` keeps the remaining pool (`card_pool`), the equipped cards (`equipped`, 3 slots) and the rerolls (`rerolls_left`, 3 per run), with `choose()`, `replace()`, `can_refuse()` and `use_reroll()`.
- `ui/card_selection/card_selection_screen.tscn` / `.gd`: `CardSelectionScreen` (`CanvasLayer`, layer 2, opaque background). Shows the cards as buttons (name, rarity and effect), the equipped ones, `Reroll (N)` and, with the slots full, `Refuse`. With the slots full, clicking a card shows one button per equipped card to choose which one leaves. Emits `card_chosen`, `card_replaced`, `refused` and `reroll_requested`; the `Run` is the one that applies the rules.
- `run/player_stats.gd`: `PlayerStats` (`RefCounted`), the bonuses summed per attribute; gives the final value of each attribute from the base value.

## MVP cards
| Rarity | Card | Effect |
|---|---|---|
| Common | Tough Skin | +20% max health |
| Common | Steady Hands | +15% fishing power |
| Common | Hollow Points | +15% weapon damage |
| Rare | Spare Cells | +50% flashlight battery capacity |
| Rare | Extended Cylinder | +50% rounds in the cylinder |
| Rare | Sea Legs | +20% movement speed |
| Legendary | Double Catch | 50% chance that a caught fish comes in pairs |
| Legendary | Quick Fix | -50% time to replace a bulb, repair and refuel the generator |
| Legendary | Gunslinger | -20% reload time and +20% fire rate |

## Rules
- Selection: each of the 3 cards has its rarity drawn separately. No card repeats in the same selection.
- If the drawn rarity has no cards in the pool, the next available one applies: first the ones below (legendary → rare → common), then the ones above. With fewer than 3 cards in the pool, the selection gets smaller; with the pool empty, it is empty.
- Bonuses on the same attribute add up: +20% and +10% give +30%. Times use negative percentages, and the final value is never negative. The double fish chance is the percentage read as a fraction (50% = 0.5).
- Slots and pool:
  - choosing a card equips it in a free slot and takes it out of the pool;
  - with the 3 slots full, the new card replaces an equipped one or the selection is refused;
  - the replaced card does not go back to the pool; the refused one stays in it;
  - refusing is only allowed with the slots full: with a free slot, choosing is mandatory.
- 3 rerolls per run, each one draws the whole selection again.
- When it shows up: before night 1 and between nights (after dawn, with the screen black), except when the run ends. With the pool empty, the selection is skipped. While it is open, the mouse is free (`Run.menu_opened` and `menu_closed` → `Main`).

## Application
- The `Run` passes `state.player_stats(MetaProgress.upgrade_percents())` to the `Night` (cards summed with the permanent upgrades; see `docs/systems/meta.md`) (`player_stats`) before it enters the tree. In `_ready`, the `Night` calls `Player.apply_stats()` and `BoatLighting.set_maintenance_time_multiplier()`. The bonuses apply from the night after the choice on, over the inspector's values (the player is recreated each night).
- `Player.apply_stats` passes on:
  - speed: `walk_speed`;
  - max health: `Health.set_max_health` (the night starts at full);
  - fishing power and double chance: `FishingRod.fishing_power` and `double_catch_chance`. When fishing with a double, 2 fish of the species go to the hands;
  - damage, cylinder (rounded), fire rate and reload: `Revolver.configure`. The fire rate is shots per second, so +20% divides the interval between shots by 1.2;
  - battery: `Flashlight.set_battery_seconds`.
- Maintenance time: `hold_multiplier` of the `Generator` (refuel and repair) and of each `Bulb` (replace). Replacing batteries does not change.

## Tests
- `test/unit/card_rules_test.gd`: rarity by the chances, 3 different cards, a rarity without cards falls to the next one, order of the rarity fallback, small or empty pool, sum of the percentages and the MVP pool with 3 cards of each rarity.
- `test/unit/player_stats_test.gd`: without cards the base value stays, cards add up, a negative percentage shortens a time, value never negative, chance as a fraction.
- `test/unit/run_cards_test.gd`: choosing equips and takes out of the pool, 3 slots at most, refusing only with the slots full, the replaced card does not come back, replacing requires an equipped card and a pool card, 3 rerolls, the run's pool is a copy.
- `test/scenes/card_selection_test.gd`: the run starts on the selection, without a night, with 3 cards; choosing the first one equips it, takes it out of the pool, closes the screen and starts night 1.
- `test/scenes/night_stats_test.gd`: a night created with Tough Skin, Extended Cylinder and Quick Fix starts with 120 health, 9 rounds in the cylinder and repair and bulb replacement in half the time.
- Checked with a screenshot: the selection and the swap with the slots full.
