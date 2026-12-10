extends CharacterBody3D

@export var gravity: float = -20
@export var current_weapon_type: String = ""

var paused: bool = false
var speed_multiplier: float = 1.0

@onready var state_machine: Node = $StateMachine
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animation_controller: Node = $AnimationController
@onready var camera_controller: Node = $CameraMount
@onready var inventory: Node = $Inventory
@onready var status: Node = $Status

func _ready() -> void:
	pass

func get_current_weapon_type() -> String:
	return current_weapon_type

func get_player_gravity() -> Vector3:
	return Vector3(0, gravity, 0)

func _process(delta: float) -> void:
	if status.current_stamina <= 0.0:
		status.stamina_exhausted = true
	
	if state_machine and state_machine.get("current_state"):
		if not state_machine.current_state.name in ["Attack", "Run", "Jump", "Fall", "Land"]:
			status.regenerate_stamina(delta)

	if current_weapon_type != inventory.equipped_weapon_type:
		current_weapon_type = inventory.equipped_weapon_type
		animation_controller.equip_weapon_animations(current_weapon_type)

	if inventory.current_weight > inventory.max_weight:
		status.stamina_exhausted = true

	print("Current Stamina: %f, Exhausted: %s" % [status.current_stamina, str(status.stamina_exhausted)])
