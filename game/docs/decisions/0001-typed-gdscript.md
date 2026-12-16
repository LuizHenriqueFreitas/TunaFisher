# 0001 — GDScript with mandatory static typing

- **Date**: 2026-10
- **Status**: accepted

## Context
The code is largely written by AI agents and read and reviewed by the developer. Errors need to show up before running the game.

## Decision
GDScript 2.0 with static typing on variables, parameters, returns and collections.

## Alternatives discarded
- **C#**: considered; the developer chose GDScript for this project. It would imply a .NET build and Godot's .NET executable.
- **Untyped GDScript**: errors only show up at runtime and the code gets harder to read.

## Consequences
Godot's analysis (the check's parse step) starts detecting type errors. The code is a little more verbose.
