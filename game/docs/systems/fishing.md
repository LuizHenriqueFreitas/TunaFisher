# Fishing

## Purpose
Cast the hook with a power meter, wait for the bite, set the hook and win the reel (a sequence of wheel QTEs) to catch the fish the bait attracts.

## Components
- `fish/fish_data.gd` ("Fishing" group): `level` (the fish's level, 1 or more) and `bite_delay_min/max` (seconds until the bite). Mackerel is level 1 and Swordfish, level 3.
- `fish/bait_data.gd` + `fish/data/{worm,squid}.tres`: `BaitData`, a bait that attracts a species. Worm attracts Mackerel and Squid attracts Swordfish.
- `fishing/fishing_attempt.gd`: `FishingAttempt` (`RefCounted`), one attempt from the power meter to the end.
- `fishing/cast_meter.gd`: `CastMeter` (`RefCounted`), the power meter that rises and falls until it is locked.
- `fishing/cast_rules.gd`: `CastRules`, pure rules for the cast: the hook's speed from the power, the exit point (before a wall between the eye and the rod's tip) and the wait multiplier from the distance at which the hook lands in the water.
- `fishing/rod_swing.gd`: `RodSwing`, child of the rod, the cast's gesture (visual only): `raise()` raises the `Grip` backwards, `swing()` swings it forward and emits `released` when the rod stops, and `reset()` returns to rest at once. Raised angle and durations in `@export`.
- `fishing/fishing_hook.tscn` / `fishing_hook.gd`: `FishingHook` (`RigidBody3D`, `top_level`, child of the rod), a hook with a bobber. `launch()` only schedules the launch; the body is put at the rod's tip with the velocity in `_integrate_forces`, inside the physics step (moving the node made the hook leave from where it had been stowed). It flies with the engine's gravity and the air drag, enters the water with the water's buoyancy and drag and is tied to the rod by the line.
- `fishing/hook_rules.gd`: `HookRules`, the hook's pure physics: air drag, water buoyancy and drag (formulas), settling and the line's limit.
- `fishing/fishing_line.gd`: `FishingLine`, the visible line, a polyline drawn from the simulated rope.
- `fishing/rope_simulation.gd`: `RopeSimulation` (`RefCounted`), a Verlet rope pinned at both ends, with a floor at the sea's height.
- `fishing/fishing_fight.gd`: `FishingFight` (`RefCounted`), the reel: wait, QTEs in sequence and the rule of hits and misses.
- `fishing/skill_check.gd`: `SkillCheck` (`RefCounted`), one wheel QTE.
- `fishing/fight_rules.gd`: `FightRules`, the reel's difficulty from the fish's level and the fishing power.
- `fishing/fishing_rod.gd`: `FishingRod`, child of the player's `Camera3D`, linked to `Hands` and `HudEvents` through `@export`.
  - Handles the left button (open the meter, cast, set the hook, answer the QTE), the right button (reel in or give up) and Q (switch bait, only with the line out of the water).
  - Drives the `FishingAttempt` and shows `Model` (greybox rod) only with the rod ready in hand (`is_tool_ready(ROD)`). The `Model` is a child of the `Grip`, the pivot at the handle that the `RodSwing` turns. The `Tip`, child of the `Model`, is the rod's tip: the hook leaves from there and the line starts there.
  - Cast parameters in `@export` ("Cast" group): meter speed, the hook's minimum and maximum speeds, angle, half-wait distance and the wait multiplier's floor.
  - On the hook set, it gives the small tug (the rod pulls back 12 cm and returns), emits `look_requested(point)` with the hook's position and, with each resolved QTE, shortens the hook's line.
- `night/water_surface.gd`: `WaterSurface` (`StaticBody3D`, `water` layer, no mask), a 2000×0.2×2000 m box with its top at the sea's height (`BoatSway.sea_level`; the node sits inside the `OutsideWorld`, which is at that height).
- `ui/hud/cast_meter_view.gd`: `CastMeterView`, the power meter's track on the HUD.
- `ui/hud/fight_view.gd`: `FightView`, the `Hud`'s `Control` that draws the QTE wheel (ring, golden zone and white marker) and, above it, one dot per QTE (green hit, red miss, gray to come), reading the model.

## Rules
- Casting requires the rod ready in hand (see `docs/systems/hands.md`). The cast follows the reel's gesture (decision 0029). First click: raises the rod 80° backwards and opens the meter (`CHARGING`), which rises and falls at 1.6 tracks/s. Second click: locks the power (`CASTING`) and swings the rod forward in 0.18 s; when it stops in front, the hook leaves the tip toward where the camera looks, at the fixed angle of 30° above the horizontal. Looking up or down does not change the arc, only the power (from 6 to 40 m/s). There is no maximum range: the distance comes from the physics (at 30°, with the air drag, 6 m/s gives about 6 m, 20 m/s about 25 m and 40 m/s about 47 m, counted from the player). Cancelling during the swing puts the rod at rest without casting.
- The hook leaves the rod's tip (`Tip`). The rod is attached to the camera and does not collide, so it can go through a wall or the railing: if there is an obstacle (`world` layer) on the way from the eye to the tip, the hook leaves 0.1 m before it.
- The hook is a physical body: it can be cast in any direction, up, toward the horizon or down. Hitting the boat (cabin wall, railing) cancels nothing; it just bounces and keeps falling. The attempt is cancelled only if the hook **settles on the boat** (in contact with it and still, below 0.5 m/s, for 0.6 s) without having found the sea, with "The hook landed on the boat.", or if it does not land within 10 s, with "Cast over the water.".
- On touching the water, the horizontal distance to the player shortens the wait for the bite: the multiplier is 1 / (1 + d / 30 m), with a floor of 0.2 (at 30 m the wait drops by half). Only where the hook lands counts, not the meter's power.
- With the attempt in progress (meter, flight, line in the water or reel), `tool_busy` stays on: the journal cannot be opened and things cannot be picked up.
- Drawing the revolver (key 2) with the line in the water cancels the attempt: before the hook set it reels in the line, during the reel the fish escapes.
- The chosen bait defines the species that bites. The baits are in `baits` (`@export` on the rod), and the current one shows on the HUD.
- Once caught, the fish goes to the hands (`CARRYING` mode) after the rod releases `tool_busy`.
- HUD messages: "Click again to cast.", "Waiting for a bite...", "Something's biting! Click to hook it.", "You caught a X!" and "It got away...". The result messages disappear in 2.5 s. The hook set shows no message: the rod pulls back and the camera turns.
- Attempt:
  - `CHARGING`: the meter rises and falls. The right button gives up at no cost.
  - `CASTING`: the rod swings and the hook is in the air; clicks are ignored.
  - `WAITING`: the fish bites after a time drawn from the species' interval (Mackerel 2–5 s, Swordfish 4–8 s) times the distance multiplier.
  - `BITING`: the player has 1.2 s (`HOOK_WINDOW_SECONDS`) to set the hook with a click. If they miss it, the fish escapes.
  - Clicking during the wait only reels in the line (`CANCELLED`).
  - `REELING`: runs the reel (`FishingFight`). Giving up now makes the fish escape.
  - Possible endings: `CAUGHT`, `ESCAPED` and `CANCELLED`.
- Hook set: the rod pulls back, the camera turns in 0.5 s until it looks at the hook (`MouseLook.turn_towards`; the mouse is ignored only during the turn and is free again afterwards) and the player can walk. There is no message on screen.
- Reel (`FishingFight`): the player does nothing until a QTE shows up.
  - Number of QTEs: 2 + the fish's level (Mackerel 3, Swordfish 5).
  - Between one QTE and the next there is a drawn wait: from 1.2 s to 3.5 s at level 1, with the maximum dropping 0.25 s per level down to 2 s.
  - The wheel (`SkillCheck`): the marker goes around at 0.7 turn/s at level 1 (+0.12 per level) and the player clicks when it is over the zone. The zone measures 0.2 turn at level 1, shrinks 0.025 per level (minimum 0.08) and is multiplied by the fishing power (the value the cards and the upgrades increase). It never starts in the first 30% of the turn. Clicking outside the zone or letting the turn end is a miss; clicking with no QTE on screen does nothing.
  - Win and loss rule: the player has hits and misses. If the misses exceed the hits at any moment, the fish escapes. With all QTEs resolved without that, the fish is caught. Consequence: missing the first QTE always loses the fish; misses after it are forgiven as long as the accumulated hits cover them.
  - Each resolved QTE shortens the hook's line down to 2.5 m, and it comes toward the rod.
- Hook (`FishingHook`): `STOWED` (stowed, invisible), `FLYING` and `FLOATING`.
  - The hook is a sphere (the bobber: radius 0.08 m, mass 0.2 kg) and uses formulas, all in `HookRules`: quadratic air drag, ½·ρ·Cd·A·v² (ρ = 1.2 kg/m³, Cd = 0.47); in the water, Archimedes' buoyancy over the volume of the submerged cap (ρ = 1025 kg/m³) and quadratic drag over the submerged area, with no tuned coefficient, so the speed vanishes within a few centimeters on entry and the bobber settles with a little over a third submerged. The drags are integrated implicitly (v / (1 + c·|v|·dt)) so they do not become unstable at high speed.
  - On the bite, the fish pulls the bobber down with 14 N. The surface comes from a ray on the `water` layer (the flat `Water` box, inside the `OutsideWorld`), so it follows the sway, but not the shader's waves, which rise and fall up to 0.35 m. The body uses `continuous_cd` so it does not go through the thin railing.
  - The line has a maximum length: on landing, 1.1 × the distance. Beyond it, the hook is pulled by a spring (40 1/s²) and loses the velocity that takes it away from the rod.
  - The visible line (`FishingLine`) is the 20-point `RopeSimulation` between the `Tip` and the hook, 2% longer than the distance, with 6 m/s² gravity, and it never goes below the sea's surface. The node is `top_level` and sits at the world's origin, because the rope's points are already in world coordinates.

## Signals
- `FishingAttempt.state_changed(state)` → `FishingRod._on_attempt_state_changed`: hook, meter, messages, reel and fish to the hands.
- `RodSwing.released` → `FishingRod._on_swing_released`: releases the hook, if the attempt is still in `CASTING`.
- `FishingHook.landed(position)` → `FishingRod._on_hook_landed` (calculates the horizontal distance to the player); `FishingHook.landed_on_boat` → `FishingRod._on_hook_landed_on_boat` and `FishingHook.lost` → `FishingRod._on_hook_lost`.
- `FishingFight.check_finished(hit)` → `FishingRod._on_fight_check_finished`: shortens the line.
- `FishingRod.look_requested(point)` → `Player._head.turn_towards` (`MouseLook`): the camera turns to the hook.
- `Hands.changed` → `FishingRod._on_hands_changed`: shows or hides the rod and cancels the attempt when the rod leaves the hand.
- Through the `HudEvents` channel: `bait_changed`, `hint_requested`, `cast_meter_started(meter)`, `cast_meter_finished`, `fight_started(fight)` and `fight_finished`.

## Tests
- `test/unit/fishing_attempt_test.gd`: the meter rises, the click locks the power and casts, no bite with the hook in the air, the bite follows the species' time, casting far bites sooner, setting the hook opens the reel, missing the window makes it escape, clicking during the wait reels in, cancelling at any stage before the reel reels in, giving up while reeling makes it escape, hitting all QTEs catches, missing the first one loses the fish, clicking between QTEs does nothing and each change is announced.
- `test/unit/skill_check_test.gd`, `fight_rules_test.gd` and `fishing_fight_test.gd`: the wheel (hit, miss, time, zone away from the start), the difficulty per level and the rule that the misses never exceed the hits.
- `test/unit/cast_meter_test.gd`, `cast_rules_test.gd`, `hook_rules_test.gd` and `rope_simulation_test.gd`: the pure rules of the cast, of the hook (buoyancy, cap, implicit drag, terminal velocity, range without drag, the bobber's equilibrium) and of the rope.
- `test/scenes/fishing_hook_test.gd`: the hook flies, lands, floats, slows down on entering the water, goes past 32 m at full power, sinks on the bite, is held by the taut line, hits the wall and still falls into the sea, settles on the deck (`landed_on_boat`) and is stowed.
- `test/scenes/fishing_cast_test.gd`: two clicks cast the hook over the railing into the sea, the drawn line goes from the rod's tip to the hook, every cast leaves from the tip even with the hook stowed far away, the rod rises during the meter and the hook only leaves at the end of the swing, and the right button during the meter frees the hands. The tip test did not reproduce the old failure in the window (one physics step per frame); it was measured in a headless probe (15 of 40 casts wrong before, 0 of 40 after).
- `test/scenes/fishing_reel_test.gd`: when setting the hook with the gaze turned away, the camera goes back to looking at the hook, the reel starts on the HUD and the right button gives up and frees everything.
- To validate by playing: the rod's gesture (angle, durations, the rod leaving the screen when raised), the feel of the cast and of the rope, the rhythm and difficulty of the QTEs, the small tug and the camera turn, and the wheel on the HUD (there is no screenshot of it yet).
