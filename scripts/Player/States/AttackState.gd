extends State
class_name AttackState

@export var attack_duration: float = 0.5
@export var recovery_duration: float = 0.3

var attack_timer: float = 0.0
var in_recovery: bool = false
var attack_type: String = "light" # "light" or "heavy"


func _ready() -> void:
	animation_mode = AnimationController.Mode.COMBAT
	can_move = false


func enter() -> void:
	_start_combo_step()


func _start_combo_step() -> void:
	var max_steps := animation_controller.get_max_combo_steps(attack_type)

	if state_machine.get_combo_count() >= max_steps:
		state_machine.reset_combo()

	state_machine.increment_combo()
	var step: int = state_machine.get_combo_count()

	animation_name = "%s_%d" % [attack_type, step] # Ex: "light_1", "light_2", "heavy_1", etc.
	
	if animation_controller:
		animation_controller.set_mode(animation_mode)
		animation_controller.handle_animation(animation_name)

	attack_timer = attack_duration
	in_recovery = false


func physics_update(delta: float) -> void:
	attack_timer -= delta

	if attack_timer <= 0.0 and not in_recovery:
		in_recovery = true
		attack_timer = recovery_duration

	elif attack_timer <= 0.0 and in_recovery:
		if state_machine.has_buffered_input("attack_light"):
			state_machine.consume_buffered_input("attack_light")
			if attack_type != "light":
				state_machine.reset_combo()

			attack_type = "light"
			_start_combo_step()
			return
		
		elif state_machine.has_buffered_input("attack_heavy"):
			state_machine.consume_buffered_input("attack_heavy")
			if attack_type != "heavy":
				state_machine.reset_combo()

			attack_type = "heavy"
			_start_combo_step()
			return

		state_machine.reset_combo()
		state_machine.transition_to("Idle")
		return
		
	player.velocity.y += player.get_player_gravity().y * delta
	player.move_and_slide()
