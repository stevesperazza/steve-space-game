extends CharacterBody3D

## First-person room controller and terminal interaction.
@export var walk_speed: float = 4.5
@export var mouse_sensitivity: float = 0.002
@export var terminal_interaction_distance: float = 2.5

const GRAVITY: float = 9.8
const LOOK_LIMIT: float = deg_to_rad(85.0)

@onready var head: Node3D = $Head
@onready var room_camera: Camera3D = $Head/Camera3D
@onready var interior: Node3D = get_node("../..")
@onready var space_scene: Node3D = get_node("../../SpaceScene")
@onready var space_camera: Camera3D = get_node("../../SpaceScene/SpaceCamera")
@onready var terminal: Node3D = get_node("../TerminalBody")

var look_captured := true
var piloting_view := false
var camera_control_paused := false

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	space_scene.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_SPACE and not event.echo:
		camera_control_paused = event.pressed
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if camera_control_paused else (Input.MOUSE_MODE_CAPTURED if look_captured else Input.MOUSE_MODE_VISIBLE)
		return

	if event is InputEventMouseMotion and look_captured and not camera_control_paused:
		if piloting_view:
			space_scene.handle_pilot_mouse(event.relative)
		else:
			rotate_y(-event.relative.x * mouse_sensitivity)
			head.rotate_x(-event.relative.y * mouse_sensitivity)
			head.rotation.x = clampf(head.rotation.x, -LOOK_LIMIT, LOOK_LIMIT)
	elif event is InputEventKey and event.pressed and not event.echo:
		if piloting_view and event.keycode == KEY_F:
			_leave_terminal()
		elif not piloting_view and event.keycode == KEY_E:
			if global_position.distance_to(terminal.global_position) <= terminal_interaction_distance:
				_enter_terminal()
	elif event.is_action_pressed("ui_cancel"):
		_toggle_mouse_capture()

func _physics_process(delta: float) -> void:
	if piloting_view:
		space_scene.update_flight(delta)
		return

	var input := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		input.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		input.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		input.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		input.y += 1.0

	input = input.normalized()
	var direction := (global_transform.basis * Vector3(input.x, 0.0, input.y)).normalized()
	velocity.x = direction.x * walk_speed
	velocity.z = direction.z * walk_speed

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0

	move_and_slide()

func _enter_terminal() -> void:
	piloting_view = true
	space_scene.visible = true
	space_scene.set_flying(true)
	space_camera.make_current()

func _leave_terminal() -> void:
	piloting_view = false
	space_scene.set_flying(false)
	space_scene.visible = false
	room_camera.make_current()

func _toggle_mouse_capture() -> void:
	look_captured = not look_captured
	if not camera_control_paused:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if look_captured else Input.MOUSE_MODE_VISIBLE
