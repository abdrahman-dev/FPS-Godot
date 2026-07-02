extends Node

@export_group("Mouse")
@export var mouse_sensitivity: float = 0.0025

@export_group("Head Bob")
@export var bob_frequency: float = 1.7
@export var bob_amplitude: float = 0.015
@export var bob_lerp_speed: float = 13.0

@export_group("Tilt")
@export var tilt_amount: float = 2.5
@export var tilt_speed: float = 10.0
@export var velocity_tilt_amount: float = 0.10

@export_group("FOV")
@export var base_fov: float = 70.0
@export var max_fov: float = 83.0
@export var dash_fov: float = 95.0
@export var fov_speed: float = 8.0


@export_group("Mouse Sway")
@export var sway_amount: float = 0.00025
@export var sway_speed: float = 14.0

@export_group("Landing Bounce")
@export var bounce_intensity: float = 0.08
@export var bounce_speed: float = 12.0

@export_group("Camera Shake")
@export var shake_decay: float = 4.0

@onready var player: CharacterBody3D = get_parent() as CharacterBody3D
@onready var head: Node3D = player.get_node("Head")
@onready var camera: Camera3D = head.get_node("Camera3D")

var pitch := 0.0
var bob_time := 0.0

var default_position: Vector3

var target_sway := Vector2.ZERO
var current_sway := Vector2.ZERO

var current_tilt := 0.0
var was_on_floor := true
var bounce_offset := 0.0

var is_dashing := false
var dash_time_left := 0.0

var shake_intensity := 0.0
var shake_noise: FastNoiseLite

var recoil_pitch := 0.0
var recoil_yaw := 0.0


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	default_position = camera.position
	camera.fov = base_fov
	
	shake_noise = FastNoiseLite.new()
	shake_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	shake_noise.frequency = 0.5


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		player.rotate_y(-event.relative.x * mouse_sensitivity)
		pitch -= event.relative.y * mouse_sensitivity
		pitch = clamp(pitch, deg_to_rad(-89.0), deg_to_rad(89.0))
		head.rotation.x = pitch

		target_sway.x = clamp(-event.relative.x * sway_amount, -0.03, 0.03)
		target_sway.y = clamp(event.relative.y * sway_amount, -0.03, 0.03)

	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if event is InputEventMouseButton:
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(delta: float) -> void:
	update_landing_bounce(delta)
	update_head_bob(delta)
	update_tilt(delta)
	update_dash(delta)
	update_fov(delta)
	update_sway(delta)
	update_shake(delta)
	update_recoil(delta)


func update_landing_bounce(delta: float) -> void:
	if player.is_on_floor() and not was_on_floor:
		bounce_offset = -bounce_intensity
		add_shake(0.15)
		
	was_on_floor = player.is_on_floor()
	bounce_offset = lerp(bounce_offset, 0.0, delta * bounce_speed)


func update_head_bob(delta: float) -> void:
	var speed := Vector2(player.velocity.x, player.velocity.z).length()
	var current_default_pos: Vector3 = default_position
	current_default_pos.y += bounce_offset

	if player.is_on_floor() and speed > 0.1:
		bob_time += delta * speed * bob_frequency
		var offset := Vector3()
		offset.y = sin(bob_time * TAU) * bob_amplitude
		offset.x = cos(bob_time * TAU * 0.5) * bob_amplitude * 0.6
		camera.position = camera.position.lerp(current_default_pos + offset, delta * bob_lerp_speed)
	else:
		camera.position = camera.position.lerp(current_default_pos, delta * bob_lerp_speed)


func update_tilt(delta: float) -> void:
	var input := Input.get_axis("move_left", "move_right")
	var local_velocity: Vector3 = player.transform.basis.inverse() * player.velocity
	var side_velocity_tilt: float = -local_velocity.x * velocity_tilt_amount
	
	current_tilt = lerp(current_tilt, (-input * tilt_amount) + side_velocity_tilt, delta * tilt_speed)
	camera.rotation.z = deg_to_rad(current_tilt)


func update_dash(delta: float) -> void:
	if is_dashing:
		dash_time_left -= delta
		if dash_time_left <= 0.0:
			is_dashing = false


func update_fov(delta: float) -> void:
	var target_fov: float = base_fov

	if is_dashing:
		target_fov = dash_fov
	elif player.is_sprinting():
		target_fov = max_fov

	camera.fov = lerp(
		camera.fov,
		target_fov,
		delta * fov_speed
	)

func update_sway(delta: float) -> void:
	current_sway = current_sway.lerp(target_sway, delta * sway_speed)
	camera.position.x += current_sway.x
	camera.position.y += current_sway.y
	target_sway = target_sway.lerp(Vector2.ZERO, delta * sway_speed)


func update_shake(delta: float) -> void:
	if shake_intensity > 0.0:
		shake_intensity = lerp(shake_intensity, 0.0, delta * shake_decay)
		var ticks: float = Time.get_ticks_msec()
		camera.position.x += shake_noise.get_noise_1d(ticks) * shake_intensity
		camera.position.y += shake_noise.get_noise_1d(ticks + 1000.0) * shake_intensity
		camera.position.z += shake_noise.get_noise_1d(ticks + 2000.0) * shake_intensity


func update_recoil(delta: float) -> void:
	recoil_pitch = lerp(recoil_pitch, 0.0, delta * 10.0)
	recoil_yaw = lerp(recoil_yaw, 0.0, delta * 10.0)
	
	camera.rotation.x = deg_to_rad(recoil_pitch)
	camera.rotation.y = deg_to_rad(recoil_yaw)


func add_shake(intensity: float) -> void:
	shake_intensity = clamp(shake_intensity + intensity, 0.0, 0.5)


func trigger_dash_effect(duration: float) -> void:
	is_dashing = true
	dash_time_left = duration
	add_shake(0.2)


func add_recoil(pitch_amount: float, yaw_amount: float) -> void:
	recoil_pitch += pitch_amount
	recoil_yaw += randf_range(-yaw_amount, yaw_amount)
