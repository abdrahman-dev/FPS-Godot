class_name CombatFeedback
extends Node

@export var freeze_duration: float = 0.030
@export var freeze_time_scale: float = 0.05
@export var hit_shake_strength: float = 0.02

@onready var camera_control: Node = $"../CameraControl"

var _freezing: bool = false
var _freeze_until_msec: int = 0


func play_hit_feedback(shake_override: float = -1.0) -> void:
	freeze()
	shake(shake_override)


func freeze() -> void:
	if _freezing:
		return
	_freezing = true
	Engine.time_scale = freeze_time_scale
	_freeze_until_msec = Time.get_ticks_msec() + int(freeze_duration * 1000.0)


func shake(strength_override: float) -> void:
	var strength := hit_shake_strength if strength_override < 0.0 else strength_override
	camera_control.add_shake(strength)


func _process(_delta: float) -> void:
	if _freezing and Time.get_ticks_msec() >= _freeze_until_msec:
		Engine.time_scale = 1.0
		_freezing = false
