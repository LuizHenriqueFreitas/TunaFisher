# 0014 — Enemy navigation through a mesh built on load

- **Date**: 2026-11
- **Status**: accepted

## Context
The fishman (M5) chases the player across the whole boat, inside the cabin included, which has only a 1 m door. Walking in a straight line to the player would leave it stuck on the walls. The boat is still a CSG greybox and will become an asset in M9.

## Decision
- A `NavigationRegion3D` (`BoatNavigation`, child of the `Boat`) builds the navigation mesh when the night loads, one frame after `_ready`, from the static bodies of the `boat_navigation` group (the `Boat` itself and its children).
- The enemies use `NavigationAgent3D` on that mesh.
- The navigation cell size is 0.1 m (`navigation/3d/default_cell_size` and `default_cell_height` in `project.godot`, equal to the mesh's), so the door stays passable after subtracting the agent's radius (0.3 m).

## Alternatives discarded
- **Chasing in a straight line**: simple, but does not get through the cabin door.
- **A mesh written by hand or saved to a `.tres` by a script**: fast to load, but it would need to be redone by hand with each change to the boat, and M9 replaces all the geometry.

## Consequences
- Changes to the boat enter the navigation with no extra step: the static body just has to be in the `Boat`.
- While the boat is CSG, Godot warns in the console, every night, that it read the CSG shapes' rendered meshes to build the navigation. The warning goes away when the boat becomes an asset with collision shapes (M9).
- The build happens during the black screen at the start of the night, so a short hitch does not show.
- All future navigation in the project inherits the 0.1 m cell.
