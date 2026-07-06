class_name WeaponAnimator
extends Node3D

@export_group("Sprint Offset")
@export var sprint_position_offset: Vector3 = Vector3(0.03, -0.01, -0.02)
@export var sprint_rotation_offset: Vector3 = Vector3(-2.0, 8.0, 3.0)
@export var sprint_lerp_speed: float = 6.0

@export_group("Smoothing")
@export var position_lerp_speed: float = 8.0
@export var rotation_lerp_speed: float = 7.0


var player: Player

var sprint_offset_current: Vector3 = Vector3.ZERO
var sprint_rotation_current: Vector3 = Vector3.ZERO

var accumulated_position: Vector3 = Vector3.ZERO
var accumulated_rotation: Vector3 = Vector3.ZERO


func _ready() -> void:
	await get_tree().physics_frame
	player = get_tree().get_first_node_in_group("player") as Player


func _process(delta: float) -> void:
	if not player:
		return

	accumulated_position = Vector3.ZERO
	accumulated_rotation = Vector3.ZERO

	apply_sprint_offset(delta)

	position = position.lerp(accumulated_position, delta * position_lerp_speed)
	rotation.x = lerp(rotation.x, deg_to_rad(accumulated_rotation.x), delta * rotation_lerp_speed)
	rotation.y = lerp(rotation.y, deg_to_rad(accumulated_rotation.y), delta * rotation_lerp_speed)
	rotation.z = lerp(rotation.z, deg_to_rad(accumulated_rotation.z), delta * rotation_lerp_speed)


func apply_sprint_offset(delta: float) -> void:
	var target_pos: Vector3 = Vector3.ZERO
	var target_rot: Vector3 = Vector3.ZERO

	if player.is_sprinting():
		target_pos = sprint_position_offset
		target_rot = sprint_rotation_offset

	sprint_offset_current = sprint_offset_current.lerp(target_pos, delta * sprint_lerp_speed)
	sprint_rotation_current = sprint_rotation_current.lerp(target_rot, delta * sprint_lerp_speed)

	accumulated_position += sprint_offset_current
	accumulated_rotation += sprint_rotation_current
