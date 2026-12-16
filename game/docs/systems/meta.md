# Meta progress

## Purpose
Give the player progress between runs: points earned at the end of each run buy permanent upgrades.

## Components
- `meta/upgrade_data.gd` + `meta/upgrades/{health,damage,rod_power}.tres`: `UpgradeData` (Resource), a permanent upgrade: attribute (`StatModifier.Stat`), percentage per level, maximum level and base cost.
- `meta/meta_rules.gd`: `MetaRules`, pure rules for the run's points and the upgrades' cost.
- `meta/meta_state.gd`: `MetaState` (`RefCounted`), points and levels, with purchase, percentage per attribute and save in a `ConfigFile`.
- `autoload/meta_progress.gd`: autoload `MetaProgress` (decision 0015). Loads the save at the start, writes on every change and exposes the MVP's upgrades. `use_save_path(path)` swaps the file (used by the tests).
- `ui/main_menu/main_menu.tscn` / `.gd`: `MainMenu` (`CanvasLayer`, layer 3). Title (the project's name), points and the New run, Upgrades and Quit buttons.
- `ui/upgrades/upgrades_screen.tscn` / `.gd`: `UpgradesScreen` (layer 3). Points and one row per upgrade: name, level N/5, current bonus and `Buy (cost)`; the button is disabled without points and becomes `Max` at the last level. Back returns to the menu.
- `ui/pause_menu/pause_menu.tscn` / `.gd`: `PauseMenu` (`CanvasLayer`, layer 2, `process_mode` ALWAYS), child of the `Run`. Listens to Esc (`pause`) and emits `toggle_requested`; it has Resume and Quit to menu, with the warning that quitting counts as a defeat.

## Rules
- Run points: 10 per completed night and 1 per delivered fish.
- Upgrades: health, damage and rod power. Each level gives +10% to the attribute, up to level 5. Level N costs 20 × N (20, 40, 60, 80, 100; 300 to complete one).
- Save: a `ConfigFile` with the `meta` section (`version`, `points`) and the `levels` section (level per upgrade id). A missing file, one from another version or an invalid one starts from zero, without crashing.

- Counting in the run (`RunState`): `nights_completed` goes up with each completed night, free pass included; `fish_delivered` sums the fish stored in the freezer at each dawn and also on the night of the death.
- Payment: the `Run` pays `state.points()` into `MetaProgress` only once, at the end of the run, and the run over screen shows "Points earned: N".
- Flow: the game opens on the main menu. New run creates the `Run`; the run over screen offers Start a new run or Main menu.
- Pause: Esc only pauses with a night in progress (`Run.can_pause`): not on the card selection, at dawn or on run over, because pausing would lock the transitions. Pausing uses `get_tree().paused` and frees the mouse; Resume or Esc again unpause.
- Quit to menu counts as a defeat: it sums the fish delivered during the night, pays the run's points and goes back to the main menu (`Run.quit_to_menu_requested`).
- The purchased levels add to the card bonuses: `PlayerStats.from_sources(cards, MetaProgress.upgrade_percents())`.

## Tests
- `test/unit/meta_rules_test.gd`: run points, growing cost, purchase only with points and below the maximum, and the MVP's 3 upgrades opening with the right attributes.
- `test/unit/meta_state_test.gd`: buying spends points and raises the level, percentage per attribute, level stops at the maximum, save and load keep points and levels, a missing or broken file starts from zero.
- `test/unit/run_state_test.gd`: points count the completed nights (with free pass) and the delivered fish.
- `test/unit/player_stats_test.gd`: cards and upgrades add up.
- `test/scenes/upgrade_purchase_test.gd`: with 50 points, buying Health raises it to level 1, 30 are left, the level 2 button (40) is disabled and the purchase is in the file (test save).
- `test/scenes/pause_quit_test.gd`: during the night, Esc pauses and opens the menu; Quit to menu unpauses, asks to go back to the menu and pays 1 point per delivered fish (test save). With the tree paused, the test waits for frames, because gdUnit4's timers also stop.
- Checked with a screenshot: the main menu, the upgrades screen, the pause and the run over with the points.
- `test/scenes/player_death_test.gd`: with 3 fish delivered on the night of the death, the run pays 3 points (in a test save).
