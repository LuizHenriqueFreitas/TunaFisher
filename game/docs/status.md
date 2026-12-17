# Status

## Where we stopped
- MVP in progress, following the roadmap in `docs/mvp-scope.md`. M0 to M9 done: foundation, night and order, fishing, run loop, lighting, combat, storm, cards and difficulty, meta and menus, sea and sky. The MVP roadmap is complete.
- Playable today, with the boat and the characters in greybox:
  - a run of chained nights, with a note on the table and a pin per result;
  - a growing order, fishing with bait, delivery at the freezer;
  - Source movement with Half-Life 2's values (decision 0028): gravity 15.24 m/s², a 0.53 m jump, friction and acceleration in the `Player`'s "Movement (Source)" group; sprint (Shift) and crouch (C or Ctrl), with free headroom to stand up and no crouching in the air;
  - the helm in the cabin: with the order complete, holding E for 1.5 s ends the night like dawn;
  - death by falling into the sea (trigger under the surface; the railing currently prevents the fall);
  - the V1 fishing batch (decisions 0026 and 0027): a two-click power meter, a physical hook (air drag, buoyancy and water drag by formulas, no maximum range), a simulated line, a hook set with a small rod tug and a camera turn, and a reel with wheel QTEs per fish level (the misses can never exceed the hits, so missing the first QTE loses the fish); the wait for the bite drops with the real distance where the hook lands;
  - 3 lives, a secret free pass, a run over screen and a new run;
  - a generator, 6 bulbs, an emergency light and maintenance by holding E;
  - a flashlight on F, which stuns, with the battery recharged at the battery box on the table;
  - health with regeneration and death ending the run;
  - the revolver on 2 (rod on 1);
  - a fishman that climbs up in the dark, chases across the whole boat, flees when the light comes back and dies from 3 shots;
  - a storm from night 2 on: strong sway, rain, lightning, overcast sky, more failures and flyers that dive at the player and the bulbs;
  - card selection before night 1 and between nights (9 cards, 3 slots, 3 rerolls), with the bonuses applying on the next night;
  - difficulty growing each night;
  - main menu, pause on Esc, points at the end of the run and permanent upgrades saved in `user://meta_progress.cfg`;
  - the Sky3D addon's sky following the night's clock (stars, Milky Way, full moon, dawn) and closing up in the storm, and an ocean with waves from the Boujie Water Shader addon, both provisional (decision 0016).
- Post-MVP V1 batch done in 2026-12 (the Notion page was not in the connected workspace; it went by the developer's description). The "huge rod" was left out. The hook no longer cancels when it hits the boat: only if it settles on it without finding the sea. No part of the batch has been played yet.
- Cast by rod swing (2026-12-03, decision 0029): the first click raises the rod backwards (`RodSwing`, turning the `Grip` pivot) and opens the meter; the second locks the power and swings, and the hook leaves the tip when the rod stops in front, at 6 to 40 m/s (about 6 to 47 m). Fixed the bugs of the double click going farther than the maximum power, of the hook leaving sideways and of it appearing on the floor: `launch()` moved the `RigidBody3D` through the node and the engine sometimes restored the old position, so the hook left from where it had been stowed (headless probe: 15 of 40 casts wrong before, 0 of 40 after); now the launch is applied in `_integrate_forces`. The hook also no longer spawns on the other side of a wall (it leaves 0.1 m before it). None of this has been played yet.
- Rules of each system in `docs/systems/` (movement, sway, night, order, hands, fishing, run, lighting, combat, enemies, storm, cards, difficulty, meta).
- Infrastructure aligned with the `godot-template`: without the multi-agent workflow (0017), a parse that compiles every script with the autoloads (0018), the check failing on a missing gdtoolkit, branches only at the developer's request (0019), Node tools for Windows and Linux, with the Godot path in the local `.env` (0020), and contribution by fork with `/setup`, `/contribute`, `/integrate` and CI on GitHub Actions (0021). This machine is configured as owner.
- `##` on every game function (0022): the 292 functions that were missing it were documented, and the check fails a function without `##` or one changed with its `##` unreviewed. The texts were written by reading each body and reviewed per system (one Haiku subagent per system, 101 findings fixed in `5d43c10`); the developer has not read them yet: fix in the diff whatever is inaccurate.
- Audit by flow in `/review-code` (0023): comments, duplication and dead code, one subagent per touched flow.
- Export for Windows, Linux and macOS (2026-11-30): presets in `export_presets.cfg` (Windows as it was; Linux x86_64 with the embedded pck; universal macOS, without signing or notarization). Command: `godot --headless --path . --export-release "<preset>"`. The Linux and macOS templates were installed in `%APPDATA%\Godot\export_templates\4.7.2.stable` (they came from the official `.tpz`). Universal macOS requires `textures/vram_compression/import_etc2_astc=true` in `project.godot`. The delivery zips go in `../dist/release/`; the builds have not been opened and played. The `/build` command (workflow `.agents/workflows/build.md`) runs `node scripts/build.mjs [windows] [linux] [macos]`, which exports and packs all three (or only the ones asked for); on Windows the Linux zip comes out through `tar.exe`, which may not mark the binary as executable (`chmod +x` at the destination).
- `checkDocReview` reads the body of a function with a multi-line signature (`ea02c57`); the export preset (`export_presets.cfg`) is tracked and `dist/` is ignored by the root `.gitignore` (`ecbcac5`).
- Always explicit types (0024): the game's and the tests' 307 `:=` became types written on the left, and `inferred_declaration=2` makes the check's parse fail `:=` and a `for` iterator without a type.
- More realistic sea, sky and sway (2026-11-28): the sea went down to y = -0.6 (`BoatSway.sea_level`, 1.6 m freeboard, deeper hull, the fishman climbs from that height); sway with smaller defaults (roll 1.5° in 5 s, pitch 0.8° in 6.5 s), all in the `OutsideWorld` inspector; the player offsets part of the sway in the camera (`ViewStabilizer.compensation`, 0.5), without touching the outside world, which always turns as a whole with the sky; and the moon got a 2.3° diameter (`SkyDriver.moon_size` = 0.02; Sky3D's default gave 8°). The horizon was checked by calculation: it is less than 1 px from ideal.
- English as the repository language (2026-12-16, decision 0030): files, folders, commands and configuration keys renamed (`/start`, `/finish`, `docs/systems/`, `git config project.role`...); tools, agent instructions, guides, all of `docs/`, the game's and the tests' comments, `push_warning` messages and inspector groups (`Cast`, `Water`, `Line`, `Boat movement`, `Movement (Source)`) translated; `docs/glossary.md` created. The commit history before that stays in Portuguese. The machine role `projeto.papel` is migrated to `project.role` on its own.

## Next step
- **Editor issue: the game does not resize in playtest.** In the Game panel (embedded, floating) the game stays fixed at 1152×648 in the center, the editor's dropdowns (renderer, panel options) open empty and the Output fills with `drivers/d3d12/rendering_device_driver_d3d12.cpp:2837 - Condition "!((HRESULT)(res) >= 0)" is true. Returning: ERR_CANT_CREATE`. According to Godot 4.7.2's code, it is `CreateSwapChainForHwnd` in `swap_chain_resize` failing: D3D12 cannot create the surface of a new window. Already checked:
  - the game run outside the editor, in its own window with D3D12, resizes without error, and a second native window also opens; the project already adapts to the window (`canvas_items` + `expand`, checked at 1152×648, 1920×1080, 1280×1024 and 2560×1080);
  - The Beacon uses the same Forward+ with D3D12 and works; the two projects' `project.godot` and editor state (`.godot/editor`) have no difference that explains it;
  - Vulkan is not a way out: on this machine it is Microsoft's layer over D3D12 and fails on the compute pipelines;
  - the GPU is an integrated Radeon with 512 MB dedicated and a 2020 driver (`27.20.14016.13`).
  - Main hypothesis: contention for video resources between D3D12 editors open at the same time (The Beacon had been open since 11/26). Test: close the other editors, reopen only this one and playtest; if it fails, open The Beacon afterwards and see whether it starts failing. Workarounds: turn off embedding (Editor Settings → Run → Window Placement → Game Embed Mode) and Single Window Mode; likely fix: update the AMD driver. Switching to Compatibility would solve it, but contradicts decision 0010.
- After solving the issue above, evaluate integer pixel scaling for the low resolution: today the 3D always has 324 lines, and at 1080p each pixel becomes 3.33 px of uneven width (the plan stayed in the 2026-11-28 conversation: `LowResView` with `stretch = false`, `scale` on the container and the `SubViewport` size from the window).
- Drowning only tested by teleport: the 1.1 m railing and the 0.53 m jump prevent falling. The 1 px line may flicker at the low resolution (if it bothers, swap it for a thin strip), and the taut rope gives about 0.25 m over 5 m.
- Two code points to decide (found in the `##` review, nothing changed): `enemies/flyer/flyer.gd::_target_point` aims at the player's head when the target bulb is gone, so the dive deals no damage; and `ui/transition_overlay/transition_overlay.gd::_restart_tween` kills the tween, which may leave an `await` in the `Run` stuck (not verified).
- Intermittent test: `test/scenes/card_selection_test.gd` (`test_choosing_a_card_equips_it_and_starts_the_first_night`) failed once in the full suite and passed on the reruns, alone and in the suite. On 2026-11-27 the full check also failed once (test not identified, the output was not kept) and passed on the rerun; next time, keep the log. Investigate the timing dependency before it fails a pull request in CI.
- **Play the V1 batch** and tune the game feel (all `@export` or constants): meter (`meter_speed`), the hook's minimum and maximum speeds (6 and 40 m/s, about 6 and 47 m), `bite_half_distance` (30 m) and the wait's floor (0.2), the bite's tug (14 N), rhythm and zone of the QTEs (`FightRules`), the wheel on the HUD (no screenshot), the small tug and the camera turn. The hook's entry into the water uses the real density, so it loses its speed in a few centimeters; if it feels dry, discuss a tuned coefficient.
- **Play the cast by rod swing** (2026-12-03, `d097c8e`, `a053fdf`, `baae017`): the gesture (rod raised 80° in 0.25 s, swing in 0.18 s, all `@export` on `RodSwing`), the ~0.2 s delay between the click and the hook leaving, whether 6 m on a quick click is short enough and whether the top of the bar (about 47 m, it rises about 11 m) feels exaggerated. Cancelling in the meter or in the swing puts the rod at rest at once, without a transition. Landing on the deck says "The hook landed on the boat."; "Cast over the water." is the hook that does not land within 10 s. If the hook still lands on the deck when aiming through the door, the cabin window or the side passage toward the bow, the problem is the fixed 30° angle, not the power: discuss a variable angle.
- Points of the hook physics found in the 2026-12-03 analysis, to decide with the developer (nothing changed):
  - walking with the line in the water drags the hook by the line's spring, even against the hull or onto the deck, and in `FLOATING` nothing cancels the attempt;
  - the reel shortens the line to 2.5 m, but the rod's tip is about 3.2 m above the sea: the hook comes out of the water and may snag on the railing;
  - the physical water is a flat box that turns with the `OutsideWorld`; at 40 m, the storm (3× sway) raises and lowers the surface by about ±3 m, the reach of the ray that looks for the water (`probe_range`), and the hook may lose it and sink without cancelling the attempt;
  - the hook only collides with the `world` layer, so it goes through whatever is only in `interactable`.
- Play the whole MVP end to end and decide with the developer what comes next: refine values, or start what was left outside the MVP (assets in place of the greybox, audio, seagulls at dawn; see `docs/mvp-scope.md`).
- Decisions 0011 and 0014 still cite M9 as the assets milestone. If the assets are left for after the MVP, record a new decision that updates that deadline.
- When replacing the boat with an asset: redo the rain's dry area (`night/rain_drop.gdshader`) and check the navigation mesh (decision 0014).

## To validate by playing
- Cast by rod swing: see the item in "Next step".
- Source movement (2026-12-01): the ~0.33 s stop when releasing the keys (`friction` 8 gives ~0.2 s), the change of direction, the shorter jump and Ctrl in the air; the line leaving the rod's tip when turning the camera; size and position of the helm in the cabin (no screenshot).
- Real input through the `SubViewport`: mouse, E (including held), Q, G, Tab, F, 1, 2 and R. The screenshots triggered the actions through code.
- Storm:
  - to force it: `first_night` = 1 and `chance` = 1 in `night/storm_settings.tres`; to start early, also `start_window_min` and `start_window_max` = 0;
  - check the 3× sway, the rain at the low resolution and the flyer (visibility in the dark, 0.6 s warning time, hitting it with a shot).
- Combat: the fishman's pace, the stun with the face at the center of the beam, the flight when the light comes back, a fishman trapping the player at the door.
- Lighting: the darkness of the emergency light, the reach of the post bulbs, performance with the shadowed lights and the maintenance load on night 1.
- Cards: clicking the cards, the reroll and the swap with the mouse; check the effects on the next night.
- Difficulty: how it rises over several nights (values in `docs/systems/difficulty.md`).
- Meta: the flow menu → run → pause → run over → menu, upgrade purchases, and closing and reopening the game to see the saved progress.
- Sea and sky: the sea without water on the deck, including with the strong sway; the bobber with the waves (the water physics is a fixed plane at the sea's height and the visual waves rise and fall up to 0.35 m, so the bobber may look a little above or below the crest); the sky through the night and in the storm; the ocean's performance.
- New sway (`docs/systems/sway.md`): whether the boat still moves too much or too little (amplitudes and periods on the `OutsideWorld`), whether the camera compensation (`ViewStabilizer` on the `Player`) makes the interior feel "drunk" and how it looks in the storm, where the compensation does not scale; the moon's size (0.02); the hull foam and the rain's dry area with the sea 0.6 m lower.
- Refining values is left for later, by the developer's decision.

## Known limitations
- The fishman does not react to being shot, and the dark flyer is only clearly visible in the warning (big eyes).
- `enemies/fishman/fishman.gd` and `enemies/flyer/flyer.gd` went past 200 lines. Suggestion: move the flight and the climb over the railing into components of their own.
- The rain's dry area is fixed to the measurements of the cabin's interior (`night/rain_drop.gdshader`). If the cabin changes, update it.
- In a `.tscn`, `Transform3D` stores the basis by rows. Rotations written by hand need to be checked by running the scene; that caused the bug fixed in `25ce483`.
- The console shows, every night, a warning about the navigation mesh reading the CSG shapes. It is expected while the boat is CSG (decision 0014).
- The rod goes through walls and the carried item stays on top of the HUD hint; the fuel can looks big in the hands.
- No sound (outside the MVP).
- During the night there is nowhere to see the equipped cards (only in the selection); the journal would be a good place.
- The pool has only 9 cards: the slots fill up on night 4 and the selections shrink as the pool empties.
- Seagulls at dawn were left for after the MVP.
- Sky3D's Milky Way texture is CC BY 4.0 and requires credit in the game (`docs/assets.md`); there is no credits screen yet.
- The addons' plugins are not enabled in `project.godot`: the classes work without them, but the nodes do not show up with their own icon and help in the editor.
- `SkyDriver.environment()` is not used by anyone; it can go.
- The pause only opens with the night in progress, because the `Run` awaits tweens and timers at dawn, at death and between nights.
- Scene tests with the tree paused need to wait for frames: gdUnit4's timers stop too.
- There is no settings menu (volume, mouse sensitivity).
- Commits with a chained command: only commit if the check ends with code 0 (the first M7 commit went in broken and was redone before the push).

## Blockers
- None.

## Infrastructure pending items
- `config/icon` points to `res://icon.svg`, which does not exist: the game opens with that error in the console.
- `config/features` still says "GL Compatibility" with the renderer on Forward+. Only the Godot editor should update that field (open and save the project).
- Confirm that the check fails on the sabotages (test, parse, formatting, lint).
