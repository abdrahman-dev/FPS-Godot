class_name Enemy
extends CharacterBody3D

@export_group("Stats")
@export var max_hp: float = 100.0
@export var move_speed: float = 3.5

@export_group("Combat")
@export var attack_range: float = 1.5
@export var attack_damage: float = 10.0
@export var attack_cooldown: float = 1.2
@export var player_knockback_force: float = 6.0

@export_group("LOS")
@onready var los: RayCast3D = $LOS
var los_timer: float = 0.0
const DAMAGE_NUMBER_SCENE := preload("res://Scenes/damage_number.tscn")

var current_hp: float
var player: Player
var nav: NavigationAgent3D
var attack_timer: float = 0.0
var knockback_velocity: Vector3 = Vector3.ZERO

enum EnemyState { IDLE, CHASE, ATTACK }
var state: EnemyState = EnemyState.IDLE

const CHASE_RANGE: float = 15.0
const FORGET_RANGE: float = 25.0

func _ready() -> void:
	current_hp = max_hp
	nav = $NavigationAgent3D
	await get_tree().physics_frame
	player = get_tree().get_first_node_in_group("player") as Player

func has_line_of_sight() -> bool:
	los.target_position = to_local(player.global_position)
	los.force_raycast_update()
	var collider := los.get_collider()
	return collider == player or collider == null

func _physics_process(delta: float) -> void:
	if not player:
		return
	knockback_velocity = knockback_velocity.lerp(Vector3.ZERO, delta * 10.0)
	attack_timer -= delta
	los_timer -= delta
	var dist := global_position.distance_to(player.global_position)
	var move_velocity = Vector3.ZERO
	match state:
		EnemyState.IDLE:
			if dist < CHASE_RANGE and los_timer <= 0.0:
				los_timer = 0.2
				if has_line_of_sight():
					state = EnemyState.CHASE
		EnemyState.CHASE:
			if dist > FORGET_RANGE:
				state = EnemyState.IDLE
			else:
				move_velocity = get_chase_velocity(dist)
		EnemyState.ATTACK:
			attack_player(delta, dist)
	velocity.x = move_velocity.x + knockback_velocity.x
	velocity.z = move_velocity.z + knockback_velocity.z
	if not is_on_floor():
		velocity.y += get_gravity().y * delta
	else:
		velocity.y = 0
	move_and_slide()


func get_chase_velocity(dist: float) -> Vector3:
	if dist <= attack_range:
		state = EnemyState.ATTACK
		return Vector3.ZERO
		
	nav.target_position = player.global_position
	var dir := (nav.get_next_path_position() - global_position).normalized()
	return dir * move_speed

func attack_player(delta: float, dist: float) -> void:
	if dist > attack_range:
		state = EnemyState.CHASE
		return
	if attack_timer <= 0.0:
		attack_timer = attack_cooldown
		player.take_damage(attack_damage)
		print("Enemy attacked player for ", attack_damage)
		var dir := (player.global_position - global_position).normalized()
		player.apply_knockback(dir, player_knockback_force)
		player.combat_feedback.play_hit_feedback(0.25)

func take_damage(amount: float) -> void:
	current_hp -= amount

	var damage_number := DAMAGE_NUMBER_SCENE.instantiate() as DamageNumber
	get_tree().current_scene.add_child(damage_number)
	damage_number.global_position = $DamageNumberAnchor.global_position
	damage_number.setup(amount)

	print(name, " HP: ", current_hp)

	if current_hp <= 0.0:
		die()

func die() -> void:
	print(name, " died")
	queue_free()

func apply_knockback(direction: Vector3, force: float) -> void:
	knockback_velocity = direction * force
