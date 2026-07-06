class_name Weapon
extends Node3D

@export var weapon_name: StringName = &"Weapon"
@export var damage: float = 25.0
@export var knockback_force: float = 8.0
@export var attack_range: float = 1.2
@export var breathing_influence: float = 1.0

@export_group("Animation Names")
@export var idle_animation: StringName = &"idle"
@export var light_attack_animation: StringName = &"light_attack"
@export var heavy_attack_animation: StringName = &"heavy_attack"
@export var equip_animation: StringName = &"equip"
@export var unequip_animation: StringName = &"unequip"
@export var inspect_animation: StringName = &"inspect"

@onready var animation_player: AnimationPlayer = get_node_or_null("AnimationPlayer")
@onready var hit_point: Marker3D = get_node_or_null("HitPoint")

var is_attacking: bool = false
var player: Player

func play_attack_animation() -> void:
	_play_animation(light_attack_animation)

func play_heavy_attack_animation() -> void:
	_play_animation(heavy_attack_animation)

func play_equip_animation() -> void:
	_play_animation(equip_animation)

func play_unequip_animation() -> void:
	_play_animation(unequip_animation)

func play_inspect_animation() -> void:
	_play_animation(inspect_animation)

func _play_animation(name: StringName) -> void:
	if not animation_player or name == StringName():
		return
	if animation_player.has_animation(name):
		animation_player.play(name)

func equip() -> void:
	pass

func unequip() -> void:
	pass

func attack(shape_cast: ShapeCast3D) -> void:
	pass

func update(_delta: float) -> void:
	pass

func get_hit_position() -> Vector3:
	if hit_point:
		return hit_point.global_position
	return global_position


func _process(delta: float) -> void:
	if not animation_player or not player:
		return
	if not animation_player.is_playing():
		animation_player.play(idle_animation)
	var speed := Vector2(player.velocity.x, player.velocity.z).length()
	var target_scale: float = 1.0
	if speed > 0.1:
		target_scale = clamp(speed / 5.0, 0.5, 2.0)
	animation_player.speed_scale = lerp(animation_player.speed_scale, target_scale, delta * 5.0)
