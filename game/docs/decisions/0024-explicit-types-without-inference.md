# 0024 — Always an explicit type, without inference through `:=`

- **Date**: 2026-11
- **Status**: accepted (extends 0001; comes from the `godot-template`'s decision 0012)

## Context
0001 requires static typing, and the convention accepted `:=` only with a literal or a constructor on the right. The convention itself contradicted this in its examples (`:= MAX_JUMPS`, `:= body as Enemy`), and nothing checked it: the project had 307 lines with `:=` (105 in the game and 202 in the tests), most with `as`, a function call or a numeric literal.

`:=` does not weaken the typing: the type is fixed at compile time. The problem is clarity and a trap:
- with a constant or a function call on the right, the type only shows to whoever reads looking for the declaration, and changes on its own if the function's return changes;
- `var speed := 200` becomes `int`, and a later `speed = 150.5` compiles and truncates to `150`.

The developer reads and reviews all the code and wants explicit, strong typing across the whole project.

## Decision
- No type inference: variables (locals, members, `@onready`, lambdas), constants, parameters with a default value and `for` iterators have the type written on the left, `test/` included.
- `project.godot` turns on `gdscript/warnings/inferred_declaration=2` (warning treated as error), next to `untyped_declaration=2`. The check's parse fails any `:=` or inferred `for` iterator, and the editor marks the error while typing. The addons are left out (`gdscript/warnings/exclude_addons`).
- The migration replaced every occurrence without changing behavior, one commit per system.

## Alternatives discarded
- **`:=` only with the type written on the right (constructor or `as`)**: Godot has no warning that specific, and the rule would depend only on review. The old rule, also only written, was not followed.
- **`:=` also with a constant**: keeps the type hidden in several cases.

## Consequences
More verbose code where the type already shows on the right (`var timer: Timer = Timer.new()`), in exchange for every type visible in the declaration and checked by the check. Changing a declaration inside a function counts as a changed function for the `##` review (decision 0022).
