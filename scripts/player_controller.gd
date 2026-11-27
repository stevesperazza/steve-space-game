extends CharacterBody3D

## Simple first-person controller for the room prototype.
@export var walk_speed: float = 4.5
@export var mouse_sensitivity: float = 0.002

const GRAVITY: float = 9.8
const LOOK_LIMIT: float = deg_to_rad(85.0)

@onready var head: Node3D = $Head

var look_captured := true

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and look_captured:
		rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		head.rotation.x = clampf(head.rotation.x, -LOOK_LIMIT, LOOK_LIMIT)
	elif event.is_action_pressed("ui_cancel"):
		_toggle_mouse_capture()

func _physics_process(delta: float) -> void:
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

func _toggle_mouse_capture() -> void:
	look_captured = not look_captured
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if look_captured else Input.MOUSE_MODE_VISIBLE
