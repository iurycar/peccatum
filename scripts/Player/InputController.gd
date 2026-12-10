extends Node
class_name InputController

var player: CharacterBody3D
var state_machine: StateMachine

var movement_input: Vector2 = Vector2.ZERO
var is_sprinting: bool = false
var is_using_controller: bool = false
var input_strength: Vector2 = Vector2.ZERO

var jump_cost: float = 20.0  # Stamina cost for jumping
var dodge_cost: float = 20.0  # Stamina cost for dodging

@export var analog_deadzone: float = 0.1
@export var sprint_threshold: float = 0.75

func _process(_delta: float) -> void:
	if not state_machine or not player:
		return
	
	_poll_input()
	_handle_movement_input()


func _poll_input() -> void:
	# This function checks for specific input actions, such as jumping, and calls the appropriate handler functions.
	if Input.is_action_just_pressed("jump"):
		_handle_jump()

	if Input.is_action_just_pressed("light_attack"):
		_handle_attack("light")

	if Input.is_action_just_pressed("heavy_attack"):
		_handle_attack("heavy")
	
	if Input.is_action_just_pressed("dodge"):
		_handle_dodge()


func _handle_jump() -> void:
	if not state_machine.current_state:
		return
	
	var current_name := state_machine.current_state.name
	if current_name in ["Idle", "Walk", "Run"]:
		if not player.status.stamina_exhausted and player.status.current_stamina >= jump_cost:
			player.status.current_stamina = max(0.0, player.status.current_stamina - jump_cost)
			state_machine.transition_to("Jump")


func _handle_dodge() -> void:
	if not state_machine.current_state:
		return
	
	var current_name := state_machine.current_state.name
	if current_name in ["Idle", "Walk", "Run", "Attack"]:
		if not player.status.stamina_exhausted and player.status.current_stamina >= dodge_cost:
			player.status.reduce_stamina(dodge_cost)
			state_machine.transition_to("Dodge")


func _handle_attack(type: String) -> void:
	if player.status.stamina_exhausted:
		return
	
	if not state_machine.current_state:
		return
	
	var current_name := state_machine.current_state.name
	if current_name in ["Idle", "Walk", "Run"]:
		var attack_state := state_machine.states.get("attack") as AttackState
		if attack_state:
			attack_state.attack_type = type
		
		player.velocity = Vector3.ZERO  # Stop movement when starting an attack

		state_machine.reset_combo()
		state_machine.transition_to("Attack")

	elif current_name == "Attack":
		state_machine.queue_input("attack_"+type, 1)


func _handle_movement_input() -> void:
	# This function processes the player's movement input, determining the direction and strength of movement based on the input method (keyboard or controller) and applying deadzone logic for analog sticks.
	var raw_input := Input.get_vector("move_left", "move_right", "move_backward", "move_forward")
	
	is_using_controller = (Input.get_connected_joypads().size() > 0)
	if is_using_controller and raw_input != Vector2.ZERO:
		input_strength = Vector2(
			Input.get_axis("move_left", "move_right"),
			Input.get_axis("move_backward", "move_forward")
		)
	else:
		input_strength = raw_input
	
	if raw_input.length() < analog_deadzone:
		movement_input = Vector2.ZERO
	else:
		var normalized = raw_input.normalized()
		var scaled_magnitude = (raw_input.length() - analog_deadzone) / (1.0 - analog_deadzone)
		movement_input = normalized * scaled_magnitude
	
	_determine_sprint_state()
	if _should_update_movement_state():
		_update_movement_state()


func _determine_sprint_state() -> void:
	# This function determines whether the player is sprinting based on the input method and the strength of the input.
	
	# ------------
	# TODO: Implement controller speed detection based on analog stick pressure.
	#if is_using_controller and movement_input != Vector2.ZERO:
	#	var stick_pressure = max(abs(input_strength.x), abs(input_strength.y))
	#	is_sprinting = stick_pressure > sprint_threshold
	#	return
	# ------------
	is_sprinting = Input.is_action_pressed("sprint") and movement_input.length() > sprint_threshold


func _should_update_movement_state() -> bool:
	# This function checks if the player's movement state should be updated based on the current state and input.
	if not state_machine.current_state:
		return false
	return state_machine.current_state.name in ["Idle", "Walk", "Run"]


func _update_movement_state() -> void:
	# This function updates the player's movement state based on the current input and conditions.
	var current_name := state_machine.current_state.name
	if movement_input.length() < 0.1:
		if current_name != "Idle":
			state_machine.transition_to("Idle")
		return
	
	if is_sprinting and not player.status.stamina_exhausted:
		if current_name != "Run":
			state_machine.transition_to("Run")
		return
	
	if current_name != "Walk":
		state_machine.transition_to("Walk")


func get_movement_direction() -> Vector3:
	# This function calculates the movement direction based on the player's input and the camera's orientation.
	if movement_input.length() < 0.1:
		return Vector3.ZERO
	
	var camera = player.get_viewport().get_camera_3d()
	if not camera:
		return Vector3(movement_input.x, 0, movement_input.y).normalized()
	
	var forward = -camera.global_transform.basis.z
	forward.y = 0
	forward = forward.normalized()
	
	var right = camera.global_transform.basis.x
	right.y = 0
	right = right.normalized()
	
	return (forward * movement_input.y + right * movement_input.x).normalized()


func try_execute_action(action: String) -> bool:
	# This function attempts to execute an action based on the current state of the player and the input received.
	match action:
		"attack":
			if state_machine.current_state.name in ["Idle", "Walk", "Run"]:
				state_machine.transition_to("Attack")
				return true
	
			#if state_machine.current_state.name in ["JumpState", "FallState"]:
			#	state_machine.transition_to("AirAttack")
			#	return true
		"jump":
			_handle_jump()
			return true
		"dodge":
			_handle_dodge()
			return true	
	return false


# Functions to enable or disable input processing, useful for scenarios like pausing the game or during cutscenes.
func disable_input() -> void:
	set_process(false)

func enable_input() -> void:
	set_process(true)
