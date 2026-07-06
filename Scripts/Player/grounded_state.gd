extends State

func physics_update(delta: float) -> void:

	if handle_dash(delta):
		return

	player.jump_buffer_timer -= delta

	if not player.is_on_floor():
		transition.emit("AirState")
		return

	player.coyote_timer = player.coyote_time

	if Input.is_action_just_pressed("jump"):
		player.jump_buffer_timer = player.jump_buffer_time

	if player.jump_buffer_timer > 0.0 and player.coyote_timer > 0.0:
		player.jump_buffer_timer = 0.0
		player.coyote_timer = 0.0
		player.velocity.y = player.jump_velocity
		player.play_jump_sound()
		transition.emit("AirState")
		return

	player.velocity.y = min(player.velocity.y, -player.ground_stick_force)

	var direction: Vector3 = player.get_movement_direction()

	var speed: float = player.walk_speed
	var acceleration: float = player.ground_acceleration

	if player.is_sprinting():
		speed = player.sprint_speed
		acceleration = player.sprint_acceleration

	var h_speed := Vector2(player.velocity.x, player.velocity.z).length()
	if not player.is_sprinting() and h_speed > player.walk_speed:
		acceleration = player.sprint_deceleration

	var target_velocity: Vector3 = direction * speed

	if direction != Vector3.ZERO:
		player.velocity.x = move_toward(
			player.velocity.x,
			target_velocity.x,
			acceleration * delta
		)
		player.velocity.z = move_toward(
			player.velocity.z,
			target_velocity.z,
			acceleration * delta
		)
	else:
		player.velocity.x = move_toward(
			player.velocity.x,
			0.0,
			player.ground_friction * delta
		)
		player.velocity.z = move_toward(
			player.velocity.z,
			0.0,
			player.ground_friction * delta
		)
