extends CharacterBody3D

@export var gravity: float = -20
@export var max_stamina: float = 100.0
@export var stamina_regen_rate: float = 15.0
@export var stamina_exhausted: bool = false
@export var stamina_recovery_threshold: float = 100.0

var paused: bool = false
var current_stamina: float = 100.0
var invincible: bool = false

@onready var state_machine: Node = $StateMachine
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	current_stamina = max_stamina
	stamina_recovery_threshold = max_stamina


func get_player_gravity() -> Vector3:
	return Vector3(0, gravity, 0)


func _process(delta: float) -> void:
	if state_machine and state_machine.get("current_state"):
		if state_machine.current_state.name != "Run":
			current_stamina = min(current_stamina + stamina_regen_rate * delta, max_stamina)
	
	if stamina_exhausted and current_stamina >= stamina_recovery_threshold:
		stamina_exhausted = false
		print("Stamina recovered!")

	print("Current Stamina: %f, Exhausted: %s" % [current_stamina, str(stamina_exhausted)])
