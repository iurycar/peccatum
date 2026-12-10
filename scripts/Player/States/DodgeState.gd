extends State
class_name DodgeState

@export var dodge_speed: float = 15.0
@export var dodge_duration: float = 0.5
@export var i_frame_start: float = 0.1
@export var i_frame_end: float = 0.45

var dodge_timer: float = 0.0
var dodge_direction: Vector3 = Vector3.ZERO

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	can_move = false

func enter() -> void:
	super.enter()
	dodge_speed = player.status.get_speed("Dodge")

	player.camera_controller.set_increment_camera_speed(true)

	dodge_timer = dodge_duration
	dodge_direction = Vector3.ZERO

	if input_controller and input_controller.has_method("get_movement_input"):
		dodge_direction = input_controller.get_movement_input()

	if dodge_direction == Vector3.ZERO:
		dodge_direction = player.global_transform.basis.z
	
	if dodge_direction != Vector3.ZERO:
		dodge_direction = dodge_direction.normalized()
		animation_controller.set_mode(AnimationController.Mode.DODGE)

		# Change the player's animation based on the dodge direction
		if dodge_direction.dot(player.global_transform.basis.z) > 0.5:
			animation_controller.handle_animation("dodge_forward")
		elif dodge_direction.dot(player.global_transform.basis.z) < -0.5:
			animation_controller.handle_animation("dodge_backward")
		elif dodge_direction.dot(player.global_transform.basis.x) > 0.5:
			animation_controller.handle_animation("dodge_right")
		else:
			animation_controller.handle_animation("dodge_left")

func exit() -> void:
	super.exit()
	player.camera_controller.set_increment_camera_speed(false)
	player.status.invincible = false

func physics_update(delta: float) -> void:
	dodge_timer -= delta

	var t := dodge_duration - dodge_timer
	player.status.invincible = (t >= i_frame_start and t <= i_frame_end)

	player.velocity.x = dodge_direction.x * dodge_duration
	player.velocity.z = dodge_direction.z * dodge_speed

	if not player.is_on_floor():
		player.velocity.y += player.get_player_gravity().y * delta

	player.move_and_slide()

	if dodge_timer <= 0.0:
		player.status.invincible = false
		state_machine.transition_to("Idle")
