# 0010 — Forward+ renderer

- **Date**: 2026-11
- **Status**: accepted

## Context
The game loop document in Notion planned for the Compatibility renderer, which makes sense for the web and weak hardware. The game will be released only for Windows.

## Decision
Use the Forward+ renderer (Godot's default), configured in `project.godot`.

## Alternatives discarded
- **Compatibility**: no volumetric fog or compute shaders (which several ready-made oceans use), and with a limit of lights per object. There is no web export to justify those losses.

## Consequences
- Volumetric fog for the horror atmosphere and ready-made oceans based on compute shaders (FFT) become available.
- No practical limit of lights per mesh, which matters for the boat's bulbs.
- Requires a GPU with Vulkan or Direct3D 12, acceptable for a PC game.
