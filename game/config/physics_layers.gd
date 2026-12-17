class_name PhysicsLayers
extends RefCounted
## Masks of the physics layers named in Project Settings (see docs/architecture.md).
## Each value is the layer's bit, ready for collision_mask and ray queries.

const WORLD: int = 1 << 0
const PLAYER: int = 1 << 1
const INTERACTABLE: int = 1 << 2
const WATER: int = 1 << 3
const ENEMY: int = 1 << 4
const HURTBOX: int = 1 << 5
const LIGHT_SENSOR: int = 1 << 6
