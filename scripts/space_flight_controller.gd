extends Node3D

## Keyboard-steered ship with a mouse-controlled trailing camera.
@export var flight_speed: float = 8.0
@export var acceleration_rate: float = 4.0
@export var brake_rate: float = 12.0
@export var mouse_sensitivity: float = 0.0025
@export var camera_distance: float = 9.0
@export var camera_height: float = 3.2
@export var pitch_rate: float = 1.2
@export var yaw_rate: float = 1.2
@export var roll_rate: float = 1.5

@onready var ship: Node3D = $Ship
@onready var camera: Camera3D = $SpaceCamera

var flying := false
var camera_yaw := 0.0
var camera_pitch := 0.0
var current_speed := 0.0

func set_flying(enabled: bool) -> void:
	flying = enabled
	if flying:
		_update_camera(1.0)

func handle_pilot_mouse(relative: Vector2) -> void:
	if not flying:
		return
	camera_yaw -= relative.x * mouse_sensitivity
	camera_pitch = clampf(
		camera_pitch - relative.y * mouse_sensitivity,
		deg_to_rad(-55.0),
		deg_to_rad(55.0)
	)

func update_flight(delta: float) -> void:
	if not flying:
		return

	if Input.is_key_pressed(KEY_W):
		ship.rotate_object_local(Vector3.RIGHT, -pitch_rate * delta)
	if Input.is_key_pressed(KEY_S):
		ship.rotate_object_local(Vector3.RIGHT, pitch_rate * delta)
	if Input.is_key_pressed(KEY_A):
		ship.rotate_object_local(Vector3.UP, -yaw_rate * delta)
	if Input.is_key_pressed(KEY_D):
		ship.rotate_object_local(Vector3.UP, yaw_rate * delta)
	if Input.is_key_pressed(KEY_Z):
		ship.rotate_object_local(Vector3.BACK, -roll_rate * delta)
	if Input.is_key_pressed(KEY_C):
		ship.rotate_object_local(Vector3.BACK, roll_rate * delta)

	var strafe := 0.0
	if Input.is_key_pressed(KEY_Q):
		strafe -= 1.0
	if Input.is_key_pressed(KEY_E):
		strafe += 1.0

	var accelerating := (
		Input.is_key_pressed(KEY_Q)
		or Input.is_key_pressed(KEY_E)
		or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	)
	if accelerating and not Input.is_key_pressed(KEY_CTRL):
		current_speed = move_toward(current_speed, flight_speed, acceleration_rate * delta)
	else:
		current_speed = move_toward(current_speed, 0.0, brake_rate * delta)

	var movement := ship.global_basis.z
	if strafe != 0.0:
		movement += ship.global_basis.x * strafe
	ship.global_position += movement.normalized() * current_speed * delta

	_update_camera(delta)

func _update_camera(delta: float) -> void:
	var orbit_basis := ship.global_basis * Basis(Vector3.UP, camera_yaw) * Basis(Vector3.RIGHT, camera_pitch)
	var target_camera_position := ship.global_position + orbit_basis * Vector3(0.0, camera_height, -camera_distance)
	camera.global_position = camera.global_position.lerp(target_camera_position, minf(delta * 5.0, 1.0))
	camera.look_at(ship.global_position + ship.global_basis.z * 3.0, Vector3.UP)
