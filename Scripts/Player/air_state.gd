extends State

func physics_update(delta: float) -> void:

	if handle_dash(delta):
		return

	var gravity: Vector3 = player.get_gravity()

	if player.velocity.y < 0.0:
		gravity *= player.fall_gravity_multiplier
	elif player.velocity.y > 0.0 and not Input.is_action_pressed("jump"):
		gravity *= player.low_jump_gravity_multiplier

	player.velocity += gravity * delta

	player.jump_buffer_timer -= delta
	player.coyote_timer -= delta

	if Input.is_action_just_pressed("jump"):
		player.jump_buffer_timer = player.jump_buffer_time

	if player.is_on_floor():

		if player.jump_buffer_timer > 0.0:
			player.jump_buffer_timer = 0.0
			player.velocity.y = player.jump_velocity
			return

		transition.emit("GroundedState")
		return

	var direction: Vector3 = player.get_movement_direction()

	if direction != Vector3.ZERO:
		var h_vel := Vector2(player.velocity.x, player.velocity.z)
		var h_dir := Vector2(direction.x, direction.z).normalized()
		var current_speed := h_vel.length()
		if current_speed > 1.0:
			var dot := h_vel.normalized().dot(h_dir)
			if dot > 0.0:
				var max_strafe: float = player.sprint_speed * 1.3
				if current_speed < max_strafe:
					var accel: float = player.air_strafe_accel * dot * delta * 60.0
					player.velocity.x += direction.x * accel
					player.velocity.z += direction.z * accel
					var new_speed: float = Vector2(player.velocity.x, player.velocity.z).length()
					if new_speed > max_strafe:
						var scale: float = max_strafe / new_speed
						player.velocity.x *= scale
						player.velocity.z *= scale

	var air_speed: float = player.walk_speed * 0.65
	var air_accel: float = player.air_acceleration

	var target_velocity: Vector3 = direction * air_speed

	player.velocity.x = move_toward(
		player.velocity.x,
		target_velocity.x,
		air_accel * delta
	)

	player.velocity.z = move_toward(
		player.velocity.z,
		target_velocity.z,
		air_accel * delta
	)
