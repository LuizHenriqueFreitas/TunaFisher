# 0013 — Run state in the Run scene, without an autoload

- **Date**: 2026-11
- **Status**: accepted

## Context
The run spans several nights. Each night is a new scene (`Night`), but the night number, the failures and the free pass need to survive the swap. At the end of the run everything goes back to zero, and M8 will add menus and saved meta progress.

## Decision
- The state lives in `RunState` (`RefCounted`), which belongs to the `Run` scene.
- The `Run` creates each `Night` inside the `SubViewport` and passes down what the night needs (`night_number` and the note) before it enters the tree. The night announces its end through a signal (`night_finished`).
- A new run is a new `Run`: `Main` frees the previous one and instances another, with no manual state reset.
- The only planned autoload is still `MetaProgress` (M8), for what is saved between runs.

## Alternatives discarded
- **A `RunState` autoload**: hidden global state, accessible from anywhere. Restarting the run would require clearing field by field, and the tests would depend on a singleton.
- **Keeping the state in `Main`**: `Main` will handle the menus (M8). Mixing the run's flow with it would give the same script two reasons to change.

## Consequences
- Rule tests use `RunState.new()`, and the scene test loads `run/run.tscn` on its own.
- What the night needs to know about the run arrives through properties before `_ready`. Enemies and cards (M5, M7) follow the same path: the `Run` reads and passes on.
- The `Run` also owns the match's interface (`Hud`, transitions, run over), since it is the one driving the flow.
