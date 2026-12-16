# Hands

## Purpose
Make sure the player does one thing at a time with their hands: use the right hand's tool (rod or revolver), read the journal or carry an item with both hands (fish, fuel can, spare bulb).

## Components
- `player/hands_state.gd`: `HandsState` (`RefCounted`), pure rules for the modes and the carried item.
- `player/hands.gd`: `Hands`, child of the player's `Camera3D` (unique name `%Hands`).
  - Handles Tab (`toggle_journal`), G (`drop_item`) and the tool switch: 1 (`equip_rod`) and 2 (`equip_revolver`).
  - Keeps the reference to the left hand's `Flashlight` (`@export`), so objects like the battery box reach it through the interaction. The flashlight works with the hands in any mode (see `docs/systems/lighting.md`).
  - Opens and closes the `Journal` (through `@export`, decision 0006) and shows the `CarriedItemModel` with the carried item's mesh.
  - When dropping, looks for the deck 0.7 m ahead with a ray query; with no deck there (beyond the railing), drops it at the feet.
- `player/journal.gd`: passive, with `open()` and `close()`.
- `items/item_data.gd`: `ItemData` (Resource), everything that can be carried: `id`, `display_name` and `held_mesh`, the mesh shown in the hands and on the deck. `FishData` extends `ItemData`.
- `config/physics_layers.gd`: `PhysicsLayers`, masks of the physics layers used in ray queries.
- `components/interactable.gd`: `Interactable` (`Area3D`, `interactable` layer). Base of everything the player interacts with:
  - `get_prompt(hands)` returns the action available with these hands (empty = none);
  - `get_hold_seconds(hands)` says how many seconds E has to be held (0 = instant);
  - `interact(hands)` runs the action;
  - `focus_exited()` is called when the crosshair leaves the object.
- `player/interactor.gd`: `Interactor` (2.2 m RayCast on the `Camera3D`, `world` and `interactable` layers, detects areas). Every physics frame it sends the action of the `Interactable` under the crosshair to the HUD (`prompt_changed`) and notifies the previous target with `focus_exited()` when the crosshair changes. With E (`interact`), it runs the action. Walls block the crosshair.
  - Hold actions (`get_hold_seconds` > 0) show up as "[E] X (hold)" and only happen after holding E for the time asked. Releasing E, taking the crosshair off the target (even to another target with the same action) or the action ceasing to exist cancel it. The progress goes to the HUD (`hold_progress_changed`).
- `player/interaction_hold.gd`: `InteractionHold` (`RefCounted`), pure rule for the hold progress.
- `boat/freezer.tscn` / `freezer.gd`: `Freezer` (`Interactable`), with a `StaticBody3D` that blocks the player. The area is 5 cm larger than the body so the crosshair finds it first. It only offers an action when carrying a fish ("Store X"); other items do not go in.
- `items/dropped_item.tscn` / `dropped_item.gd`: `DroppedItem` (`Interactable`), an item on the deck, created by the `Night` in `Items`, with the mesh's base resting on the floor. It only offers an action with free hands ("Pick up X").
- `items/supply_crate.tscn` / `supply_crate.gd`: `SupplyCrate` (`Interactable`), a crate with an infinite stock of an item (`@export var item`). With free hands, it offers "Take X". It shows the item's name on the front and a sample on top. Used for fuel cans and spare bulbs (see `docs/systems/lighting.md`).

## Rules
- Modes: `TOOL` (tool ready), `JOURNAL` (journal open) and `CARRYING` (item in both hands).
- Right hand's tool (`HandsState.Tool`): `ROD` (default at the start of each night) or `REVOLVER`. `is_tool_ready(tool)` requires the `TOOL` mode and that tool. The switch only happens in the `TOOL` mode; with the journal open or while carrying, keys 1 and 2 do nothing.
- Switching to the revolver with the line in the water is allowed: the rod hears the switch and reels in the line, and the fish in progress is lost.
- `tool_busy` (line in the water) prevents opening the journal and picking things up until the tool stops. The tool (`FishingRod`) is the one that turns it on and off.
- The journal only opens in the `TOOL` mode with the tool idle; Tab again closes it.
- Carrying an item requires the `TOOL` mode with the tool idle. While carrying, the tool cannot be used and the journal cannot be opened.
- The player carries a "bundle" of one item, with a quantity (the legendary double fish card yields 2).
- With G, the carried item goes to the deck, whatever it is.

## Signals
- `HandsState.changed` → `Hands._on_state_changed`: updates the journal and the carried model and re-emits `Hands.changed`.
- `Hands.changed`: the tool listens to it to hide outside the `TOOL` mode.
- `Hands.item_dropped(item, amount, at)` → `Night._on_hands_item_dropped`: creates the `DroppedItem` in `Items`.
- `Freezer.fish_stored(fish, amount)` → `Night._on_freezer_fish_stored`: `order.deliver()`.
- Through the `HudEvents` channel: `prompt_changed` and `hold_progress_changed`, emitted by the `Interactor`.

## Tests
- `test/unit/hands_state_test.gd`: initial mode, journal opens and closes, journal blocked with the line in the water or while carrying, carrying requires free hands, carrying blocks the tool, invalid item or quantity, comparison of the carried item, releasing frees the hands, each change is announced, starts with the rod, tool switch, switch only in the `TOOL` mode and switch allowed with the line in the water.
- `test/unit/interaction_hold_test.gd`: starts inactive, progress grows, completes only once, cancelling resets it, zero duration completes at once.
- `test/scenes/freezer_delivery_test.gd`: with a Mackerel in hand, aiming at the freezer, E delivers the fish to the order and empties the hands. It also confirms that Jolt's crosshair detects `Area3D`.
- Dropping and picking up again was checked with a screenshot.
