class_name TestSword
extends Weapon

func equip() -> void:
	damage = 25.0
	knockback_force = 12.0
	attack_range = 1.5
	print("TestSword equipped")

func unequip() -> void:
	print("TestSword unequipped")

func attack(shape_cast: ShapeCast3D) -> void:
	if is_attacking:
		return
	is_attacking = true

	shape_cast.force_shapecast_update()

	if shape_cast.is_colliding():
		var hit := shape_cast.get_collider(0)
		print("hit: ", hit.name)
		if hit is Enemy:
			hit.take_damage(damage)
			print("Hit " + hit.name + " for " + str(damage))

			var dir: Vector3 = (hit.global_position - player.global_position).normalized()
			hit.apply_knockback(dir, knockback_force)

			player.combat_feedback.play_hit_feedback()
			play_attack_animation()

	is_attacking = false
