# 0009 — Low-resolution retro look (provisional)

- **Date**: 2026-11
- **Status**: accepted, provisional

## Context
Concept 1 looks like a PS1 game: "old realistic", with Resident Evil 1 and Metal Gear Solid as references. The style may change in the future to something more modern and realistic, or to something more cartoonish. The assets will come from different CC0 sources and need to look like they belong to the same game.

## Decision
- The 3D world is rendered in a `SubViewport` at a reduced resolution (the `SubViewportContainer`'s `stretch_shrink`) and scaled up without filtering (`texture_filter` nearest).
- The interface (HUD, menus, cards) stays outside the `SubViewport`, at native resolution, so the text stays readable.
- To undo the effect, set `stretch_shrink` to 1. Heavier PS1 effects (jittering vertices, affine textures, reduced palette) stay out until the style settles.

## Alternatives discarded
- **Stretch mode `viewport` on the whole project**: it would also pixelate the interface and the cards' text.
- **A full PS1 shader right away**: more work and harder to undo if the style changes.

## Consequences
Mouse motion inside the `SubViewport` arrives scaled: the camera uses `InputEventMouseMotion.screen_relative`, which does not depend on the scale. 3D audio requires `audio_listener_enable_3d` on the `SubViewport`. Changing style later affects the assets and the post-processing, not the game logic.
