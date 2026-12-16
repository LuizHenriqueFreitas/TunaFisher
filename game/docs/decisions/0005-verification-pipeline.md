# 0005 — Verification pipeline

- **Date**: 2026-10
- **Status**: superseded by 0018

## Context
Agents need objective feedback to know whether a change is correct before declaring it done.

## Decision
`scripts/check.ps1` chains: Godot version → `gdformat --check` → `gdlint` → headless parse (`--import`) → gdUnit4 tests. `-Fast` runs only `test/unit`; `-Fix` formats first. The full check is mandatory before finishing a task. godot-mcp complements it by running the game and reading the console.

## Alternatives discarded
- **GUT**: simpler, but without gdUnit4's scene runner with simulated input.
- **Only running the game**: catches errors only on the path that was executed.

## Consequences
Scene tests are slower and more fragile: at most one per mechanic, with range assertions.
