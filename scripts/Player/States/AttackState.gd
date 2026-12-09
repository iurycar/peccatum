extends State
class_name AttackState

@export var attack_slowdown: float = 12.0

var lunge_velocity: Vector3 = Vector3.ZERO
var last_weapon_type: String = ""
var all_weapons_info: Dictionary = {}
var current_weapon_info: Dictionary = {}

var current_step: int = 0
var max_combo_steps: int = 3
var attack_timer: float = 0.0
var total_duration: float = 0.0
var attack_type: String = "light" # "light" or "heavy"


func _ready() -> void:
	animation_mode = AnimationController.Mode.COMBAT
	can_move = false
	_load_attack_info()


func enter() -> void:
	super.enter()
	current_step = 0
	var current_weapon_type = player.get_current_weapon_type()
	_change_weapon_info(current_weapon_type)
	execute_combo_transition()


func exit() -> void:
	super.exit()
	attack_timer = 0.0
	lunge_velocity = Vector3.ZERO
	current_step = 0
	state_machine.reset_combo()


func physics_update(delta: float) -> void:
	attack_timer -= delta
	var elapsed_time = total_duration - attack_timer

	if elapsed_time >= _get_cut_time() and current_step < max_combo_steps:
		if _consume_next_queued_attack():
			execute_combo_transition()
			return
	
	if attack_timer <= 0.0:
		finish_attack()
		return

	# Apply gradual lunge movement during the attack animation window [start_ratio, end_ratio]
	var progress := clampf(elapsed_time / total_duration, 0.0, 1.0)
	var start_ratio := _get_lunge_start_ratio()
	var end_ratio := _get_lunge_end_ratio()

	if end_ratio > start_ratio and progress >= start_ratio and progress <= end_ratio:
		player.velocity.x = lerp(player.velocity.x, lunge_velocity.x, 15.0 * delta)
		player.velocity.z = lerp(player.velocity.z, lunge_velocity.z, 15.0 * delta)
	else:
		player.velocity.x = lerp(player.velocity.x, 0.0, attack_slowdown * delta)
		player.velocity.z = lerp(player.velocity.z, 0.0, attack_slowdown * delta)

	player.velocity.y += player.get_player_gravity().y * delta
	player.move_and_slide()


func execute_combo_transition() -> void:
	max_combo_steps = animation_controller.get_max_combo_steps(attack_type)

	if current_step >= max_combo_steps:
		finish_attack()
		return

	current_step += 1
	state_machine.combo_counter = current_step

	var cost := _get_stamina_cost()
	player.status.reduce_stamina(cost)

	animation_name = "%s_%d" % [attack_type, current_step] # Ex: "light_1", "light_2", "heavy_1", etc.
	if animation_controller:
		animation_controller.set_mode(animation_mode)
		animation_controller.handle_animation(animation_name)

	total_duration = _get_combo_duration()
	attack_timer = total_duration
	attack_lunge()


func finish_attack() -> void:
	state_machine.reset_combo()
	state_machine.input_queue = state_machine.input_queue.filter(
		func(inp): return inp["action"] != ("attack_" + attack_type)
	)

	if input_controller.movement_input.length() > 0.1:
		if input_controller.is_sprinting:
			state_machine.transition_to("Run")
		else:
			state_machine.transition_to("Walk")
	else:
		state_machine.transition_to("Idle")



func attack_lunge() -> void:
	var forward := player.global_transform.basis.z
	forward.y = 0.0
	forward = forward.normalized()

	var impulse := _get_combo_impulse()
	lunge_velocity = forward * impulse


func _consume_next_queued_attack() -> bool:
	# Check if there's a queued attack in the state machine's input queue that matches the current attack type
	for i in range(state_machine.input_queue.size()):
		var action: String = state_machine.input_queue[i]["action"]
		if action == "attack_light" or action == "attack_heavy":
			state_machine.input_queue.remove_at(i)
			var next_type := "light" if action == "attack_light" else "heavy"

			if next_type != attack_type:
				attack_type = next_type
				current_step = 0
				state_machine.reset_combo()
			return true
	return false


# -------------------------------
# HELPERS OF READING ATTACK INFO FROM JSON FILE
# -------------------------------
func _get_attack_value(suffix: String) -> float:
	if current_weapon_info.is_empty():
		return 0.0
	var section := "%s_attack" % attack_type
	var key := "%s_COMBO_%d_%s" % [attack_type.to_upper(), current_step, suffix]
	return float(current_weapon_info.get(section, {}).get(key, 0.0))

func _get_combo_duration() -> float:
	return _get_attack_value("DURATION")

func _get_cut_time() -> float:
	return _get_attack_value("CUT_TIME")

func _get_combo_impulse() -> float:
	return _get_attack_value("IMPULSE")

func _get_lunge_start_ratio() -> float:
	return _get_attack_value("START_LUNGE_RATIO")

func _get_lunge_end_ratio() -> float:
	return _get_attack_value("END_LUNGE_RATIO")

func _get_stamina_cost() -> float:
	var key := "%s_ATTACK_COST" % attack_type.to_upper()
	return float(current_weapon_info.get("stamina_cost", {}).get(key, 0.0))


func _load_attack_info() -> void:
	# Load attack duration, cut time, and stamina cost from the json file
	var file = FileAccess.open("res://data/AnimationAttackInfo.json", FileAccess.READ)
	if not file:
		push_error("AttackState: Failed to open AnimationAttackInfo.json")
		return

	var data = JSON.parse_string(file.get_as_text())
	if not data:
		push_error("AttackState: Failed to parse AnimationAttackInfo.json")
		return
	
	all_weapons_info = data


func _change_weapon_info(weapon_type: String) -> void:
	weapon_type = weapon_type.to_upper()
	if weapon_type == last_weapon_type:
		return

	if not all_weapons_info.has(weapon_type):
		push_error("AttackState: No attack info found for weapon type: %s" % weapon_type)
		return
	
	last_weapon_type = weapon_type
	current_weapon_info = all_weapons_info[weapon_type]
