extends Node3D

var target: CharacterBody3D
var camera: Camera3D
var distance := 6.5
var pitch := -0.12
var desired_pitch := -0.12
var yaw := 0.0
var look_touching := false
var last_touch := Vector2.ZERO

func _ready() -> void:
	target = get_parent() as CharacterBody3D
	camera = Camera3D.new()
	camera.name = "FollowCamera"
	camera.current = true
	camera.fov = 72.0
	camera.near = 0.12
	camera.far = 190.0
	add_child(camera)
	camera.position = Vector3(0, 1.0, distance)
	camera.look_at(Vector3.ZERO, Vector3.UP)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		yaw -= event.relative.x * 0.004
		desired_pitch = clampf(desired_pitch - event.relative.y * 0.003, -0.75, 0.42)
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP: distance = maxf(3.0, distance - 0.6)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN: distance = minf(10.0, distance + 0.6)

func _process(delta: float) -> void:
	if not is_instance_valid(target): return
	pitch = lerpf(pitch, desired_pitch, 7.0 * delta)
	global_position = global_position.lerp(target.global_position + Vector3.UP * 1.0, 9.0 * delta)
	rotation.y = yaw
	rotation.x = pitch
	var speed := Vector2(target.velocity.x, target.velocity.z).length()
	camera.fov = lerpf(camera.fov, 72.0 + clampf(speed * 0.65, 0, 7), 3.5 * delta)
	camera.position.z = lerpf(camera.position.z, distance, 5.0 * delta)
	camera.position.y = 0.85 + speed * 0.018
