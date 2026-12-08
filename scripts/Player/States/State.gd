extends Node
class_name State

@export var animation_mode: AnimationController.Mode = AnimationController.Mode.MOVEMENT
@export var animation_name: String = ""
@export var can_move: bool = true

var state_machine: Node
var player: CharacterBody3D
var animation_tree: AnimationTree
var animation_player: AnimationNodeStateMachinePlayback
var input_controller: InputController
var animation_controller: AnimationController

func enter() -> void:
	if animation_controller:
		animation_controller.set_mode(animation_mode)
		if animation_name != "":
			animation_controller.handle_animation(animation_name)
	
func change_animation(new_animation_name: String) -> void:
	if animation_name == new_animation_name:
		return

	animation_name = new_animation_name
	if animation_controller and animation_name != "":
		animation_controller.handle_animation(animation_name)

func exit() -> void:
	pass

func handle_input(_event: InputEvent) -> void:
	pass

func update(_delta: float) -> void:
	pass
	
func physics_update(_delta: float) -> void:
	pass
