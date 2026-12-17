# 0012 — Event channel between the world and the HUD

- **Date**: 2026-11
- **Status**: accepted

## Context
The 3D world runs inside a low-resolution `SubViewport`, and the interface stays outside it, at native resolution (decision 0009). From M2 on, the player's components need to show things on screen: the action available under the crosshair, hints, the current bait and the fishing minigame. From M4 on come battery, health and ammo.

By the "signal up" rule, each message would have to be re-emitted on the `Player` and again on the `Night` until it reached the interface. That would be several repeated signals in two layers, growing with each milestone.

## Decision
- A shared Resource, `ui/hud/hud_events.tres` (class `HudEvents`), contains only signals.
- The emitters (world components) and the `Hud` receive the same `.tres` through `@export`. Since Godot loads a resource once per path, they all use the same instance.
- The channel carries **only presentation**: what to show on screen. Game rules and state stay in signals and direct calls (for example, the freezer notifies the `Night` of the delivery through its own signal, not through the channel).
- The HUD never decides anything about the game from the channel.

## Alternatives discarded
- **Re-emitting signals on the `Player` and the `Night`**: explicit, but repetitive and fragile with each new message.
- **An events autoload**: a hidden global dependency, not shown in the inspector.
- **Passing the HUD's reference down** (`Main` → `Night` → `Player` → components): each component would come to depend on the HUD's class and to check for null.
- **The HUD inside the `SubViewport`**: it would make the channel unnecessary, but would leave the text at 576×324, against decision 0009.

## Consequences
- The dependency is visible in the inspector (`hud_events`). Tests can use the `.tres` or their own `HudEvents.new()`.
- Risk of the channel becoming a dumping ground. That is why the rule is presentation only, and each new signal must be documented in `docs/architecture.md`.
- The channel does not keep the last value. That is why, in the scene that contains both (today the `Run`), the `Hud` comes **before** the `LowResView`: the `Hud`'s `_ready` runs before the world's and it is already connected when the components emit their initial state (the bait, for example). Since it is a `CanvasLayer`, it is still drawn on top of the 3D.
