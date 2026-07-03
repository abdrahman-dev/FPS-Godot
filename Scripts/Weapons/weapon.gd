class_name Weapon
extends Node3D

var damage: float = 25.0
var knockback_force: float = 8.0
var is_attacking: bool = false
var player: Player

func equip() -> void:
	pass

func unequip() -> void:
	pass

func attack(shape_cast: ShapeCast3D) -> void:
	pass

func update(_delta: float) -> void:
	pass
