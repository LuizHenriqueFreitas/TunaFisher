# Boat sway

## Purpose
Give the feeling of being on a rocking boat without moving the boat in the physics (decision 0008).

## Components
- `night/boat_sway.gd`: `BoatSway`, script of the night scene's `OutsideWorld` node. Turns its own node (the sea and whatever else is outside the boat) by the inverse of the sway and applies the same rotation to `Environment.sky_rotation` (the `night/sky_environment.tres`, the same as the `Sky3D`'s).
- `night/sway_rules.gd`: `SwayRules.angles()`, a pure rule that returns the pitch (x) and roll (z) angles for an instant, and `view_tilt()` and `to_local()`, which calculate the player's compensation.
- `player/view_stabilizer.gd`: `ViewStabilizer` (child of `Head`), the player's head trying to stay upright. It receives the sway from `BoatSway` and asks `MouseLook` to tilt the camera.

## Rules
- Everything is `@export` on `BoatSway` ("Boat movement" group). Defaults, which are estimates to validate by playing: pitch of 0.8° with a 6.5 s period and roll of 1.5° with a 5 s period (the hull has a 5 m beam, and the British rule MGN 503 asks for a roll period in seconds less than or equal to the beam in meters). The different periods avoid a mechanical motion.
- `sea_level` (-0.6 m) is the sea's height relative to the boat's origin: the `OutsideWorld` sits at that height and turns around it, like the boat turning around the waterline. The deck is at y = 1, so the freeboard is 1.6 m. The hull goes from y = -3 to 1 so the bottom does not show in the wave troughs. The `Night` passes `sea_level` on to the `FishmanSpawner`, so the fishmen climb up from the water.
- `intensity` multiplies both amplitudes: 1 is the normal sway. The storm takes the multiplier up to `storm_intensity` (3) by its strength (`set_storm_strength`), changing only the amplitude so the motion does not jump (see `docs/systems/storm.md`).
- Player stabilization (`ViewStabilizer.compensation`, 0 to 1, default 0.5): the camera turns that fraction of the same angle as the outside world, so the world appears turned by (1 − compensation) times the sway and the boat's interior, attached to it, by compensation times the sway. 0 leaves the camera attached to the boat; 1 leaves the sea and the sky still on screen. The calculation is done in the boat's frame and converted to the `Head`'s (`SwayRules.to_local`), so it holds for any look direction. The outside world, the moon and the horizon are never changed by this: they always turn as a whole with the sea. The compensation does not scale with the storm, so in it the interior tilts more. It is a design choice (there is no canonical method in the games researched) and depends on tuning by playing.
- The sway is visual only: it does not push the player or the boat's objects.
- Everything outside the boat has to be a child of `OutsideWorld`, otherwise it does not sway with the sea.

## Signals
- `BoatSway.sway_changed(angles)`: the current sway (radians, x = pitch, z = roll), every frame.

## Tests
- `test/unit/sway_rules_test.gd`: angles within the amplitude, zero intensity leaves everything still, each axis repeats after its period and a non-positive period leaves the axis still.
- Also in `sway_rules_test.gd`: without compensation nothing changes, compensation 1 cancels the world's rotation in the camera, partial compensation leaves (1 − k) of the angle, the value is limited to 0 and 1 and `to_local` keeps the rotation axis for any look direction.
- `test/scenes/view_stabilizer_test.gd`: with compensation 1, an exaggerated sway and the player looking to the side, the outside world appears without tilt to the camera.
- The alignment between the sky and the sea was checked visually with an exaggerated sway (6×), because a unit test cannot cover it.
