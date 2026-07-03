extends Node

@export_group("Mouse")
@export var mouse_sensitivity: float = 0.0035

@export_group("Head Bob")
@export var bob_frequency: float = 0.7
@export var bob_amplitude: float = 0.007
@export var bob_lerp_speed: float = 16.0

@export_group("Tilt")
@export var tilt_amount: float = 2.5
@export var tilt_speed: float = 14.0
@export var velocity_tilt_amount: float = 0.10

@export_group("FOV")
@export var base_fov: float = 85.0
@export var max_fov: float = 100.0
@export var dash_fov: float = 115.0
@export var fov_speed: float = 22.0


@export_group("Mouse Sway")
@export var sway_amount: float = 0.00018
@export var sway_speed: float = 22.0

@export_group("Landing Bounce")
@export var bounce_scale: float = 0.10
@export var bounce_max: float = 0.30
@export var bounce_recovery: float = 28.0

@export_group("Camera Shake")
@export var shake_decay: float = 10.0

@export_group("Head Lag")
@export var head_lag_amount: float = 0.20
@export var head_lag_speed: float = 14.0
@export var head_lag_velocity_weight: float = 0.014
@export var head_lag_landing_boost: float = 0.9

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
var last_air_velocity_y := 0.0

var is_dashing := false
var dash_time_left := 0.0

var shake_intensity := 0.0
var shake_noise: FastNoiseLite

var recoil_pitch := 0.0
var recoil_yaw := 0.0

var current_bob_offset := Vector3.ZERO
var current_head_lag: float = 0.0


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	default_position = camera.position
	camera.fov = base_fov
	player.dash_started.connect(_on_player_dash_started)
	
	shake_noise = FastNoiseLite.new()
	shake_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	shake_noise.frequency = 0.5


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		player.rotate_y(-event.relative.x * mouse_sensitivity)
		pitch -= event.relative.y * mouse_sensitivity
		pitch = clamp(pitch, deg_to_rad(-89.0), deg_to_rad(89.0))
		head.rotation.x = pitch

		target_sway.x = clamp(-event.relative.x * sway_amount, -0.012, 0.012)
		target_sway.y = clamp(event.relative.y * sway_amount, -0.012, 0.012)

	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if event is InputEventMouseButton:
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(delta: float) -> void:
	update_landing_bounce(delta)
	update_dash(delta)
	update_fov(delta)
	update_tilt(delta)
	update_recoil(delta)

	var bob_offset := update_head_bob(delta)
	var sway_offset := update_sway(delta)
	var shake_offset := update_shake(delta)
	var head_lag_offset := update_head_lag(delta)

	camera.position = (
		default_position
		+ Vector3(0.0, bounce_offset, 0.0)
		+ bob_offset
		+ sway_offset
		+ shake_offset
		+ head_lag_offset
	)


func update_landing_bounce(delta: float) -> void:
	if not player.is_on_floor():
		last_air_velocity_y = player.velocity.y

	if player.is_on_floor() and not was_on_floor:
		var fall_speed: float = abs(last_air_velocity_y)
		var impact: float = min(fall_speed * bounce_scale, bounce_max)
		bounce_offset = -impact

	was_on_floor = player.is_on_floor()
	bounce_offset = lerp(bounce_offset, 0.0, delta * bounce_recovery)


func update_head_bob(delta: float) -> Vector3:
	var speed := Vector2(player.velocity.x, player.velocity.z).length()

	if player.is_on_floor() and speed > 0.1:
		bob_time += delta * speed * bob_frequency
		var target_offset := Vector3()
		target_offset.y = sin(bob_time * TAU) * bob_amplitude
		target_offset.x = cos(bob_time * TAU * 0.5) * bob_amplitude * 0.2
		current_bob_offset = current_bob_offset.lerp(target_offset, delta * bob_lerp_speed)
	else:
		current_bob_offset = current_bob_offset.lerp(Vector3.ZERO, delta * bob_lerp_speed * 2.0)
		bob_time = 0.0

	return current_bob_offset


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

func update_sway(delta: float) -> Vector3:
	current_sway = current_sway.lerp(target_sway, delta * sway_speed)
	var offset := Vector3(current_sway.x, current_sway.y, 0.0)
	target_sway = target_sway.lerp(Vector2.ZERO, delta * sway_speed)
	return offset


func update_shake(delta: float) -> Vector3:
	if shake_intensity > 0.0:
		shake_intensity = lerp(shake_intensity, 0.0, delta * shake_decay)
		var ticks: float = Time.get_ticks_msec()
		return Vector3(
			shake_noise.get_noise_1d(ticks) * shake_intensity,
			shake_noise.get_noise_1d(ticks + 1000.0) * shake_intensity,
			shake_noise.get_noise_1d(ticks + 2000.0) * shake_intensity
		)
	return Vector3.ZERO


func update_head_lag(delta: float) -> Vector3:
	var h_speed := Vector2(player.velocity.x, player.velocity.z).length()
	var target_lag: float = -h_speed * head_lag_velocity_weight
	target_lag = clamp(target_lag, -head_lag_amount, head_lag_amount)
	current_head_lag = lerp(current_head_lag, target_lag, delta * head_lag_speed)
	var landing_lag: float = bounce_offset * head_lag_landing_boost
	return Vector3(0.0, 0.0, current_head_lag + landing_lag)


func update_recoil(delta: float) -> void:
	recoil_pitch = lerp(recoil_pitch, 0.0, delta * 10.0)
	recoil_yaw = lerp(recoil_yaw, 0.0, delta * 10.0)
	
	camera.rotation.x = deg_to_rad(recoil_pitch)
	camera.rotation.y = deg_to_rad(recoil_yaw)


func add_shake(intensity: float) -> void:
	shake_intensity = clamp(shake_intensity + intensity, 0.0, 0.5)


func _on_player_dash_started(duration: float) -> void:
	is_dashing = true
	dash_time_left = duration
	add_shake(0.2)


func add_recoil(pitch_amount: float, yaw_amount: float) -> void:
	recoil_pitch += pitch_amount
	recoil_yaw += randf_range(-yaw_amount, yaw_amount)
