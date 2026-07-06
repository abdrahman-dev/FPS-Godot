class_name Player
extends CharacterBody3D

@export_group("Movement")
@export var walk_speed: float = 10.0
@export var jump_velocity: float = 10.5
@export var ground_acceleration: float = 90.0
@export var ground_friction: float = 32.0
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
@export var fall_gravity_multiplier: float = 4.0
@export var low_jump_gravity_multiplier: float = 2.5

@export_group("Ground Stick")
@export var ground_stick_force: float = 5.0

@export_group("Dash")
@export var dash_speed: float = 25.0
@export var dash_duration: float = 0.10
@export var dash_cooldown: float = 0.6
var dash_time_left: float = 0.0
var dash_cooldown_left: float = 0.0
var dash_direction: Vector3 = Vector3.ZERO
var is_dashing: bool = false

@export_group("Dust Particles")
@export var dust_walk_ratio: float = 0.3
@export var dust_sprint_ratio: float = 1.0
@export var dust_blend_speed: float = 5.0

@export_group("Weapon")
@export var starting_weapon: PackedScene

@onready var weapon_controller: WeaponController = $Head/Hands/RightHand/WeaponController
@onready var anim_player: AnimationPlayer = $Head/CameraPivot/AnimationPlayer
@onready var footsteps_player: AudioStreamPlayer3D = $Sounds/FootstepPlayer
@onready var jump_player: AudioStreamPlayer3D = $Sounds/JumpPlayer
@onready var hurt_player: AudioStreamPlayer3D = $Sounds/HurtPlayer
@onready var dash_flash: ColorRect = get_tree().get_root().get_node("World/ScreenEffects/DashFlash")
@onready var vignette: ColorRect = get_tree().get_root().get_node("World/ScreenEffects/Vignette")
@onready var damage_vignette: ColorRect = get_tree().get_root().get_node("World/ScreenEffects/DamageVignette")
@onready var dust_particles: GPUParticles3D = $DustParticles
@onready var combat_feedback: CombatFeedback = $CombatFeedback

@export_group("PlayerStates")
@export var max_hp: float = 100.0
var current_hp: float
var is_dead: bool = false


signal dash_started(duration: float)

var footstep_timer: float = 0.0
var damage_vignette_alpha: float = 0.0
var dust_amount_ratio: float = 0.0

func _ready() -> void:
	if starting_weapon:
		weapon_controller.equip(starting_weapon)
	current_hp = max_hp
	if starting_weapon:
		weapon_controller.equip(starting_weapon)
	dash_started.connect(_on_player_dash_started)

func _process(delta: float) -> void:
	if not anim_player:
		return
	if not anim_player.is_playing():
		anim_player.play("breathing")
	var h_speed: float = Vector2(velocity.x, velocity.z).length()
	var target_scale: float = 1.0
	if is_dashing:
		target_scale = 2.8
	elif not is_on_floor():
		target_scale = 1.8
	elif h_speed > sprint_speed * 0.8:
		target_scale = 4.0
	elif h_speed > 0.5:
		target_scale = 1.8
	anim_player.speed_scale = lerp(anim_player.speed_scale, target_scale, delta * 5.0)

	if is_on_floor() and h_speed > 1.0:
		footstep_timer -= delta
		if footstep_timer <= 0.0:
			var interval: float = 0.28 if is_sprinting() else 0.45
			footstep_timer = interval
			footsteps_player.play()
	else:
		footstep_timer = 0.0

	var df := dash_flash.color
	df.a = lerp(df.a, 0.0, delta * 12.0)
	dash_flash.color = df

	var target_vignette: float = clamp(h_speed / sprint_speed, 0.0, 0.15)
	var vc := vignette.color
	vc.a = lerp(vc.a, target_vignette, delta * 6.0)
	vignette.color = vc

	damage_vignette_alpha = lerp(damage_vignette_alpha, 0.0, delta * 10.0)
	var dv := damage_vignette.color
	dv.a = damage_vignette_alpha
	damage_vignette.color = dv

	var should_dust: bool = is_on_floor() and h_speed > 0.5
	dust_particles.emitting = should_dust
	var target_dust: float = 0.0
	if should_dust:
		target_dust = dust_sprint_ratio if is_sprinting() else dust_walk_ratio
	dust_amount_ratio = lerp(dust_amount_ratio, target_dust, delta * dust_blend_speed)
	dust_particles.amount_ratio = dust_amount_ratio

func _on_player_dash_started(duration: float) -> void:
	var c := dash_flash.color
	c.a = 0.1
	dash_flash.color = c

func take_damage(amount: float) -> void:
	if is_dead:
		return
	current_hp -= amount
	current_hp = max(current_hp, 0.0)
	hurt_player.play()
	damage_vignette_alpha = 0.20
	if current_hp <= 0.0:
		die()

func die() -> void:
	is_dead = true
	print("Player died")

func play_jump_sound() -> void:
	jump_player.stop()
	jump_player.play()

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
