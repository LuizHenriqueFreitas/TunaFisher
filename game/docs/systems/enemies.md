# Enemies

## Purpose
Threaten the player: the fishman when the boat goes dark and the flyer during the storm.

## Fishman
### Components
- `enemies/fishman/fishman_brain.gd`: `FishmanBrain` (`RefCounted`), the pure state machine: `CLIMBING`, `CHASING`, `WINDING_UP`, `RECOVERING`, `STUNNED`, `FLEEING` and `DEAD`. Emits `state_changed(state)` and `attack_landed`.
- `enemies/fishman/fishman.tscn` / `fishman.gd`: `Fishman` (`CharacterBody3D`, `enemy` layer, collides with `world`, `player` and `enemy`). A dark greybox body with unshaded greenish-yellow eyes, which show in the dark. Children:
  - `Health` (75, no regeneration);
  - `Hurtbox` (`hurtbox` layer), where the revolver hits;
  - `LightSensor` (`components/light_sensor.gd`, `light_sensor` layer), a 0.3 m sphere on the face that the flashlight looks for. The `lit` signal calls `Fishman.stun()`;
  - `NavigationAgent3D` (0.3 m radius), which follows the boat's mesh.

  The node moves, turns to the target, applies the blow's damage and handles the visuals: leans back in the wind-up, closes its eyes when stunned, falls when it dies.
- `enemies/spawn_rules.gd`: `SpawnRules`, pure rules for the darkness and the interval between spawns.
- `enemies/fishman_spawner.gd`: `FishmanSpawner`, inside `Actors` in the `Night` (freezes at dawn). The `ClimbPoints/*` children are 6 `Marker3D` on the open deck, 3 per railing, with the +Z axis pointing to the sea. The `Night` calls `start(lighting, player, player.health)`.

### Rules
- Spawning: with the light level below 0.5 (`light_threshold`), a fishman climbs aboard at each interval:
  - from 20 s just below the threshold down to 6 s in total darkness, varying linearly with the darkness `(threshold - light) / threshold`;
  - the timer resets whenever the light goes back to the threshold;
  - at most 3 aboard (`max_alive`). The point is drawn among those 2 m or more from the player.
- Climb: 1.5 s, coming out of the water, going over the railing and landing on the point, without collision until it steps on the deck.
- Chase: at 2.6 m/s along the navigation mesh, recalculating the path every 0.2 s. It chases the player across the whole boat, inside the cabin included.
- Blow: at 1.4 m from the player, it winds up for 0.6 s (leaning back). It only hits, with 20 damage directly to the player's `Health`, if the player is still within 1.4 m. Then it waits 1 s and goes back to chasing.
- Stun: the lit flashlight with the face in the beam (`LightStun`, up to 8 m, with no wall in the way; see `docs/systems/lighting.md`) calls `stun()`. It stays still for 1 s with its eyes off, and the blow's wind-up is interrupted. Then it is immune for 2 s. It does not apply while climbing, fleeing, dead or already stunned.
- Flight: when the light goes back to the threshold, everyone aboard flees at 3.5 m/s to the nearest climb point and jumps into the sea. Whoever was climbing goes back down the same railing. The flight does not turn back.
- Death: 75 health (3 revolver shots). Falls backwards in 0.6 s and disappears; the fallen body does not block shots and is not found by the flashlight.

## Flyer (storm)
### Components
- `enemies/flyer/flyer_brain.gd`: `FlyerBrain` (`RefCounted`), the pure state machine: `ARRIVING`, `CIRCLING`, `WARNING`, `DIVING`, `RETURNING`, `LEAVING` and `DEAD`, plus the target (`Target`: `NONE`, `PLAYER`, `BULB`) and `pick_target()`.
- `enemies/flyer/flyer.tscn` / `flyer.gd`: `Flyer` (`CharacterBody3D` in free flight, `enemy` layer, collides only with `world`). A greybox body with flapping wings and unshaded red eyes. It has `Health` (50) and `Hurtbox`; it has no `LightSensor`, so the flashlight does not affect it.
- `enemies/flyer_spawner.gd`: `FlyerSpawner`, inside `Actors` (freezes at dawn). The `Night` calls `start(storm, lighting, player, player.health)`, and it listens to `Storm.started` and `Storm.ended`. The bulbs come from `BoatLighting.bulbs()`.

### Rules
- Spawning: only during the storm. The first one arrives 4 s after the start and the next ones every 12 s, at most 2 at the same time. Each one arrives from a point drawn 25 m from the boat and 10 m high, over the sea.
- Flight: circles the boat in a 7 m radius circle at 6 m high, at 5 m/s, for 3 to 6 s (drawn).
- Target, at the end of the circle: the player or a good bulb, as long as a ray from the flyer to them does not hit a wall (`world` layer).
  - With both in sight, it is half and half (`player_chance`); with neither, it keeps circling.
  - The cabin protects the player and the ceiling bulb.
- Warning: 0.6 s still in the air, facing the target, with its eyes doubling in size.
- Dive at 9 m/s to where the target was at the end of the warning, so whoever moves escapes:
  - on the player: 15 damage if their head is still within 1.2 m of the point;
  - on the bulb: it burns out (`Bulb.burn_out()`).

  A dive that does not arrive within 3 s (it hit a wall) ends anyway. Then it climbs back to the circle and repeats.
- End of the storm: they all leave, climbing and moving away from the boat, and disappear at 40 m.
- Death: 50 health (2 revolver shots). Falls without collision and disappears in 1.5 s.

## Difficulty
- Each night, the spawn intervals get shorter and both enemies' health and damage increase (`set_difficulty` on the spawners and `strengthen` on each enemy created; see `docs/systems/difficulty.md`).

## Navigation (decision 0014)
- `boat/boat_navigation.gd`: `BoatNavigation` (`NavigationRegion3D`), the `Boat`'s `Navigation` child. One frame after `_ready` it builds the mesh from the static bodies of the `boat_navigation` group (the `Boat` and all its children: hull, cabin, freezer, crates and generator) and emits `baked`.
- Mesh: 0.1 m cell, agent 1.8 m tall with a 0.3 m radius, maximum step of 0.3 m. The deck, the cabin's interior and the door between them are connected. The tops of the railings, the cabin roof and the table top become loose islands, with no path to them.
- While the boat is CSG, the console shows every night a warning that the build read the CSG shapes' rendered meshes. It is expected (see the decision).

## Signals
- `BoatLighting.light_level_changed(level)` → `FishmanSpawner._on_lighting_light_level_changed`: at the threshold or above, sends everyone fleeing.
- `FishmanBrain.state_changed` → `Fishman._on_brain_state_changed`; `FishmanBrain.attack_landed` → `Fishman._on_brain_attack_landed`.
- `Health.died` (the fishman's) → `FishmanBrain.kill`.
- `LightSensor.lit` → `Fishman.stun` → `FishmanBrain.stun`.
- `Fishman.removed` → `FishmanSpawner._on_fishman_removed`: frees the slot.
- `Storm.started` and `Storm.ended` → `FlyerSpawner`: turns the spawning on and, at the end, sends the flyers away.
- `FlyerBrain.state_changed` → `Flyer._on_brain_state_changed`; `Health.died` (the flyer's) → `FlyerBrain.kill`.
- `Flyer.removed` → `FlyerSpawner._on_flyer_removed`: frees the slot.

## Tests
- `test/unit/spawn_rules_test.gd`: nothing at the threshold or above, minimum in total darkness, almost the maximum just below the threshold, a shorter interval the darker it is, darkness from 0 to 1.
- `test/unit/fishman_brain_test.gd`: climbs and chases, winds up when close, hits if the target is still close, misses if it moved away, recovers and goes back, the stun interrupts the wind-up and lasts the right time, immunity, no stun while climbing or fleeing, flees with the light, dead ignores everything.
- `test/unit/flyer_brain_test.gd`: arrives and circles, circles before warning, with no target in sight keeps circling, dives after the warning, returns and circles again, choice of the target in sight and in the draw, leaves from any state, dead ignores everything.
- `test/scenes/flyer_test.gd`: a flyer arrives, circles, warns and dives at the player standing still on the open deck, taking health.
- `test/scenes/boat_navigation_test.gd`: after the mesh is built, there is a path from the open deck to inside the cabin, and it goes through the door opening.
- `test/scenes/fishman_chase_test.gd`: a fishman starts in the water, outside the hull, climbs over the railing, crosses the deck and the door and takes health from the player inside the cabin.
- `test/scenes/flashlight_stun_test.gd`: with the lit flashlight pointed at its face, the fishman coming along the deck gets stunned.
- Checked with a screenshot: fishman climbing over the railing, approaching on the dark deck with glowing eyes and stunned with its eyes off under the flashlight; flyer circling over the boat in the rain and in the warning, with big eyes.
