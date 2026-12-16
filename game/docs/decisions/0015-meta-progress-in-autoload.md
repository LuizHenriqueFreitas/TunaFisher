# 0015 — Meta progress in an autoload with a ConfigFile save

- **Date**: 2026-11
- **Status**: accepted

## Context
The points and the permanent upgrades (M8) survive between runs and between game sessions. The `Run` is recreated for each run (decision 0013), and the main menu, the upgrades screen and the `Run` need to read and change the same progress. The scope already planned a single autoload for this.

## Decision
- The `MetaProgress` autoload (`autoload/meta_progress.gd`) keeps a `MetaState` and the list of upgrades. It is the project's only autoload and keeps nothing from a run in progress.
- The rules live in `MetaState` and `MetaRules` (`RefCounted`), testable without the autoload.
- The save is a `ConfigFile` in `user://meta_progress.cfg`, written on every change (earning points, buying a level), with a version key. A missing file, one from another version or an invalid one starts from zero.
- `use_save_path(path)` swaps the file; the tests use their own path.

## Alternatives discarded
- **`MetaProgress` as a node of `Main`**: the reference would have to go down to the `Run` and the screens through several layers.
- **A JSON save**: it would require converting types and validating by hand; `ConfigFile` is native, readable and already handles numbers.

## Consequences
- Any scene can read the progress without receiving a reference, but only the `Run` (points) and the upgrades screen (purchases) change it.
- The game writes to the player's disk on each purchase and at the end of each run.
- A per-run save, if it comes after the MVP, must come in as another decision, without mixing it with this autoload.
