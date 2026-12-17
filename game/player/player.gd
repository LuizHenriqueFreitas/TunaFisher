class_name Player
extends CharacterBody3D
## First-person player. Walks on the deck's plane in the direction the Head looks.
## The body never turns: the Head (MouseLook) is what turns, and the capsule is symmetric.
## At the start of the night it receives the run's bonuses and passes them on to its own components.

## Walking speed, in m/s. The stances multiply this value.
@export var walk_speed: float = 3.5
## Half-Life 2's values converted at 1 inch per unit (decision 0028).
@export_group("Movement (Source)")
## The player's gravity, in m/s² (sv_gravity 600). The player's own: the project's moves the hook.
@export var gravity: float = 15.24
## Jump height, in meters (21 inches, Half-Life 2's).
@export var jump_height: float = 0.53
## How many times the desired speed the player gains per second on the ground (sv_accelerate).
@export var ground_acceleration: float = 10.0
## Fraction of the speed the friction takes per second on the ground (sv_friction).
@export var friction: float = 4.0
## Below this speed, in m/s, the friction brakes at a fixed rate and the player stops for good
## (sv_stopspeed 100).
@export var stop_speed: float = 2.54
## Acceleration in the air, like the ground's (sv_airaccelerate).
@export var air_acceleration: float = 10.0
## Up to how many m/s the input adds in the air in its own direction (30 Source units).
@export var air_speed_cap: float = 0.76

## Journal in the player's hands. Public so the Night can hand the order to it.
@onready var journal: Journal = $Head/Journal
## The player's hands. Public so the Night can hear the dropped fish.
@onready var hands: Hands = %Hands
## The player's health. Public so the Night can hear the death and the enemies can deal damage.
@onready var health: Health = $Health
## Flashlight. Public so the Night can apply the night's difficulty to the battery.
@onready var flashlight: Flashlight = %Flashlight
## Sway compensation on the camera. Public so the Night can link it to the boat's sway.
@onready var view_stabilizer: ViewStabilizer = $Head/ViewStabilizer
@onready var _head: MouseLook = $Head
@onready var _stance: PlayerStance = $Stance
@onready var _fishing_rod: FishingRod = %FishingRod
@onready var _revolver: Revolver = %Revolver


## Links the rod to the look: on the hook set, the camera turns to the hook.
func _ready() -> void:
	_fishing_rod.look_requested.connect(_head.turn_towards)


## Walks in the look's direction at the stance's speed (standing, sprinting or crouching): on the
## ground with friction and acceleration, in the air almost without control. Jumps from the ground
## and applies gravity off it.
func _physics_process(delta: float) -> void:
	var input: Vector2 = Input.get_vector(
		&"move_left", &"move_right", &"move_forward", &"move_back"
	)
	var on_floor: bool = is_on_floor()
	_stance.update(
		Input.is_action_pressed(&"sprint"),
		Input.is_action_pressed(&"crouch"),
		input.y < 0.0,
		on_floor,
		delta
	)
	var wish_direction: Vector3 = _head.global_basis * Vector3(input.x, 0.0, input.y)
	var max_speed: float = walk_speed * _stance.speed_multiplier()
	var horizontal: Vector3
	if on_floor:
		horizontal = MovementRules.ground_velocity(
			velocity, wish_direction, max_speed, ground_acceleration, friction, stop_speed, delta
		)
	else:
		horizontal = MovementRules.air_velocity(
			velocity, wish_direction, max_speed, air_acceleration, air_speed_cap, delta
		)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	if not on_floor:
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed(&"jump") and _stance.stance != StanceRules.Stance.CROUCHING:
		velocity.y = MovementRules.jump_speed(gravity, jump_height)
	move_and_slide()


## Applies the run's bonuses over the inspector's values. The Night calls it once, at the start of
## the night (the player is recreated each night).
func apply_stats(stats: PlayerStats) -> void:
	walk_speed = stats.apply(StatModifier.Stat.MOVE_SPEED, walk_speed)
	health.set_max_health(stats.apply(StatModifier.Stat.MAX_HEALTH, health.max_health))
	_fishing_rod.fishing_power = stats.apply(
		StatModifier.Stat.FISHING_POWER, _fishing_rod.fishing_power
	)
	_fishing_rod.double_catch_chance = stats.chance(StatModifier.Stat.DOUBLE_FISH_CHANCE)
	# Fire rate is shots per second: +20% fire rate divides the interval between shots by 1.2.
	_revolver.configure(
		stats.apply(StatModifier.Stat.WEAPON_DAMAGE, _revolver.damage),
		roundi(stats.apply(StatModifier.Stat.AMMO_CAPACITY, _revolver.capacity)),
		_revolver.fire_interval / stats.apply(StatModifier.Stat.FIRE_RATE, 1.0),
		stats.apply(StatModifier.Stat.RELOAD_TIME, _revolver.reload_seconds)
	)
	flashlight.set_battery_seconds(
		stats.apply(StatModifier.Stat.BATTERY_CAPACITY, flashlight.battery_seconds)
	)
