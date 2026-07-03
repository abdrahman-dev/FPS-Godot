class_name WeaponController
extends Node

@onready var right_hand: Node3D = get_parent().get_node("WeaponPivot")
@onready var shape_cast: ShapeCast3D = get_parent().get_parent().get_parent().get_node("AttackCast")  # Head/AttackCast

var current_weapon: Weapon = null

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	if current_weapon:
		current_weapon.update(delta)

func equip(weapon_scene: PackedScene) -> void:
	if current_weapon:
		current_weapon.unequip()
		current_weapon.queue_free()
		current_weapon = null

	var instance := weapon_scene.instantiate() as Weapon
	if not instance:
		push_error("WeaponController: scene is not a Weapon")
		return

	instance.player = get_parent().get_parent() as Player
	right_hand.add_child(instance)
	current_weapon = instance
	current_weapon.equip()

func unequip() -> void:
	if not current_weapon:
		return
	current_weapon.unequip()
	current_weapon.queue_free()
	current_weapon = null

func attack() -> void:
	if current_weapon:
		current_weapon.attack(shape_cast)

func has_weapon() -> bool:
	return current_weapon != null
