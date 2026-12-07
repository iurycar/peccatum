extends State
class_name FallState

@export var tracking_angular_speed: float = 15.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animation_name = "Jump Loop"
	can_move = true

func enter() -> void:
	super.enter()

func physics_update(delta: float) -> void:
    # ----------------------------------------------
	# >> TODO: Implement air control and movement while falling.
    # Some itens or class abilities can allow the player to control the fall, or even stop it.
    # Such as parachuting or gliding mechanics.
    # Or double jump mechanics.
    # ----------------------------------------------

    # -------------------
    # For gliding mechanics, can check if the player is holding a specific item, like a glider
    # and apply a reduced gravity or upward force to simulate gliding.
    # While consuming stamina.
    # -------------------

    # -------------------
    # For double jump mechanics, can check if the player has a double jump ability
    # and if they have already used it, and if not, allow them to jump again while in the air.
    # -------------------

	var input_dir = input_controller.movement_input
	if input_dir.length() > 0.1:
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

	if player.is_on_floor():
		state_machine.transition_to("Land")
		return
	player.move_and_slide()