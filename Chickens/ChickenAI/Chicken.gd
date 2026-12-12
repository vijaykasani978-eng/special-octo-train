extends CharacterBody3D

@export var chicken_name_init: String = "Rani"
@export var breed_init: String = "Aseel"
@export var gender_init: String = "Female"
@export var grade_init: String = "B"
@export var height_init: float = 42.0
@export var weight_init: float = 2.4
@export var color_preset: String = "RedBrown"

var data: ChickenData
var move_speed: float = 1.6
var target_position: Vector3
var state: String = "IDLE"
var state_timer: float = 2.0
var has_egg: bool = false
var egg_timer: float = 25.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var body_mesh: MeshInstance3D = $BodyMesh
@onready var head_mesh: MeshInstance3D = $HeadMesh

func _ready() -> void:
	data = ChickenData.new()
	data.id = "CHK-" + str(randi() % 900 + 100)
	data.chicken_name = chicken_name_init
	data.breed = breed_init
	data.gender = gender_init
	data.grade = grade_init
	data.height_cm = height_init
	data.weight_kg = weight_init
	data.feather_color = color_preset
	_apply_breed_color()
	_pick_new_state()

func _apply_breed_color() -> void:
	var mat = StandardMaterial3D.new()
	mat.roughness = 0.75
	if color_preset == "Black":
		mat.albedo_color = Color(0.12, 0.12, 0.14, 1.0)
	elif color_preset == "White":
		mat.albedo_color = Color(0.95, 0.94, 0.90, 1.0)
	else:
		mat.albedo_color = Color(0.58, 0.24, 0.12, 1.0)
	if body_mesh:
		body_mesh.material_override = mat
	if head_mesh:
		head_mesh.material_override = mat

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	data.hunger = clamp(data.hunger + delta * 0.4, 0.0, 100.0)
	data.thirst = clamp(data.thirst + delta * 0.6, 0.0, 100.0)

	if data.gender == "Female" and not has_egg and data.hunger < 70.0:
		egg_timer -= delta
		if egg_timer <= 0.0:
			has_egg = true
			egg_timer = 30.0

	state_timer -= delta
	if state_timer <= 0.0:
		_pick_new_state()

	if state == "WALK":
		var dir = target_position - global_position
		dir.y = 0.0
		if dir.length() > 0.3:
			dir = dir.normalized()
			velocity.x = dir.x * move_speed
			velocity.z = dir.z * move_speed
			look_at(global_position + dir, Vector3.UP)
		else:
			state = "IDLE"
			velocity.x = 0.0
			velocity.z = 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)

	move_and_slide()

func _pick_new_state() -> void:
	if randf() < 0.65:
		state = "WALK"
		state_timer = randf_range(2.0, 4.5)
		target_position = Vector3(randf_range(-12.0, 12.0), global_position.y, randf_range(-12.0, 12.0))
	else:
		state = "IDLE"
		state_timer = randf_range(1.5, 3.0)

func feed(amount: float) -> void:
	data.hunger = clamp(data.hunger - amount, 0.0, 100.0)
	data.energy = clamp(data.energy + 15.0, 0.0, 100.0)
	state = "IDLE"
	state_timer = 2.0

func _input_event(_camera: Node, event: InputEvent, _pos: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed):
		var farm = get_tree().current_scene
		if farm and farm.has_method("select_chicken"):
			farm.select_chicken(self)

func to_dict() -> Dictionary:
	return {
		"name": data.chicken_name,
		"breed": data.breed,
		"hunger": data.hunger,
		"has_egg": has_egg
	}

