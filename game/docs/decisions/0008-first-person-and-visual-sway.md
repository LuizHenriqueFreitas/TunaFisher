# 0008 — First person and visual boat sway

- **Date**: 2026-11
- **Status**: accepted (open to review after playing)

## Context
The game is in first person (concept 1 in `notes/`). The boat needs to sway with the waves, but the player walks on it, and enemies climb aboard and fly around it. In Godot, a `CharacterBody3D` on a rotating platform jitters and slides, and the problem repeats for each enemy.

## Decision
- First-person camera.
- The boat stays still in the physics. Player, enemies and the boat's objects live in that static frame.
- The sway is visual: the "outside world" (sea, moon, moonlight) turns by the inverse of the sway, and the sky follows through `Environment.sky_rotation`. For whoever is aboard, the horizon tilts and the water rises and falls on the hull, as on a real boat.
- The sway disturbs the view, but does not push the player. The strength is adjustable (the storm increases it).
- The outside world, sky and moon included, always turns as a whole: with the camera attached to the boat, that is what the physics gives, and moving only the sky would separate it from the horizon. The player tries to stay upright through a partial compensation in the camera (`ViewStabilizer`), which does not alter the outside world.

## Alternatives discarded
- **A physical boat really moving**: jitter and sliding of the character and the enemies, unstable collisions.
- **Tilting only the camera**: the boat would tilt together with the horizon on screen, which does not look like a boat's sway seen from inside.

## Consequences
Everything outside the boat (sea, moon, distant objects) has to sit inside the node that receives the sway. If the sway has to affect gameplay (sliding, losing balance), that comes in as a force applied to the player, without changing the frame.
