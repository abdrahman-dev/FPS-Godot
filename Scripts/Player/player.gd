class_name Player
extends CharacterBody3D

@export_group("Movement")
@export var walk_speed: float = 7.0
@export var jump_velocity: float = 5.0
@export var ground_acceleration: float = 45.0
@export var ground_friction: float = 30.0
@export var air_acceleration: float = 12.0

@export_group("Sprint")
@export var sprint_speed: float = 11.0
@export var sprint_acceleration: float = 55.0
@export var sprint_deceleration: float = 60.0

@export_group("Jump")
@export var coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.12
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0

@export_group("Dash")
@export var dash_speed: float = 18.0
@export var dash_duration: float = 0.15
@export var dash_cooldown: float = 0.6
var dash_time_left: float = 0.0
var dash_cooldown_left: float = 0.0
var dash_direction: Vector3 = Vector3.ZERO
var is_dashing: bool = false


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
