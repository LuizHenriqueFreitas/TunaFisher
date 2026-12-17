# 0027 — Hook physics by formulas, without a maximum range

- **Date**: 2026-12
- **Status**: accepted; the cast's speed range was superseded by decision 0029; supersedes, in decision 0026, the hook's physics in the water (spring and linear drag), the cast's maximum range and the cancellation on the first touch on the boat

## Context
The hook of decision 0026 used a spring and a linear drag in the water, a maximum range of 32 m (which gave the ratio for the wait for the bite) and cancelled the cast on the first touch on anything of the boat. The player asked that the hook can be cast in any direction, that the distance be only where it lands in the water (the meter's power does not count), that there be no range limit and that the behavior use real formulas.

## Decision
- **Formulas in `HookRules`**: the hook is a sphere (the bobber, radius 0.08 m, mass 0.2 kg). In the air, quadratic drag, ½·ρ·Cd·A·v². In the water, Archimedes' buoyancy over the volume of the submerged cap and quadratic drag over the submerged area (the side in the horizontal, the waterline circle in the vertical). Densities of 1.2 kg/m³ (air) and 1025 kg/m³ (sea), Cd of 0.47 (sphere). The water's drag coefficient is not tuned: with the real density the hook loses almost all its speed within a few centimeters, like a real bobber.
- **Drag integrated implicitly**, v / (1 + c·|v|·dt): in the water the coefficient reaches dozens of 1/m and the explicit step would become unstable.
- **No maximum range**: the distance comes from the speed (20 to 40 m/s on the meter), the fixed 30° angle, gravity and the air drag. `continuous_cd` keeps the fast hook from going through the 0.15 m railing.
- **Wait for the bite by the real distance**: multiplier 1 / (1 + d / d½), with d½ = 30 m and a floor of 0.2, over the horizontal distance between the player and the point where the hook touched the water. The meter's power only defines the exit speed.
- **Cancellation only when settling on the boat**: hitting something of the boat does not cancel; the hook bounces and keeps falling. The cast is only lost if the hook stays in contact with the boat and still (less than 0.5 m/s) for 0.6 s without having found the sea, or if it does not land within 10 s.

## Alternatives discarded
- **A water drag coefficient tuned so the hook glides**: the hook would glide a few meters, but the behavior would stop being the formulas'; the player preferred the correct one.
- **Cancelling the cast before the flight if the crosshair does not point at the water**: takes the fun out of the physical hook and forbids casting up or toward the horizon.

## Consequences
Game feel values (maximum speed, `d½`, the multiplier's floor, the bite's force) are `@export` and are tuned by playing. With the real density, the entry into the water is abrupt and the bobber settles almost at the point where it touched. The real range saturates with speed because of the air drag: 20 m/s gives about 23 m and 40 m/s, about 46 m, and doubling the speed does not double the distance.
