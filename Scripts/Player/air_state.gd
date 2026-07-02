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

	player.velocity += player.get_gravity() * delta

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

	# Air movement is weaker than ground (this is key)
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
