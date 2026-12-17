# Combat

## Purpose
Give the player health and means to defend themselves from the enemies. Death ends the run.

## Components
- `components/health_state.gd`: `HealthState` (`RefCounted`), pure rules for damage, death and regeneration.
- `components/health.gd`: `Health`, health component used by the player and by the enemies. Emits `changed(current, maximum)`, `damaged(amount)` and `died`. With `hud_events` set (only on the player), it announces the health (`health_changed`) and the damage (`player_damaged`) on the HUD.
- `player/player.tscn`: the `Player`'s `Health` child has 100 health, regenerates 5 per second and waits 5 s. It is public in `Player.health`.
- `ui/hud/damage_flash.gd`: `DamageFlash`, a red flash over the whole screen on each hit. The HUD's `Health` bar shows the health.
- `components/hurtbox.gd`: `Hurtbox` (`Area3D` on the `hurtbox` layer), where the shots hit. Passes the damage on to the `Health` linked through `@export` and emits `hit(amount)`. The player has no `Hurtbox`: the enemies deal damage directly to their `Health`.
- `weapons/revolver_state.gd`: `RevolverState` (`RefCounted`), rules for ammo, fire rate and reload.
- `weapons/revolver.tscn` / `revolver.gd`: `Revolver`, child of the player's `Camera3D`. `Aim` is a 40 m RayCast at the center of the screen, on the `world` and `hurtbox` layers and with areas on. A greybox `Model` on the right, with `MuzzleFlash` (a brief light on the shot) and recoil. The ammo goes to the HUD (`ammo_changed`).

## Rules
- Player health: 100. After 5 s without taking damage, it regenerates 5 per second up to the maximum. Each hit restarts the wait.
- The regeneration only counts the part of the time step that is already past the wait, so it does not depend on the frame rate.
- Health does not go below zero, death happens only once and damage after it is ignored. Enemies do not regenerate (rate 0).
- The player's death ends the run at once (see `docs/systems/run.md`).
- Revolver (only with it in hand: key 2, see `docs/systems/hands.md`):
  - 6 rounds in the cylinder, 25 damage per shot, at least 0.35 s between shots, one shot per click;
  - instant shot through the aim at the center of the screen: it hits the first `Hurtbox` before a wall;
  - R reloads in 2 s and always fills the cylinder (infinite reserve). Shooting without a round starts the reload. It does not shoot while reloading;
  - putting the revolver away interrupts the reload, and the rounds in the cylinder stay;
  - the HUD shows "Ammo: N/6" or "Reloading...".

## Tests
- `test/unit/health_state_test.gd`: starts full, damage down to zero, single death, invalid damage ignored, regeneration wait, limit at the maximum, new damage restarts the wait, zero rate and dead do not regenerate.
- `test/unit/revolver_state_test.gd`: starts full, a shot spends a round, fire rate, empty cylinder does not shoot, reload takes its time and fills, full does not reload, does not shoot while reloading, cancelling the reload keeps the rounds.
- `test/scenes/revolver_test.gd`: with the revolver in hand, three clicks kill a 75-health test target under the aim.
- Checked with a screenshot: health bar after damage, revolver in hand with the ammo on the HUD and the death screen.
