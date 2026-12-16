# 0029 — Cast by rod swing, as with a reel

- **Date**: 2026-12
- **Status**: accepted; supersedes, in decision 0027, the cast's speed range (20 to 40 m/s)

## Context
When playing, the cast had three bugs: the double click (minimum power) went farther than the maximum power, the hook left sideways and sometimes appeared on the floor. The cause was a single one: `launch()` moved the `RigidBody3D` through the node, and the engine sometimes restored the old position before receiving the new one, so the hook left from where it had been stowed, with the new velocity. Besides, the minimum power already cast to about 25 m, so there was no weak cast. The developer asked that the cast follow the real gesture of a reel: the angler raises the rod backwards, swings it forward, and the hook leaves the tip when the rod stops in front, in a smooth parabola, the farther the greater the power.

## Decision
- **The rod's gesture** (`RodSwing`, visual only): the first click raises the rod 80° backwards (0.25 s) while the meter runs; the second locks the power and swings forward to rest (0.18 s). The hook leaves at the end of the swing, not on the click.
- **Always leaving from the rod's tip**: the launch is applied to the body in `_integrate_forces`, inside the physics step. If the rod (attached to the camera, without collision) went through a wall, the hook leaves 0.1 m before it, on the way from the eye to the tip.
- **Speed of 6 to 40 m/s** from the meter's power: at 30°, about 6 m with the minimum power and about 47 m with the maximum. The 30° angle and the horizontal direction of the gaze stay as in 0027.

## Alternatives discarded
- **Teleporting through `PhysicsServer3D.body_set_state` in `launch()`**: it fixed it in the probe, but still depends on when the input arrives relative to the physics step; `_integrate_forces` is the path Godot recommends for changing the body's state.
- **The rod's tilt following the meter**: the meter rises and falls nonstop, and the rod would keep swaying; the rod stays still, raised.

## Consequences
The hook leaves about 0.2 s after the click, the swing's time; the durations and the raised angle are `@export` on `RodSwing` and are tuned by playing. With the rod raised, it leaves the field of view almost entirely, because it is attached to the camera.
