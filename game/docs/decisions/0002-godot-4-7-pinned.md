# 0002 — Godot 4.7 pinned

- **Date**: 2026-10
- **Status**: accepted; tools updated by 0020

## Context
Version changes alter the scene format, warnings and behavior, breaking tests without any code change.

## Decision
Godot 4.7.x through Steam, on the `stable-4.7` branch (it only gets patches). `scripts/check-godot-version.ps1` compares the installed version with `config/features` in `project.godot` and blocks the check if they differ.

## Alternatives discarded
- **Steam's automatic update**: risk of a version jump in the middle of the project.
- **Standalone executable**: unnecessary, since Steam's executable returns output to the terminal with redirection.

## Consequences
Migrating to 4.8+ is an explicit decision, recorded in a new note.
