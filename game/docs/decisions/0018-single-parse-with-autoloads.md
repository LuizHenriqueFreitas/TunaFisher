# 0018 — Verification pipeline with the parse in a single run, with autoloads

- **Date**: 2026-11
- **Status**: accepted (supersedes 0005); tools updated by 0020

## Context
0005 did the parse with `godot --headless --import`. A sabotage showed that `--import` only updates the cache and the `.uid` files: it does not compile scripts that no scene uses. A type error (`var x: int = "texto"`) or an untyped declaration in a script not yet used passed the full check.

the-beacon, created from an earlier version of this template, had already solved this. It first tried `godot --headless --check-only --script` on each `.gd` (its decision 0007), but that mode does not register the autoloads: every script that uses one of them reports "Identifier not found", even though it works in the game. The solution that stuck (its decision 0013) is an ordinary headless script, which registers the autoloads and also reports compilation errors.

## Decision
`scripts/check.ps1` chains: Godot version → gdtoolkit installed → `gdformat --check` → `gdlint` → parse → gdUnit4 tests. `-Fast` runs only `test/unit`; `-Fix` formats first. The full check is mandatory before finishing a task. godot-mcp complements it by running the game and reading the console.

The parse runs `--import` and then `scripts/parse_check.gd` (outside `res://`, because `scripts/` has a `.gdignore`), which receives all of the project's `res://*.gd` after `--`, loads each one ignoring the cache and exits with code 1 if any does not compile. The search for `SCRIPT ERROR|Parse Error|Failed to load script` in the output stays as a backup. The parse catches compilation errors (syntax, types, nonexistent identifiers and methods in typed code), not runtime errors.

Validated by sabotage: `var x: int = "texto"` in a script no scene uses fails the parse, and a script that uses an autoload compiles.

## Alternatives discarded
- **Only `--import`** (0005): does not compile unused scripts.
- **`--check-only` per file**: does not register the autoloads and costs one Godot startup per script.
- **GUT**: simpler, but without gdUnit4's scene runner with simulated input.
- **Only running the game**: catches errors only on the path that was executed.

## Consequences
One Godot startup for all the scripts. The autoloads' `_ready` run during the parse: an autoload must not write anything on startup. A new script in `scripts/` does not enter the parse; it is a tool, not the game. Scene tests are slower and more fragile: at most one per mechanic, with range assertions.
