class_name DamageNumber
extends Node3D

@export var base_color: Color = Color(1, 0.65, 0.15)
@export var crit_color: Color = Color(1, 0.15, 0.1)
@export var shake_str: float = 0.025
@export var crit_threshold: float = 30.0

@onready var label: Label3D = $Label3D

var _elapsed: float = 0.0
var _duration: float = 0.55
var _start_pos: Vector3
var _target_pos: Vector3
var _is_crit: bool = false
var _start_rot: float
var _end_rot: float
var _wobble_amp: float
var _wobble_speed: float
var _wobble_dir: Vector3
var _shake_target: Vector3
var player: Player


func _ready() -> void:
	await get_tree().physics_frame
	player = get_tree().get_first_node_in_group("player") as Player


func setup(amount: float) -> void:
	label.text = str(roundi(amount))

	_is_crit = amount > crit_threshold or randf() < 0.15
	var c := crit_color if _is_crit else base_color
	c = Color.from_hsv(
		clamp(c.h + randf_range(-0.03, 0.03), 0.0, 1.0),
		clamp(c.s + randf_range(-0.05, 0.0), 0.0, 1.0),
		1.0
	)
	label.modulate = c
	label.modulate.a = 0.0

	global_position += Vector3(
		randf_range(-0.18, 0.18),
		randf_range(-0.05, 0.12),
		randf_range(-0.18, 0.18)
	)

	_start_rot = deg_to_rad(randf_range(-10.0, 10.0))
	_end_rot = _start_rot + deg_to_rad(randf_range(-5.0, 5.0))
	rotation.z = _start_rot

	scale = Vector3.ONE * 0.2

	_start_pos = global_position
	_target_pos = _start_pos + Vector3(
		randf_range(-0.15, 0.15),
		randf_range(0.8, 1.0),
		randf_range(-0.15, 0.15)
	)

	_wobble_amp = randf_range(0.04, 0.09)
	_wobble_speed = randf_range(4.0, 7.0)
	_wobble_dir = Vector3(
		randf_range(-1.0, 1.0),
		0.0,
		randf_range(-1.0, 1.0)
	).normalized()

	var peak_scale := 1.6 if _is_crit else 1.35
	var s := shake_str * (2.5 if _is_crit else 1.0)
	var tween := create_tween()
	tween.set_parallel(true)

	tween.tween_property(self, "scale", Vector3.ONE * peak_scale, 0.07)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 1.0, 0.04)
	tween.tween_property(label, "outline_size", 14 if _is_crit else 10, 0.1)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	for i in 8:
		tween.tween_property(self, "_shake_target", Vector3(
			randf_range(-s, s), randf_range(-s, s), 0
		), 0.01)
	tween.tween_property(self, "_shake_target", Vector3.ZERO, 0.025)

	tween.chain().tween_property(self, "scale", Vector3.ONE, 0.06)
	tween.chain().tween_property(label, "modulate:a", 0.0, 0.22)
	tween.chain().tween_property(label, "outline_size", 6, 0.15)

	if _is_crit and player:
		player.combat_feedback.play_hit_feedback(0.15)

	_elapsed = 0.0


func _process(delta: float) -> void:
	_elapsed += delta
	var t := minf(_elapsed / _duration, 1.0)

	var e := 1.0 - pow(1.0 - t, 3.0)
	var base := _start_pos.lerp(_target_pos, e)

	var wobble := sin(_elapsed * _wobble_speed * TAU) * _wobble_amp * (1.0 - t)
	base += _wobble_dir * wobble

	global_position = base
	position += _shake_target

	rotation.z = lerpf(_start_rot, _end_rot, t)

	if _elapsed >= _duration:
		queue_free()
