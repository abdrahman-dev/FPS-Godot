class_name State
extends Node

signal transition(new_state: StringName)

var player: CharacterBody3D

func enter() -> void:
	pass

func exit() -> void:
	pass

func update(_delta: float) -> void:
	pass

func physics_update(_delta: float) -> void:
	pass

func handle_dash(delta: float) -> bool:
	player.dash_cooldown_left -= delta

	if player.dash_time_left > 0:
		player.dash_time_left -= delta
		if player.dash_time_left <= 0:
			player.is_dashing = false

	if player.is_dashing:
		player.velocity = player.dash_direction * player.dash_speed
		return true

	if Input.is_action_just_pressed("dash") and player.dash_cooldown_left <= 0.0:
		player.start_dash()
		return true

	return false
