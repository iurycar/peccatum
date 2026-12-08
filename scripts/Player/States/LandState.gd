extends State
class_name LandState

@export var landing_duration: float = 0.3

var landing_timer: float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animation_name = "Land"
	can_move = true

func enter() -> void:
	super.enter()
	landing_timer = landing_duration
	player.velocity.x *= 0.5
	player.velocity.z *= 0.5

func update(delta: float) -> void:
	landing_timer -= delta
	if landing_timer <= 0.0:
		if input_controller.movement_input.length() > 0.1:
			if input_controller.is_sprinting:
				state_machine.transition_to("Run")
			else:
				state_machine.transition_to("Walk")
		else:
			state_machine.transition_to("Idle")

func physics_update(delta: float) -> void:
	if not player.is_on_floor():
		player.velocity.y += player.get_player_gravity().y * delta

	player.velocity.x = lerp(player.velocity.x, 0.0, 10.0 * delta)
	player.velocity.z = lerp(player.velocity.z, 0.0, 10.0 * delta)
	
	player.move_and_slide()

	change_animation("Exhausted Idle" if player.status.stamina_exhausted else "Idle")
