extends Node
class_name AnimationController

@export var anim_tree: AnimationTree

@onready var player: CharacterBody3D = get_parent() as CharacterBody3D
@onready var camera_controller: Node = get_parent().get_node_or_null("CameraController")

const MOVE_TRANSITION := "parameters/Movement/move_transition/transition_request"
const COMBAT_TRANSITION := "parameters/Combat/combat_transition/transition_request"
const FEEDBACK_TRANSITION := "parameters/Feedback/feedback_transition/transition_request"
const DODGE_TRANSITION := "parameters/Movement/dodge_transition/transition_request"

enum Mode { MOVEMENT, COMBAT, FEEDBACK, DODGE }

# Const to hold the names of the animation libraries for different weapon types
# Standardized to match the naming convention used in the AnimationTree
const LIBRARY := { 
	"SWORD": "Sword", 
	"GREATSWORD": "GreatSword", 
	"STAFF": "Staff", 
	"DAGGER": "Dagger", 
	"SHIELD": "Shield",
	"UNARMED": "Unarmed",
	"ONEHANDED": "OneHanded",
	"TWOHANDED": "TwoHanded"
}
const COMBO_SLOTS := ["light_1", "light_2", "light_3", "heavy_1", "heavy_2", "heavy_3"]

var initial_library := LIBRARY["TWOHANDED"]
var current_library := initial_library
var state_machine: AnimationNodeStateMachinePlayback
var current_mode: Mode = Mode.MOVEMENT
var anim_player: AnimationPlayer

func _ready() -> void:
	if not anim_tree:
		anim_tree = get_parent().get_node_or_null("AnimationTree")
	
	if not anim_tree:
		push_error("AnimationController: AnimationTree não encontrada!")
		return
		
	anim_tree.active = true
	state_machine = anim_tree.get("parameters/playback")
	anim_player = anim_tree.get_node_or_null(anim_tree.anim_player)

	equip_weapon_animations(initial_library)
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
		Mode.FEEDBACK:
			state_machine.travel("Feedback")
		Mode.DODGE:
			state_machine.travel("Dodge")


func handle_animation(anim_name: String) -> void:
	if not anim_tree:
		return
	anim_name = anim_name.to_lower().replace(" ", "_")
	
	if current_mode == Mode.MOVEMENT:
		anim_tree.set(MOVE_TRANSITION, anim_name)
	elif current_mode == Mode.COMBAT:
		anim_tree.set(COMBAT_TRANSITION, anim_name)
	elif current_mode == Mode.FEEDBACK:
		anim_tree.set(FEEDBACK_TRANSITION, anim_name)
	elif current_mode == Mode.DODGE:
		anim_tree.set(DODGE_TRANSITION, anim_name)



func equip_weapon_animations(library_key: String) -> void:
	var key := library_key.to_upper()

	if LIBRARY.has(key):
		current_library = LIBRARY[key]
		anim_tree.set("parameters/Combat/combat_library", current_library)
	else:
		push_error("AnimationController: Invalid animation library: %s" % library_key)
		return

	var root_sm := anim_tree.tree_root as AnimationNodeStateMachine
	var combat_tree := root_sm.get_node("Combat") as AnimationNodeBlendTree

	if not combat_tree or not anim_player:
		push_error("AnimationController: Combat blend tree or AnimationPlayer not found!")
		return

	for slot in COMBO_SLOTS:
		if not combat_tree.has_node(slot):
			continue
			
		var anim_node := combat_tree.get_node(slot) as AnimationNodeAnimation
		if not anim_node:
			continue
		
		var full_anim_name := "%s/%s" % [current_library, slot]

		if anim_player.has_animation(full_anim_name):
			anim_node.animation = full_anim_name
		elif anim_player.has_animation("Unarmed/" + slot):
			anim_node.animation = "Unarmed/" + slot

func get_max_combo_steps(attack_type: String) -> int:
	if not anim_player:
		return 0
	
	var count := 0
	for i in range(1, 4):
		var full_name := "%s/%s_%d" % [current_library, attack_type, i]
		if anim_player.has_animation(full_name):
			count += 1
		else:
			break
	
	return max(count, 1)
