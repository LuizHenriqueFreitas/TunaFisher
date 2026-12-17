# MVP scope

Source: the "Game Loop (English)" Notion page and the developer's answers on 2026-11-23.
The rules live here until the system exists. When a system is implemented, its rules move to `docs/systems/<system>.md` and leave this note.

## Deadline and platform
- Windows only, keyboard and mouse. Game text in English.
- MVP: target of about 1 week from 2026-11-23. Full game: 25 days (jam). After the MVP, the game matures with the rest of the Notion scope and new decisions.
- The jam forbids AI-generated assets (decision 0011).

## Concept
A first-person night roguelite (decision 0008). A fisherman on an anchored boat has to fulfill fish orders for mysterious clients between 23:00 and 06:00 (7 real minutes), keeping the boat's lighting up and surviving threats. The lore stays implicit.

## Run loop
Implemented in `docs/systems/run.md`: night with a note on the table, dawn, evaluation of the order, lives, next night and run over on the third failure or on the player's death. The seagulls at dawn were left for after the MVP.

The run is endless and the difficulty rises each night (M7).

## Rules by system

### Night and order
- Night time, dawn and wall clock: implemented; rules in `docs/systems/night.md`.
- Order and journal: implemented; rules in `docs/systems/order.md`.
- Delivery at the freezer: implemented; rules in `docs/systems/hands.md`.

### Hands
- Journal, carried items (fish, fuel can, bulb), hold interaction and rod: implemented; rules in `docs/systems/hands.md`. Flashlight in the left hand: `docs/systems/lighting.md`.
- The right hand switches between rod and revolver: implemented; see `docs/systems/hands.md`.

### Fishing
- Implemented; rules in `docs/systems/fishing.md`.

### Lighting
- Generator, bulbs, emergency light, supplies, repairs, failure draw, flashlight and battery box: implemented; rules in `docs/systems/lighting.md`.
- More frequent failures and a shorter battery each night: `docs/systems/difficulty.md`.

### Enemies
- **Fishman** (darkness): implemented, with the stun by the flashlight; rules in `docs/systems/enemies.md`. Its strength grows each night (`docs/systems/difficulty.md`).
- **Flyer** (storm): implemented; rules in `docs/systems/enemies.md`. Its strength grows each night (`docs/systems/difficulty.md`).
- In the MVP, no enemy steals fish.

### Storm
- Draw, strength, strong sway, sky, moon, rain with wind, lightning and more frequent failures: implemented; rules in `docs/systems/storm.md`.
- Chance and duration grow each night: `docs/systems/difficulty.md`.

### Combat and health
- Revolver, health with regeneration and death ending the run: implemented; rules in `docs/systems/combat.md`.

### Lives and messages
- Rules for lives, free pass and note: implemented in `docs/systems/run.md`.

### Cards
- Selection, rarities, rerolls, slots and the effects of the 9 cards: implemented; rules in `docs/systems/cards.md`.

### Difficulty
- Curve per night: implemented; rules in `docs/systems/difficulty.md`.

### Meta progress
- Points, permanent upgrades, meta progress save, menus and pause: implemented; rules in `docs/systems/meta.md`.

### World and visuals
- Anchored boat, no navigation. Environments: boat and sea.
- "Old realistic" retro style, references Resident Evil 1 and Metal Gear Solid (decision 0009, provisional).
- Animated sea and rocking boat (visual sway, decision 0008).
- A sky with a moon and stars that move through the night. It changes during the storm and slowly brightens as dawn approaches. Prefer ready-made addons and assets.
- Menus with Godot's built-in components: function before design.
- CC0 assets first. Whatever is AI-generated is logged for replacement (decision 0011).

## Outside the MVP
- Save per run, as in other roguelikes. In the MVP only the meta progress is saved.
- A pool of varied lines per situation.
- Card levels and upgrades.
- Permanent upgrades of slots, cards per selection and rerolls.
- A limit of 10 nights, with lore, a reward and New Game Plus or an endless mode.
- New threats (whirlpool, blood moon) and enemies that steal fish from the freezer.
- Fishing areas and species per area.
- Gradual flashlight recharge.

## Planned architecture
- Tree: `Main` holds the menus and the `Run`. The `Run` owns a `RunState` (`RefCounted`) and swaps the `Night` scenes.
- Only planned autoload: `MetaProgress`, which saves points and upgrades. It gets a decision note when created.
- Content in Resources: fish, cards, stat modifiers, enemies, upgrades and difficulty curve.
- Rules in pure classes tested in `test/unit/`: card draw, order generation and evaluation, stats calculation, minigame, light level and points.

## Roadmap
Each milestone has its own `/plan-task`. In the MVP everything uses primitives (greybox), so no mechanic waits for an asset.

| # | Milestone | Playable result |
|---|---|---|
| M0 | Foundation (done) | Walking in first person on a greybox boat, low-resolution render, visual sway |
| M1 | Night and order (done) | Clock from 23h to 6h, provisional sky, journal, dawn freezing everything |
| M2 | Fishing (done) | Bait, cast, minigame, fish taken to the freezer |
| M3 | Run loop (done) | Lives, free pass, messages on the table, next night, run over |
| M4 | Lighting (done) | Generator, bulbs, emergency light, flashlight and batteries, repairs |
| M5 | Combat (done) | Weapon, health and regeneration, death, fishman |
| M6 | Storm (done) | Event, strong sway, rain, sky, flyer |
| M7 | Cards and difficulty (done) | Card selection, rarities, rerolls, slots, scaling per night |
| M8 | Meta and menus (done) | Points, upgrades, save, menus |
| M9 | Sea and sky (done) | Ocean with waves and sky with moon, stars and storm, from addons (decision 0016, provisional) |

Left for after the MVP, by the developer's choice, because the whole aesthetic is going to change: assets in place of the greybox (boat, fish, enemies, objects), audio (rain, wind, thunder, generator, enemies) and seagulls at dawn.

If the deadline gets tight, the storm (M6) is the first candidate to be cut or simplified.
