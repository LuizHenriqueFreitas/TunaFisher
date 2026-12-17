# GDScript conventions

Base: the official Godot 4 style guide. Formatting is `gdformat`'s job; this document covers what the tool does not decide.

## Names

| Element | Pattern | Example |
|---|---|---|
| `.gd` / `.tscn` file | snake_case | `player_controller.gd` |
| `class_name`, node | PascalCase | `class_name HealthComponent`, node `HurtBox` |
| Function, variable | snake_case | `apply_damage()`, `max_speed` |
| Private member | `_` prefix | `_velocity_buffer`, `_on_timer_timeout()` |
| Constant, enum value | CONSTANT_CASE | `const MAX_JUMPS: int = 2`, `State.FALLING` |
| Enum | PascalCase | `enum State { IDLE, RUNNING }` |
| Signal | snake_case, past tense | `health_changed`, `died` |
| Signal handler | `_on_<emitter>_<signal>` | `_on_hurt_box_area_entered` |
| Input action | semantic snake_case | `move_left`, `jump`, `attack` |

## Order inside the script

1. `@tool`, `class_name`, `extends`
2. `##` class documentation comment
3. `signal`
4. `enum`
5. `const`
6. `@export` vars
7. public vars
8. private vars (`_`)
9. `@onready` vars
10. `_init()`, `_enter_tree()`, `_ready()`
11. other virtuals (`_process`, `_physics_process`, `_input`, `_unhandled_input`...)
12. public methods
13. private methods
14. inner classes

## Typing

```gdscript
var speed: float = 200.0
var jumps_left: int = MAX_JUMPS
var timer: Timer = Timer.new()
var targets: Array[Enemy] = []
var scores: Dictionary[String, int] = {}

## Takes `amount` from health; `source` is who caused the damage.
func apply_damage(amount: int, source: Node2D) -> void:
	pass

## Returns whether health is still above zero.
func is_alive() -> bool:
	return _health > 0
```

- The type is always written on the left: never `var x = ...` (no type) or `:=` (inferred type), `test/` included. It applies to variables, constants, parameters with a default value and `for` iterators. The check's parse fails both (decision 0024).
- Even when the right side already shows the type: `var timer: Timer = Timer.new()`, `func shoot(spread: float = 0.0)`, `for enemy: Enemy in enemies:`.
- A numeric literal with the declared type: `var speed: float = 200.0`. With `:=`, `200` would become an `int`, and a later assignment of `150.5` would be truncated to `150` without an error.
- Use `as` with a check when converting: `var enemy: Enemy = body as Enemy` followed by `if enemy == null: return`.

## Godot 3 → Godot 4 (never use the left column)

| Godot 3 | Godot 4 |
|---|---|
| `export var x` | `@export var x: int` |
| `onready var n = $N` | `@onready var n: Node2D = $N` |
| `yield(obj, "sig")` | `await obj.sig` |
| `connect("sig", self, "_m")` | `sig.connect(_m)` |
| `emit_signal("sig", a)` | `sig.emit(a)` |
| `KinematicBody2D` | `CharacterBody2D` |
| `move_and_slide(vel, up)` | `velocity = vel` & `move_and_slide()` |
| `instance()` | `instantiate()` |
| `setget` | `var x: int: set = _set_x, get = _get_x` |
| `tool` | `@tool` |

## Node references

- `@onready var sprite: Sprite2D = $Sprite2D` for direct children.
- Nodes used from far away inside the same scene: mark them as unique names and use `%UniqueName`.
- Forbidden: long paths (`$A/B/C/D`), `get_parent().get_parent()`, `get_node()` with a built string.

## Communication between nodes

- **Call down, signal up**: the parent calls the children's methods; a child emits signals the parent listens to.
- Siblings communicate through the parent or through signals, never through a direct reference. Exception: a component can reference another component of the same scene through a typed `@export` (`@export var health: HealthComponent`), assigned in the editor (decision 0006).
- Autoloads only for truly global state (save, settings, scene transition). Each new autoload requires a note in `docs/decisions/`.

## Responsibility and coupling

- One script, one responsibility. If a task would give the script a second reason to change (e.g. the player starts handling health besides movement), the new part is born in a component node of its own (`HealthComponent`, `HurtBox`) instead of growing the script.
- Game rules (damage, cost, cooldown, progression) live in pure functions or in `RefCounted` classes with no dependency on the scene tree. The node only reads input, calls the rule and applies the result. That makes the rule testable in `test/unit/`.
- A component does not know who uses it: it receives values through `@export` or a method and reports through a signal. It can depend on another component through a typed `@export` (see "Communication between nodes"), but never on the parent's script.
- Components used by more than one feature live in `components/`; those exclusive to a feature live in its folder.
- Content variations (enemy types, items, upgrades) are data in a `Resource` (`.tres`), not `if`/`match` branches in the code. Adding a variation should not require editing existing logic.
- A script going past ~200 lines is a warning sign. Existing code that breaks these rules is not refactored without a request: point it out and propose the split in the plan or in the summary.

## Values and configuration

- `@export` for values tunable per instance (the speed of a specific enemy).
- `Resource` (`.tres`) for sets of values that define a content variation (see "Responsibility and coupling").
- Constants in a configuration script for shared global values.
- No magic number in the middle of the logic.

## Physics and processing

- Movement and physics in `_physics_process(delta)`; visuals and UI in `_process(delta)`.
- A `CharacterBody2D`'s `velocity` is in units per second: `move_and_slide()` already applies the `delta`. Accelerations (`velocity.y += gravity * delta`) and manual displacements (`position += dir * speed * delta`) multiply by `delta`.
- Collision layers named in Project Settings and documented in `docs/architecture.md`.

## Comments

- Comments are written in English, like everything in the repository (decision 0030).
- `##` on **every game function** (public, private, virtual or signal handler), on the line right above it, and on the class (decision 0022). One line with the contract: what it does or guarantees, in the present tense, without repeating the name. More lines only for a non-obvious rule, a side effect or an edge case. It applies outside `test/` and `addons/`.
- A changed function needs its `##` updated or confirmed: the check compares with `HEAD` (`node scripts/check-doc-review.mjs --reviewed "file::function"` confirms a `##` that is still correct).
- A plain `#` only to explain **why**: a design rule, a bug workaround, a non-obvious value. It goes inside the body, never in place of the `##`.
- No comment that repeats the code.
