extends State
class_name JumpState

@export var jump_force: float = 10.0
@export var air_control: float = 0.5
@export var move_speed: float = 3.5
@export var tracking_angular_speed: float = 15.0
@export var has_jumped: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animation_name = "Jump Start"
	can_move = true

func enter() -> void:
	super.enter()
	has_jumped = false

func physics_update(delta: float) -> void:
	if not has_jumped and player.is_on_floor():
		player.velocity.y = jump_force
		has_jumped = true

	var input_dir = input_controller.movement_input
	if input_dir.length() > 0.1:
		move_speed = player.status.get_speed("Jump")
		var camera := player.get_viewport().get_camera_3d()
		var forward: Vector3
		var right: Vector3

		if camera:
			forward = -camera.global_transform.basis.z
			right = camera.global_transform.basis.x
		else:
			forward = player.global_transform.basis.z
			right = player.global_transform.basis.x

		forward.y = 0
		right.y = 0
		forward = forward.normalized()
		right = right.normalized()

		var input_direction = (forward * input_dir.y + right * input_dir.x).normalized()
		var face_direction = player.transform.basis.z
		var angle = face_direction.signed_angle_to(input_direction, Vector3.UP)

		if abs(angle) >= tracking_angular_speed * delta:
			player.rotate_y(sign(angle) * tracking_angular_speed * delta)
		else:
			player.rotate_y(angle)

	player.velocity.y += player.get_player_gravity().y * delta

	if player.velocity.y < 0:
		state_machine.transition_to("Fall")
		return

	player.move_and_slide()