extends Node
class_name StateMachine

@export var input_buffer_time: float = 0.25

var inicial_state: State

var current_state: State
var states: Dictionary = {}

var player: CharacterBody3D
var animation_tree: AnimationTree
var input_controller: InputController
var animation_controller: AnimationController

var input_queue: Array = []
var last_hit: Dictionary = {} # Stores hit data for HitSmall/HitBig states

func _ready() -> void:
	await get_tree().process_frame
	
	player = get_parent() as CharacterBody3D
	if not player:
		push_error("StateMachine must be a child of CharacterBody3D")
		return
	
	animation_tree = player.get_node_or_null("AnimationTree")
	if not animation_tree:
		push_warning("AnimationTree not found on Player!")
	
	animation_controller = player.get_node_or_null("AnimationController")
	if not animation_controller:
		push_warning("AnimationController not found on Player!")

	_setup_input_controller()
	_setup_states()
	_enter_inicial_state()
	

func _process(delta: float) -> void:
	if current_state:
		current_state.update(delta)


func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)


func _unhandled_input(event: InputEvent) -> void:
	if current_state:
		current_state.handle_input(event)


func transition_to(state_name: String) -> void:
	# Transition to a new state by name. If the state exists and is different from the current state, exit the current state and enter the new one.
	var new_state = states.get(state_name.to_lower())
	if not new_state or new_state == current_state:
		return
	
	if current_state:
		current_state.exit()
	current_state = new_state
	current_state.enter()

	call_deferred("process_queued_actions")



func queue_input(action: String, priority: int = 0) -> void:
	# Remove expired inputs from the queue
	var now = Time.get_ticks_msec() / 1000.0
	input_queue = input_queue.filter(func(item):
		return now - item["time"] < input_buffer_time
	)

	input_queue.append({"action": action, "priority": priority, "time": now})
	input_queue.sort_custom(func(a, b):
		return int(b["priority"]) - int(a["priority"])
	)


func process_input_queue(_delta: float) -> void:
	# Remove expired inputs from the queue
	var now = Time.get_ticks_msec() / 1000.0
	input_queue = input_queue.filter(func(item):
		return now - item["time"] < input_buffer_time
	)
	process_queued_actions()


func process_queued_actions() -> void:
	# Process the input queue, attempting to execute actions in order of priority. If an action is successfully executed, it is removed from the queue. Up to 3 actions can be processed per call to avoid overwhelming the state machine.
	if input_queue.is_empty() or not input_controller:
		return
	
	var i := 0
	var processed := 0

	while i < input_queue.size() and processed < 3:
		var action = str(input_queue[i]["action"])
		if input_controller.try_execute_action(action):
			input_queue.remove_at(i)
			processed += 1
		else:
			i += 1


func _setup_input_controller() -> void:
	input_controller = get_node_or_null("InputController")
	if not input_controller:
		input_controller = InputController.new()
		input_controller.name = "InputController"
		add_child(input_controller)
	
	input_controller.state_machine = self
	input_controller.player = player


func _setup_states() -> void:
	for child in get_children():
		if child is State and child != input_controller:
			var state_name = child.name.to_lower()
			states[state_name] = child
			if state_name.ends_with("state"):
				states[state_name.replace("state", "")] = child
			
			child.state_machine = self
			child.player = player
			child.animation_tree = animation_tree
			child.input_controller = input_controller
			child.animation_controller = animation_controller
			
			if animation_tree and animation_tree.active:
				var playbook = animation_tree.get("parameters/playback")
				if playbook:
					child.animation_player = playbook


func _enter_inicial_state() -> void:
	if inicial_state:
		current_state = inicial_state
		current_state.enter()
		return
	
	var idle_state = states.get("idle")
	if idle_state:
		current_state = idle_state
		current_state.enter()


# BUFFERS HELPERS (used by Attack states)
func has_buffered_input(action: String) -> bool:
	for item in input_queue:
		if item["action"] == action:
			return true
	return false


func consume_buffered_input(action: String) -> void:
	for i in range(input_queue.size()):
		if str(input_queue[i]["action"]) == action:
			input_queue.remove_at(i)
			return

# COMBO TRACKING (used by Attack states)
var combo_counter: int = 0
func get_combo_count() -> int:
	return combo_counter

func increment_combo() -> void:
	combo_counter += 1

func reset_combo() -> void:
	combo_counter = 0


func get_current_state_name() -> String:
	return current_state.name if current_state.name else ""
