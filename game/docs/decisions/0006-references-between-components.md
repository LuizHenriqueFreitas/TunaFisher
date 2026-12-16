# 0006 — References between components through typed @export

- **Date**: 2026-10
- **Status**: accepted

## Context
The conventions forbid direct references between siblings: communication goes through the parent or through signals. With the code split into components (`HealthComponent`, `HurtBox`...), this forces the parent to relay every interaction between them, producing repeated code in each entity.

## Decision
A component may reference another component of the same scene through a typed `@export` (`@export var health: HealthComponent`), assigned in the editor. Outside this case, the sibling rule still holds. A component never depends on the parent's script.

## Alternatives discarded
- **The parent connects everything**: more decoupled, but each entity repeats the same wiring between components.
- **Lookup by path (`$"../Health"`, `get_node`)**: a dependency hidden in the code that breaks when nodes are renamed or moved.

## Consequences
The dependency is visible and typed in the inspector, and the component is reusable in any scene that provides the dependency. An unassigned `@export` has to be handled (a warning in `_ready()` or `_get_configuration_warnings()`).
