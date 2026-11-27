extends Node3D

## Mouse-steered, keyboard-driven ship with a trailing camera.
@export var flight_speed: float = 8.0
@export var mouse_sensitivity: float = 0.0025
@export var camera_distance: float = 9.0
@export var camera_height: float = 3.2

@onready var ship: Node3D = $Ship
@onready var camera: Camera3D = $SpaceCamera

var flying := false
var pitch := 0.0

func set_flying(enabled: bool) -> void:
	flying = enabled
	if flying:
		camera.global_position = ship.global_position - ship.global_basis.z * camera_distance + Vector3.UP * camera_height
		camera.look_at(ship.global_position + ship.global_basis.z * 3.0, Vector3.UP)

func handle_pilot_mouse(relative: Vector2) -> void:
	if not flying:
		return
	ship.rotate_y(-relative.x * mouse_sensitivity)
	pitch = clampf(pitch - relative.y * mouse_sensitivity, deg_to_rad(-55.0), deg_to_rad(55.0))
	ship.rotation.x = pitch

func update_flight(delta: float) -> void:
	if not flying:
		return

	var input := Vector2.ZERO
	if Input.is_key_pressed(KEY_A):
		input.x -= 1.0
	if Input.is_key_pressed(KEY_D):
		input.x += 1.0
	if Input.is_key_pressed(KEY_W):
		input.y += 1.0
	if Input.is_key_pressed(KEY_S):
		input.y -= 1.0

	if input.length_squared() > 0.0:
		input = input.normalized()
		var direction := (ship.global_basis * Vector3(input.x, 0.0, input.y)).normalized()
		ship.global_position += direction * flight_speed * delta

	var forward := ship.global_basis.z
	var target_camera_position := ship.global_position - forward * camera_distance + Vector3.UP * camera_height
	camera.global_position = camera.global_position.lerp(target_camera_position, minf(delta * 5.0, 1.0))
	camera.look_at(ship.global_position + forward * 3.0, Vector3.UP)
