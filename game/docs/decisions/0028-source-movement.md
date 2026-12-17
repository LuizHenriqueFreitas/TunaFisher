# 0028 — Player movement in the Source model, with Half-Life 2's values

- **Date**: 2026-12
- **Status**: accepted

## Context
The movement approached the target speed linearly (acceleration of 20 m/s² and braking of 25 m/s²), with full control in the air and the project's gravity (9.8 m/s²). When playing, the change of direction felt slow (reversing took 0.35 s), the jump felt floaty and crouching in the air dropped the camera. The developer asked for values from an already validated game, so as not to calibrate by trial and error.

## Decision
- **The Source engine's model** in `MovementRules`: on the ground, friction (loses `friction` × the speed per second, never less than `friction` × `stop_speed`) and then acceleration proportional to the desired speed, without exceeding it in the input's direction; in the air, no friction, and the input only takes the velocity in its own direction up to `air_speed_cap`.
- **Half-Life 2's values**, converted with 1 unit = 1 inch (Valve's conversion): gravity 15.24 m/s² (`sv_gravity` 600), a 0.53 m jump (21 inches; leaves at 4.03 m/s), `sv_accelerate` 10, `sv_friction` 4, `sv_stopspeed` 2.54 m/s, `sv_airaccelerate` 10 and an air limit of 0.76 m/s (30 units). All of them are `@export` on the `Player`.
- **The player's own gravity**: the project's stays at 9.8, because it moves the hook and the other bodies.
- **Our own speeds**: walking at 3.5 m/s and sprint ×1.6, close to Half-Life 2's (3.8 m/s and ×1.68), and crouched ×0.5.
- **Stance locked in the air**: it neither crouches nor stands up off the ground; whoever holds crouch crouches on landing.

## Alternatives discarded
- **CS:GO's values**: converted, they walk at 6.3 m/s and jump 1.45 m, which would clear the 1.1 m railing and throw the player into the sea.
- **Source's crouch in the air (tucks the legs)**: the feet would rise to about 1.23 m, above the railing.

## Consequences
Reversing direction takes about 0.17 s, but stopping when releasing the keys takes about 0.33 s (before, 0.14 s): it is Half-Life 2's short slide. If it bothers, a higher `friction` shortens the stop. In the air, pulling back brakes the momentum, but gains no new speed. The jump rises 0.53 m and lasts 0.53 s.
