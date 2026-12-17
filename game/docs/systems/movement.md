# Movement

## Purpose
Walk and look in first person on the boat's deck and in its cabin.

## Components
- `player/player.tscn`: `Player` (`CharacterBody3D`) → `CollisionShape3D` (1.8 m capsule), `Head` (`MouseLook`, at 1.6 m) → `ViewStabilizer` and `Camera3D`.
- `player/player.gd`: reads the input, calculates the horizontal velocity with `MovementRules` (on the ground or in the air), applies its own gravity and calls `move_and_slide`.
- `player/mouse_look.gd`: turns the `Head` horizontally and the camera vertically. The body never turns. `turn_towards(point, seconds)` turns smoothly until looking at a point in the world (used on the hook set); during the turn the mouse is ignored. It also receives from the `ViewStabilizer` the tilt that offsets the boat's sway and applies it only to the camera, never to the `Head`, so the walking direction stays on the deck's plane (see `docs/systems/sway.md`).
- `player/view_stabilizer.gd`: `ViewStabilizer`, the sway compensation (`@export compensation`, 0 to 1).
- `player/movement_rules.gd`: pure movement rules in the Source model: friction, acceleration on the ground and in the air, and jump speed from the height.
- `player/stance_rules.gd`: `StanceRules`, pure rules for the stance (standing, sprinting or crouching), the speed multiplier and the capsule's height.
- `player/player_stance.gd`: `PlayerStance` (`Player/Stance`), applies the stance. Changes the capsule's height (1.8 m standing, 1.1 m crouching, feet fixed on the ground) and the eye height on the `Head` with smoothing, and uses the `CeilingCheck` (`ShapeCast3D`) to not stand up with a ceiling above. Duplicates the capsule in `_ready`, because the scene's sub-resource is shared between instances.

## Rules
- Half-Life 2's model and values (decision 0028), all `@export` on the `Player` ("Movement (Source)" group):
  - on the ground, friction 4 (`friction`) with a floor of 2.54 m/s (`stop_speed`) and acceleration 10 (`ground_acceleration`, times the desired speed per second). It reaches the maximum speed in about 0.12 s, reverses in about 0.17 s and stops in about 0.33 s when releasing the keys;
  - in the air, no friction, acceleration 10 (`air_acceleration`) and the input only takes the velocity in its own direction up to 0.76 m/s (`air_speed_cap`): it brakes the momentum, but gains no new speed;
  - its own gravity of 15.24 m/s² (`gravity`); the project's (9.8) still moves the hook and the other bodies.
- Walking speed of 3.5 m/s (`walk_speed`).
- Diagonal input does not walk faster: the desired direction is limited to length 1.
- Jump (Space): 0.53 m high (`jump_height`; leaves at 4.03 m/s and stays 0.53 s in the air), only from the ground and only standing. It does not clear the 1.1 m railing; the boat's model is going to change, and the jump was not calibrated for that.
- Sprint (hold Shift): ×1.6 the speed, only standing and with forward input. Crouch (hold C or Ctrl): ×0.5 and beats the sprint; it only stands up with 0.7 m free above (`CeilingCheck`). The multipliers and the heights are `@export` on `PlayerStance`.
- The stance only changes on the ground: in the air it neither crouches nor stands up, and whoever holds crouch crouches on landing.
- Mouse: 0.15° per pixel and vertical look limited to ±85° (`@export` on `MouseLook`). Uses `screen_relative` so it does not depend on the `SubViewport`'s scale (decision 0009). It only turns with the mouse captured.

## Signals
None.

## Tests
- `test/unit/movement_rules_test.gd`: acceleration, limit and time to the maximum speed, diagonal, stop by friction, linear friction below `stop_speed`, reversing faster than stopping, large `delta`, vertical component ignored, momentum and limit in the air, and jump height.
- `test/unit/stance_rules_test.gd`: default stance, sprint only walking forward, crouch beats sprint, does not stand up without room, neither crouches nor stands up in the air, multiplier and height per stance, and height without overshooting the target.
- `test/scenes/player_movement_test.gd`: holding `move_forward` for 1 s takes the player forward within a range of 2 to 4.5 m, without leaving the ground; sprinting goes farther; the jump rises 0.4 to 0.65 m and comes back to the ground; crouching in the air does not lower the eyes, and holding it on landing crouches; crouching lowers the eyes and releasing restores them.
