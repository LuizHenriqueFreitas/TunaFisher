# Architecture

A view of the project as it is **now**. Update it in the same step as any change to the items below.

## Overview
A first-person night fishing and survival roguelite, for Windows, with Forward+ (decision 0010). Each night (23:00 to 06:00, 7 real minutes) the player fulfills a fish order on an anchored boat, keeps the lighting up and survives enemies. Between nights, they pick boost cards. The run ends with 3 failed orders or with death.

- Scope, agreed rules and milestone roadmap: `docs/mvp-scope.md`.
- Run state: decision 0013. Enemy navigation: decision 0014. Meta progress: decision 0015. Sea and sky from addons: decision 0016. Camera and boat sway: decision 0008. Low-resolution retro look: decision 0009. Assets and AI log: decision 0011 and `docs/assets.md`. Communication from the world to the HUD: decision 0012.

## Folder organization
Organized by feature: each scene lives next to its script and its exclusive resources.

```
<feature>/          e.g. player/, enemies/, ui/hud/
  <name>.tscn
  <name>.gd
components/         components reused by more than one feature (e.g. health_component)
config/             shared global constants (e.g. PhysicsLayers)
assets/             shared art, audio and fonts
autoload/           singletons (each one with a recorded decision)
test/unit/          tests of pure rules
test/scenes/        scene tests (gdUnit4 scene runner)
```

## Main scenes
- `main/main.tscn` (main scene) → `Main` (`Node`) → `MainMenu` and `UpgradesScreen` (see `docs/systems/meta.md`). Opens on the main menu, creates the `Run` from `run_scene` (`@export`), swaps it for a new one or goes back to the menu when the player asks, and controls the mouse capture. With a menu open (card selection or run over), a click does not recapture the mouse.
- `run/run.tscn` → `Run` (`Node`, owner of the `RunState`; decision 0013; see `docs/systems/run.md`), with children in this order:
  - `Hud`, first, to connect the channel before the world's `_ready` (decision 0012);
  - `LowResView` (`SubViewportContainer`, `stretch_shrink` 2, nearest filter) → `SubViewport` (3D audio on), where the `Run` creates each `Night`. The 3D renders at 576×324, because the `canvas_items` stretch fixes the logical base at 1152×648, and is scaled up without filtering (decision 0009);
  - `TransitionOverlay`;
  - `CardSelectionScreen` (layer 2), the card selection;
  - `PauseMenu` (layer 2, processes with the game paused), the pause;
  - `RunOverScreen` (layer 2).

  The interface (`Hud` and overlays) stays outside the `SubViewport`, at native resolution.
- `ui/hud/hud.tscn` → `Hud` (`CanvasLayer`) → `DamageFlash`, `Crosshair`, `Prompt`, `HoldBar`, `Hint`, `Bait`, `Ammo`, `Health` and `Battery` (label and bar), `HintTimer`, `CastMeterView`, `FightView` and `NotePanel`. `reset()` clears what is left from a night. It receives everything through the `HudEvents` channel (decision 0012).
- `ui/run_over/run_over_screen.tscn` → `RunOverScreen` (`CanvasLayer`) → `Background` → `Content` with the title, `%Message`, `%Nights` and `%NewRunButton`.
- `ui/transition_overlay/transition_overlay.tscn` → `TransitionOverlay` (`CanvasLayer`) → `Shade` (`ColorRect`) and `Message` (`Label`). Transitions that can be awaited with `await`: `play_dawn()` darkens the screen and shows "6:00 AM / The night is over."; `cover()` covers it in black; `reveal(title)` shows a title and reveals the scene.
- `player/player.tscn` → `Player` (`CharacterBody3D`) → `Stance` (`PlayerStance`: sprint and crouch; see `docs/systems/movement.md`), `CeilingCheck`, `Health` (health; see `docs/systems/combat.md`) and `Head` (`MouseLook`, with the child `ViewStabilizer`, which offsets part of the boat sway in the camera):
  - `Journal`, a page with a `Label3D`;
  - `Camera3D` → `Hands` (`%Hands`) → `CarriedItemModel`;
  - `Camera3D` → `FishingRod` → `Grip` (pivot at the handle) → `Model` (with the `Tip`, the rod's tip), `RodSwing` (the rod's gesture when casting), `FishingHook` (`RigidBody3D`, `top_level`) and `FishingLine` (`top_level`);
  - `Camera3D` → `Interactor` (interaction RayCast);
  - `Camera3D` → `Flashlight` (`flashlight/flashlight.tscn`), the left hand's flashlight, with `Model`, `Beam` (`SpotLight3D`) and `LightStun` (`ShapeCast3D` that stuns);
  - `Camera3D` → `Revolver` (`weapons/revolver.tscn`), the right hand's weapon, with `Aim` (RayCast), `Model` and `MuzzleFlash`.

  First-person player (see `docs/systems/movement.md`). `Player.apply_stats(stats)` applies the card bonuses to the components (`%FishingRod`, `%Revolver`, `%Flashlight`, `Health`). Hands in `docs/systems/hands.md`, journal in `docs/systems/order.md`, rod in `docs/systems/fishing.md` and flashlight in `docs/systems/lighting.md`.
- `boat/boat.tscn` → `Boat` (`Node3D`) → `Hull` and `Cabin` (`CSGCombiner3D` with collision, `world` layer). A 14×5 m greybox boat with the deck at y = 1. The cabin is at the bow, with the door facing the stern. Inside it are the table (CSG box; decision 0011), the `Freezer` (scene `boat/freezer.tscn`, `Interactable`), the `Helm` (scene `boat/helm.tscn`, `Interactable`), the wheel at the center of the front wall, and, on both sides of the door, the `FuelCans` and `SpareBulbs` crates (`SupplyCrate`). On the table is the `BatteryBox`, the flashlight's battery box. The hull goes from y = -3 to 1 so the bottom does not show in the wave troughs (the sea is at y = -0.6). The `Hull` has 4 posts on the railings for the bulbs. The `Boat` is in the `boat_navigation` group, and the child `Navigation` (`BoatNavigation`) builds the navigation mesh on load (decision 0014; see `docs/systems/enemies.md`). The child `Lighting` (`lighting/boat_lighting.tscn`) has the generator at the stern, the 6 bulbs, the emergency lights and the failure draw (see `docs/systems/lighting.md`).
- `night/night.tscn` → `Night` (`Node3D`, generates the order, applies the card bonuses and the difficulty curve (`difficulty`) and ends the night; see `docs/systems/night.md` and `docs/systems/difficulty.md`):
  - `NightClock`, the night's time;
  - `Storm`, the storm drawn for the night, and `StormWeather`, the rain and the lightning (see `docs/systems/storm.md`);
  - `Sky3D` (addon, decision 0016) with `night/sky_environment.tres` and the `SkyDriver`, which drives it by the `NightClock` and the storm: stars, moon, dawn and overcast sky;
  - `Boat`;
  - `WallClock`, the cabin's analog clock, linked to the `NightClock`;
  - `TableNote`, the clients' note on the table (see `docs/systems/run.md`);
  - `Actors`, with everything that freezes at dawn: the `Player`, who starts in the cabin facing the door, the `FishmanSpawner` (`ClimbPoints` and the fishmen created) and the `FlyerSpawner` (storm flyers); see `docs/systems/enemies.md`;
  - `Items`, items dropped on the deck (`DroppedItem`);
  - `OutsideWorld` (`BoatSway`), with `Sea` (the Boujie Water Shader addon's `Ocean` node, with waves; decision 0016), `Water` (`WaterSurface`, the surface physics), `DrownZone` (drowns the player who falls into the sea) and the sky's `Environment` rotating along (`sky_rotation`). Everything outside the boat goes in here (decision 0008; see `docs/systems/sway.md`).

## Autoloads
_None._

## Signals between systems
- `NightClock.dawn_reached` → `Night._on_night_clock_dawn_reached` — freezes `Actors` and the boat's `Lighting` and ends the night.
- `Helm.steered` → `Night._on_helm_steered` — with the order complete, the helm ends the night like dawn.
- `Night.night_finished(order)` → `Run._on_night_night_finished` — dawn (or heading back by the helm), evaluation of the order and next night or run over.
- `DrownZone.player_drowned` → `Night._on_drown_zone_player_drowned` — drowning takes all of the player's health.
- `Player.health.died` → `Night._on_player_health_died` → `Night.player_died` → `Run._on_night_player_died` — death freezes the night and ends the run with "YOU DIED".
- `Run.run_over` and `Run.menu_opened` → `Main._open_menu` — releases the mouse for the card selection and the run over; `Run.menu_closed` → `Main._close_menu` recaptures it.
- `CardSelectionScreen.card_chosen`, `card_replaced`, `refused` and `reroll_requested` → `Run` — the `Run` applies them to the `RunState` and moves on to the night.
- `RunOverScreen.new_run_requested` → `Run.new_run_requested` → `Main._on_run_new_run_requested` — swaps the `Run` for a new one. `RunOverScreen.main_menu_requested` → `Run.main_menu_requested` → `Main._on_run_main_menu_requested` — frees the `Run` and goes back to the menu.
- `PauseMenu.toggle_requested`, `resume_requested` and `quit_requested` → `Run` — pauses, resumes or quits; `Run.quit_to_menu_requested` → `Main` goes back to the menu.
- `MainMenu.new_run_requested`, `upgrades_requested` and `quit_requested` and `UpgradesScreen.back_requested` → `Main`.
- `Storm.strength_changed(strength)` → `Night._on_storm_strength_changed` — the `Night` passes the strength on to the sky (`SkyDriver`), the sway, the weather (`StormWeather`) and the maintenance failures.
- `NightOrder.changed` → `Journal._refresh` — the journal rewrites its text on each delivery. The connection is made in `Journal.display()`, which the `Night` calls through `Player.journal`.
- `Freezer.fish_stored(fish, amount)` → `Night._on_freezer_fish_stored` — delivers the fish to the order.
- `Hands.item_dropped(item, amount, at)` → `Night._on_hands_item_dropped` — creates the item on the deck, in `Items`.
- `Generator.running_changed(running)` → `BoatLighting._on_generator_running_changed` — bulb power, emergency light and light level.
- `Bulb.changed` → `BoatLighting._refresh_light_level` — a bulb burned out or was replaced.
- `BoatLighting.light_level_changed(level)` → `FishmanSpawner._on_lighting_light_level_changed` — with the light back, the fishmen flee. The spawner also reads `light_level` every frame for the spawn interval.
- `Fishman.removed` → `FishmanSpawner._on_fishman_removed` — frees the slot of the fishman that fled or died.
- `Storm.started` and `Storm.ended` → `FlyerSpawner` — flyers only during the storm. `Flyer.removed` → `FlyerSpawner._on_flyer_removed`.
- `Hands.changed` → `FishingRod._on_hands_changed` and `Revolver._on_hands_changed` — each tool only shows up ready in the hand; the rod cancels the fishing and the revolver the reload when they leave the hand.
- `FishingAttempt.state_changed(state)` → `FishingRod._on_attempt_state_changed` — hook, meter, messages, reel and fish to the hands.
- `FishingHook.landed(position)` → `FishingRod._on_hook_landed` — starts the wait for the bite, with the distance from the player to where the hook touched the water. `FishingHook.landed_on_boat` → `FishingRod._on_hook_landed_on_boat` and `FishingHook.lost` → `FishingRod._on_hook_lost` — the cast is cancelled, each one with its own message.
- `FishingFight.check_finished(hit)` → `FishingRod._on_fight_check_finished` — the hook comes closer with each QTE. `FishingRod.look_requested(point)` → `MouseLook.turn_towards` — the camera turns to the hook on the hook set.

### `HudEvents` channel (`ui/hud/hud_events.tres`, decision 0012)
Presentation only, from the world to the `Hud`. The emitters and the `Hud` receive the `.tres` through `@export`.
- `prompt_changed(text)` — action available on what is under the crosshair; empty text hides it. The `Hud` adds "[E]".
- `hold_progress_changed(ratio)` — progress of the action that requires holding E; 0 hides the `HoldBar`.
- `hint_requested(text, seconds)` — message at the bottom of the screen; with `seconds` 0, it stays until the next one.
- `bait_changed(bait_name)` — current bait.
- `cast_meter_started(meter)` and `cast_meter_finished` — the `CastMeterView` draws the cast's power meter, reading the model while it lasts.
- `fight_started(fight)` and `fight_finished` — the `FightView` draws the QTE wheel and the reel's points, reading the model while it lasts.
- `note_opened(text)` and `note_closed` — the `NotePanel` shows the table note.
- `health_changed(current, maximum)` and `player_damaged` — the player's health in the `Health` bar and the `DamageFlash` flash; emitted by the player's `Health`.
- `ammo_changed(loaded, capacity, reloading)` — the revolver's ammo in the `Ammo` label.
- `battery_changed(ratio)` — the flashlight's charge in the `Battery` bar; the `Flashlight` only emits when the whole percentage changes.

## Input map
| Action | Keys | Use |
|---|---|---|
| `move_forward`, `move_back`, `move_left`, `move_right` | WASD (physical key) and arrows | Player movement |
| `jump` | Space | Jumps (only from the ground, standing) |
| `sprint` | Shift (physical key) | Sprints, held, walking forward |
| `crouch` | C or Ctrl (physical key) | Crouches, held |
| `toggle_journal` | Tab | Opens and closes the journal (handled by `Hands`) |
| `drop_item` | G | Drops the carried item on the deck |
| `primary_action` | Left button | With the rod: open the meter, cast (second click), set the hook and hit the reel's QTEs. With the revolver: shoot |
| `secondary_action` | Right button | Reel in the line (including in the meter) or give up on the fish |
| `cycle_bait` | Q | Switch the bait (with the line out of the water) |
| `interact` | E | Interact with what is under the crosshair; some actions require holding |
| `toggle_flashlight` | F (physical key) | Turns the flashlight on and off |
| `equip_rod`, `equip_revolver` | 1, 2 (physical key) | Switches the right hand's tool (handled by `Hands`) |
| `reload` | R (physical key) | Reloads the revolver |
| `pause` | Esc | Opens and closes the pause menu during the night (handled by `PauseMenu`) |

## Collision layers
- 1 — `world` — boat and scenery / detected by the player.
- 2 — `player` — player / collides with `world` and `enemy`; the fishmen collide with it.
- 3 — `interactable` — objects the player interacts with / detected by the interaction crosshair (M2).
- 4 — `water` — sea surface / detected by the rod's aim and by the bobber (M2).
- 5 — `enemy` — enemy bodies / the `Fishman` collides with `world`, `player` and `enemy`; the `Flyer` only with `world`.
- 6 — `hurtbox` — areas that take shots (the enemies' `Hurtbox`) / detected by the revolver's aim.
- 7 — `light_sensor` — areas that sense the flashlight (`LightSensor` on the fishman's face) / detected by `LightStun`.

The masks of these layers are in `config/physics_layers.gd` (`PhysicsLayers`), for the ray queries.
