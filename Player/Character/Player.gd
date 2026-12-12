extends CharacterBody3D

@export var walk_speed: float = 4.5
@export var run_speed: float = 7.5
@export var touch_sensitivity: float = 0.005

@onready var camera_pivot: Node3D = $CameraPivot
var move_input: Vector2 = Vector2.ZERO
var is_running: bool = false
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag and event.position.x > get_viewport().get_visible_rect().size.x * 0.35:
		rotate_y(-event.relative.x * touch_sensitivity)
		camera_pivot.rotate_x(-event.relative.y * touch_sensitivity)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-45.0), deg_to_rad(35.0))

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	var input_vec = move_input
	if input_vec == Vector2.ZERO:
		input_vec = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	var speed = run_speed if is_running else walk_speed
	var direction = (transform.basis * Vector3(input_vec.x, 0.0, input_vec.y)).normalized()

	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)
		velocity.z = move_toward(velocity.z, 0.0, speed)

	move_and_slide()

