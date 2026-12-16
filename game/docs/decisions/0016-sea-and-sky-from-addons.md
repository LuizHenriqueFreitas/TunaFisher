# 0016 — Sea and sky from addons, as a provisional solution

- **Date**: 2026-11
- **Status**: accepted, provisional

## Context
Until M8, the sky was a `ProceduralSkyMaterial` with palettes of our own and a moonlight, and the sea was a dark plane. The scope asks for a moon and stars that move, a sky that closes up in the storm and brightens at dawn, and an animated sea. The developer expects to change the whole aesthetic of the game after the MVP, so sea and sky are a temporary solution and should cost little.

## Decision
- The sky comes from the **Sky3D** addon (MIT): sun, moon with phases, stars, clouds and fog. The addon's own clock stays off; the time comes from the `NightClock` (23:00 to 06:00), and the storm changes the clouds and the fog.
- The sea comes from the **Boujie Water Shader** addon (MIT): Gerstner waves in a shader, without a compute shader. The water physics is still the `Water`'s collision plane (`water` layer).
- The addons stay in `addons/` unmodified, logged in `docs/assets.md`. The integration lives in game scripts.
- The addons' editor plugins do not need to be enabled: the classes work at runtime.

## Alternatives discarded
- **Our own shaders for sea and sky**: more control and more consistent with the retro look, but they take more time for something that is going to change.
- **GodotOceanWaves**: an FFT ocean with compute shaders, experimental and not in addon format.

## Consequences
- The old sky (`SkyCycle`, `MoonArc`, `SkyPalette` and `SkyRules`) leaves the project; the git history keeps it.
- The star map is CC BY 4.0: the game's credits have to cite the author (see `docs/assets.md`).
- The bobber follows the collision plane, not the visible wave; low waves keep the difference small.
- The addons do not declare support for Godot 4.7; a Godot update may require updating the addons.
- Changing the aesthetic later means removing both addons and the integration (`SkyDriver` and the ocean scene), without touching the game logic.
