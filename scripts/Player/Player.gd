extends CharacterBody3D

@export var gravity: float = -20

var paused: bool = false
var speed_multiplier: float = 1.0

@onready var state_machine: Node = $StateMachine
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var inventory: Node = $Inventory
@onready var status: Node = $Status

func _ready() -> void:
	pass


func get_player_gravity() -> Vector3:
	return Vector3(0, gravity, 0)


func _process(delta: float) -> void:
	if state_machine and state_machine.get("current_state"):
		if not state_machine.current_state.name in ["Attack", "Run", "Jump", "Fall", "Land"]:
			status.regenerate_stamina(delta)

	if status.stamina_exhausted and status.current_stamina >= status.stamina_recovery_threshold:
		status.stamina_exhausted = false

	if inventory.current_weight > inventory.max_weight:
		status.stamina_exhausted = true

	print("Current Stamina: %f, Exhausted: %s" % [status.current_stamina, str(status.stamina_exhausted)])
