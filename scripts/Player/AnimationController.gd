extends Node
class_name AnimationController

@export var anim_tree: AnimationTree

const MOVE_TRANSITION := "parameters/Movement/move_transition/transition_request"
const COMBAT_TRANSITION := "parameters/Combat/combat_transition/transition_request"

enum Mode { MOVEMENT, COMBAT }

var state_machine: AnimationNodeStateMachinePlayback
var current_mode: Mode = Mode.MOVEMENT


func _ready() -> void:
	if not anim_tree:
		anim_tree = get_parent().get_node_or_null("AnimationTree")
	
	if not anim_tree:
		push_error("AnimationController: AnimationTree não encontrada!")
		return
		
	anim_tree.active = true
	state_machine = anim_tree.get("parameters/playback")
	
	if state_machine:
		state_machine.travel("Movement")


func set_mode(new_mode: Mode) -> void:
	if current_mode == new_mode or not state_machine:
		return
	current_mode = new_mode

	match current_mode:
		Mode.MOVEMENT:
			state_machine.travel("Movement")
		Mode.COMBAT:
			state_machine.travel("Combat")


func handle_animation(anim_name: String) -> void:
	if not anim_tree:
		return

	anim_name = anim_name.to_lower().replace(" ", "_")
	
	if current_mode == Mode.MOVEMENT:
		anim_tree.set(MOVE_TRANSITION, anim_name)
	elif current_mode == Mode.COMBAT:
		anim_tree.set(COMBAT_TRANSITION, anim_name)
