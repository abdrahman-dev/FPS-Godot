class_name Player
extends CharacterBody3D

@export_group("Movement")
@export var walk_speed: float = 10.0
@export var jump_velocity: float = 8.5
@export var ground_acceleration: float = 90.0
@export var ground_friction: float = 33.0
@export var air_acceleration: float = 28.0
@export var air_strafe_accel: float = 8.0

@export_group("Sprint")
@export var sprint_speed: float = 16.0
@export var sprint_acceleration: float = 100.0
@export var sprint_deceleration: float = 35.0

@export_group("Jump")
@export var coyote_time: float = 0.08
@export var jump_buffer_time: float = 0.08
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0

@export_group("Gravity")
@export var fall_gravity_multiplier: float = 2.4
@export var low_jump_gravity_multiplier: float = 2.0

@export_group("Ground Stick")
@export var ground_stick_force: float = 5.0

@export_group("Dash")
@export var dash_speed: float = 25.0
@export var dash_duration: float = 0.12
@export var dash_cooldown: float = 0.55
var dash_time_left: float = 0.0
var dash_cooldown_left: float = 0.0
var dash_direction: Vector3 = Vector3.ZERO
var is_dashing: bool = false

@export_group("Weapon")
@export var starting_weapon: PackedScene

@onready var weapon_controller: WeaponController = $Head/Hands/RightHand/WeaponController

@export_group("PlayerStates")
@export var max_hp: float = 100.0
var current_hp: float


signal dash_started(duration: float)

func _ready() -> void:
	if starting_weapon:
		weapon_controller.equip(starting_weapon)
	current_hp = max_hp
	if starting_weapon:
		weapon_controller.equip(starting_weapon)

func take_damage(amount: float) -> void:
	current_hp -= amount
	print("Player HP: ", current_hp)
	if current_hp <= 0.0:
		print("Player died")

func apply_knockback(direction: Vector3, force: float) -> void:
	velocity.x += direction.x * force
	velocity.z += direction.z * force

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack"):
		weapon_controller.attack()

func start_dash() -> void:
	dash_direction = get_movement_direction()
	if dash_direction == Vector3.ZERO:
		dash_direction = -transform.basis.z
	dash_time_left = dash_duration
	dash_cooldown_left = dash_cooldown
	is_dashing = true
	dash_started.emit(dash_duration)

func _physics_process(_delta: float) -> void:
	move_and_slide()

func get_movement_direction() -> Vector3:
	var input := Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_backward"
	)
	return (
		transform.basis *
		Vector3(input.x, 0.0, input.y)
	).normalized()

func is_sprinting() -> bool:
	return (
		Input.is_action_pressed("sprint")
		and get_movement_direction() != Vector3.ZERO
	)
