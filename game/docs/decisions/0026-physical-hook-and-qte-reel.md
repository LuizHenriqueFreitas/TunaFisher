# 0026 — Physical hook, simulated line and reel through wheel QTEs

- **Date**: 2026-12
- **Status**: accepted; the hook physics, the maximum range and the cancellation on touch were superseded by decision 0027

## Context
The MVP's fishing threw the bobber to the point of the water the crosshair hit, had a bobber that only followed the water's height and a bar minigame ("hold so the fish stays inside the bar"). The post-MVP V1 batch asks for a cast with power, a hook and a line with real physics and a reel in which the player does almost nothing, interrupted by QTEs that depend on the fish's level.

## Decision
- **Cast by power meter**: the first click opens a meter that rises and falls; the second locks the power. The power only defines the hook's speed; the angle is fixed (30°) and looking up or down does not change the arc. The distance reached shortens the wait for the bite.
- **The hook as a `RigidBody3D`** (`FishingHook`), with the math in pure functions (`HookRules`): engine gravity, collision with the boat, spring and drag in the water and the line's limit. The water's height comes from a ray on the `water` layer, as the bobber already did, so it follows the waves and the sway.
- **The line as a pure Verlet rope** (`RopeSimulation`), visual only: pinned at the rod's tip and at the hook, with a floor at the sea's height. What limits the hook is the line's spring in `HookRules`, not the rope.
- **Reel through wheel QTEs** (`FishingFight`, `SkillCheck`, `FightRules`): no hook set message; the rod pulls back, the camera turns to the hook (`MouseLook.turn_towards`) and is free. The player waits, and QTEs show up in which they click when the marker is in the zone. The fish's level defines the number, the speed and the size of the zone; the fishing power enlarges the zone.
- **Win and loss**: the fish escapes as soon as the misses exceed the hits; with all QTEs resolved without that, it is caught. Missing the first QTE always loses the fish.
- The bar minigame (`FishingMinigame`, `FishingMinigameView`) and the `Bobber` leave, together with `swim_speed` and `direction_changes_per_second` from `FishData`.

## Alternatives discarded
- **A hook with a manual integrator, without `RigidBody3D`**: more predictable, but it loses the collision with the deck and the cabin that Jolt gives for free.
- **The rope as a chain of `RigidBody3D` with joints**: "real" rope physics, but unstable and expensive; the pure Verlet rope is stable and testable.
- **Keeping the bar minigame and adding the QTEs**: the reel would be long and have two difficulty systems to tune.

## Consequences
Everything that is a rule ended up in tested pure classes (`CastMeter`, `CastRules`, `HookRules`, `RopeSimulation`, `SkillCheck`, `FightRules`, `FishingFight`), and the nodes only read the world and apply the result. Game feel values (power, range, rhythm of the QTEs, hit zone) are constants and `@export` and can only be tuned by playing. The Verlet rope gives a little even when taut (the iterative relaxation is not perfect). The rule "misses never exceed hits" makes the first QTE worth the fish; if that turns out too hard, the adjustment is in `FishingFight._resolve_check`.
