extends Node

@export var initial_state: State
var current_state: State
@onready var player: CharacterBody3D = get_parent()

func _ready() -> void:
	await player.ready
	
	for child in get_children():
		if child is State:
			child.player = player
			child.transition.connect(_on_child_transition)
	
	if initial_state:
		current_state = initial_state
	else:
		current_state = get_child(0) as State
		
	current_state.enter()

func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)

func _on_child_transition(new_state_name: StringName) -> void:
	var new_state := get_node(String(new_state_name)) as State
	if not new_state or new_state == current_state:
		return
		
	current_state.exit()
	current_state = new_state
	current_state.enter()
