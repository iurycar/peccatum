extends Node3D

@export var follow_speed := 15.0
@export var base_follow_speed := 15.0
@export var dodge_follow_speed := 60.0
@export var increment_camera_speed: bool = false
@export var increment_timer: float = 0.0
@export var max_lag_distance := 1.2
@export var h_sensitivity := 0.003
@export var v_sensitivity := 0.003
@export var joy_h_sensitivity := 2.5 # Radians per second
@export var joy_v_sensitivity := 2.5 # Radians per second
@export var invert_joy_v := false
@export var h_acceleration := 11.0
@export var v_acceleration := 11.0
@export var cam_v_max_deg := 75.0
@export var cam_v_min_deg := -45.0
@export var capture_mouse_on_ready := true

@export var base_fov := 75.0
@export var sprint_fov := 90.0
@export var fov_change_speed := 8.0

@onready var player: Node = get_parent() as Node
@onready var h_pivot: Node3D = $h
@onready var v_spring_arm: Node3D = $h/v
@onready var player_camera: Camera3D = $h/v/PlayerCamera

var mouse_is_captured := true
var camrot_h := 0.0
var camrot_v := 0.0

func _ready() -> void:
	camrot_h = h_pivot.rotation.y
	camrot_v = v_spring_arm.rotation.x
	mouse_is_captured = capture_mouse_on_ready
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if mouse_is_captured else Input.MOUSE_MODE_VISIBLE
	follow_speed = base_follow_speed

func _physics_process(delta: float) -> void:
	print("Follow Speed: %f" % follow_speed)
	print("Increment Camera Speed: %s" % str(increment_camera_speed))
	var parent := get_parent() as Node3D
	if not parent:
		return

	var joy_input := Input.get_vector("cam_left", "cam_right", "cam_down", "cam_up")
	if joy_input != Vector2.ZERO:
		var y_dir := -1.0 if invert_joy_v else 1.0
		camrot_h += -joy_input.x * joy_h_sensitivity * delta
		camrot_v += joy_input.y * joy_v_sensitivity * y_dir * delta

	camrot_v = clamp(camrot_v, deg_to_rad(cam_v_min_deg), deg_to_rad(cam_v_max_deg))
	
	h_pivot.rotation.y = lerpf(h_pivot.rotation.y, camrot_h, delta * h_acceleration)
	v_spring_arm.rotation.x = lerpf(v_spring_arm.rotation.x, camrot_v, delta * v_acceleration)

	var target_speed := base_follow_speed

	if increment_camera_speed:
		if increment_timer > 0.0:
			increment_timer -= delta
		else:
			increment_camera_speed = false

		var camera_forward := -player_camera.global_transform.basis.z
		var player_movement_dir := Vector3(player.velocity.x, 0, player.velocity.z).normalized()
		var camera_movement_dir := Vector3(camera_forward.x, 0, camera_forward.z).normalized()

		if player_movement_dir != Vector3.ZERO and camera_movement_dir != Vector3.ZERO:
			var angle_between := rad_to_deg(player_movement_dir.angle_to(camera_movement_dir))
			if angle_between > 150.0:
				target_speed = dodge_follow_speed

	if target_speed > follow_speed:
		follow_speed = target_speed
	else:
		follow_speed = lerpf(follow_speed, target_speed, clampf(10.0 * delta, 0.0, 1.0))

	var weight := clampf(follow_speed * delta, 0.0, 1.0)
	global_position = global_position.lerp(parent.global_position, weight)

	var diff := global_position - parent.global_position
	if diff.length() > max_lag_distance:
		global_position = parent.global_position + diff.normalized() * max_lag_distance


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and mouse_is_captured:
		camrot_h += -event.relative.x * h_sensitivity
		camrot_v += event.relative.y * v_sensitivity
		
	if event.is_action_pressed("toggle_mouse_capture"):
		switch_mouse()


func switch_mouse() -> void:
	mouse_is_captured = not mouse_is_captured
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if mouse_is_captured else Input.MOUSE_MODE_VISIBLE


func get_increment_camera_speed() -> bool:
	return increment_camera_speed

func set_increment_camera_speed(value: bool) -> void:
	increment_camera_speed = value
	if value:
		increment_timer = 0.5