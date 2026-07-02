extends State

func physics_update(delta: float) -> void:

	player.dash_cooldown_left -= delta

	if player.dash_time_left > 0:
		player.dash_time_left -= delta
		if player.dash_time_left <= 0:
			player.is_dashing = false

	if player.is_dashing:
		player.velocity = player.dash_direction * player.dash_speed
		return

	if Input.is_action_just_pressed("dash") and player.dash_cooldown_left <= 0.0:
		player.dash_direction = player.get_movement_direction()
		if player.dash_direction == Vector3.ZERO:
			player.dash_direction = -player.transform.basis.z
		player.dash_time_left = player.dash_duration
		player.dash_cooldown_left = player.dash_cooldown
		player.is_dashing = true
		player.get_node("CameraControl").trigger_dash_effect(player.dash_duration)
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
		transition.emit("AirState")
		return

	var direction: Vector3 = player.get_movement_direction()

	var speed: float = player.walk_speed
	var acceleration: float = player.ground_acceleration

	if player.is_sprinting():
		speed = player.sprint_speed
		acceleration = player.sprint_acceleration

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
