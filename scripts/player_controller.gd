extends CharacterBody3D

const CameraScript = preload("res://scripts/camera_controller.gd")
const AnimScript = preload("res://scripts/animation_controller.gd")
const SwingScript = preload("res://scripts/web_swing.gd")
const PINK := Color("ff3da8")
const PALE := Color("f4f2ff")
const DARK := Color("17152a")
var speed_walk := 4.0
var speed_run := 7.2
var speed_sprint := 10.0
var jump_velocity := 7.5
var double_jump_available := true
var yaw := 0.0
var touch_move := Vector2.ZERO
var sprinting := false
var jump_queued := false
var swing_queued := false
var camera_pivot: Node3D
var anim: Node
var swing: Node
var visual: Node3D

func _ready() -> void:
	_input_map()
	collision_layer = 1
	collision_mask = 1
	floor_snap_length = 0.35
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.65
	var col := CollisionShape3D.new()
	col.shape = capsule
	col.position.y = 0.85
	add_child(col)
	visual = Node3D.new()
	visual.name = "HeroVisual"
	add_child(visual)
	_build_hero()
	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position.y = 1.35
	add_child(camera_pivot)
	camera_pivot.set_script(CameraScript)
	anim = Node.new()
	anim.set_script(AnimScript)
	add_child(anim)
	swing = Node.new()
	swing.set_script(SwingScript)
	add_child(swing)

func _input_map() -> void:
	var actions := {"move_forward": KEY_W, "move_back": KEY_S, "move_left": KEY_A, "move_right": KEY_D, "run": KEY_SHIFT, "jump": KEY_SPACE}
	for action in actions:
		if not InputMap.has_action(action): InputMap.add_action(action)
		var key := InputEventKey.new()
		key.physical_keycode = actions[action]
		InputMap.action_add_event(action, key)

func _mat(color: Color, emission: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.65
	if emission:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = 1.4
	return m

func _part(parent: Node3D, shape: Shape3D, pos: Vector3, scale: Vector3, color: Color, emission: bool = false) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	if shape is SphereShape3D:
		var sm := SphereMesh.new()
		sm.radius = (shape as SphereShape3D).radius
		sm.height = sm.radius * 2
		mesh.mesh = sm
	elif shape is BoxShape3D:
		var bm := BoxMesh.new()
		bm.size = (shape as BoxShape3D).size
		mesh.mesh = bm
	elif shape is CapsuleShape3D:
		var cm := CapsuleMesh.new()
		cm.radius = (shape as CapsuleShape3D).radius
		cm.height = (shape as CapsuleShape3D).height
		mesh.mesh = cm
	mesh.position = pos
	mesh.scale = scale
	mesh.material_override = _mat(color, emission)
	parent.add_child(mesh)
	return mesh

func _build_hero() -> void:
	# Fitted dark suit silhouette, oversized hooded jacket and iconic pink lenses.
	_part(visual, CapsuleShape3D.new(), Vector3(0, 0.82, 0), Vector3(0.74, 0.94, 0.62), DARK)
	_part(visual, CapsuleShape3D.new(), Vector3(0, 1.28, 0), Vector3(1.18, 0.96, 0.92), PALE)
	_part(visual, SphereShape3D.new(), Vector3(0, 2.08, 0), Vector3(0.42, 0.48, 0.4), PALE)
	# Hood back and pink lining peek around the neck.
	_part(visual, SphereShape3D.new(), Vector3(0, 1.82, 0.20), Vector3(0.5, 0.4, 0.36), PINK)
	_part(visual, SphereShape3D.new(), Vector3(0, 2.08, -0.12), Vector3(0.46, 0.45, 0.42), PALE)
	# Mask lens pair facing forward (-Z).
	_part(visual, SphereShape3D.new(), Vector3(-0.17, 2.1, -0.46), Vector3(0.16, 0.13, 0.055), PINK, true)
	_part(visual, SphereShape3D.new(), Vector3(0.17, 2.1, -0.46), Vector3(0.16, 0.13, 0.055), PINK, true)
	# Arms, jacket cuffs, legs and high-top shoes.
	for side in [-1.0, 1.0]:
		var arm := _part(visual, CapsuleShape3D.new(), Vector3(side * 0.61, 1.27, 0.02), Vector3(0.42, 0.77, 0.45), PALE)
		arm.rotation.z = side * -0.15
		_part(visual, SphereShape3D.new(), Vector3(side * 0.69, 0.77, 0.03), Vector3(0.24, 0.17, 0.25), PINK)
		_part(visual, CapsuleShape3D.new(), Vector3(side * 0.2, 0.4, 0), Vector3(0.28, 0.65, 0.28), DARK)
		_part(visual, BoxShape3D.new(), Vector3(side * 0.2, 0.08, -0.08), Vector3(0.36, 0.2, 0.52), PALE)
		_part(visual, BoxShape3D.new(), Vector3(side * 0.2, 0.18, -0.08), Vector3(0.32, 0.12, 0.48), PINK)
	# jacket hem accent and chest zip.
	_part(visual, BoxShape3D.new(), Vector3(0, 0.88, -0.29), Vector3(0.75, 0.045, 0.025), PINK, true)

func _physics_process(delta: float) -> void:
	var keys := Vector2.ZERO
	keys.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	keys.y = Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	var input_vec := keys + touch_move
	if input_vec.length() > 1.0: input_vec = input_vec.normalized()
	var cam_forward := Vector3.FORWARD.rotated(Vector3.UP, yaw)
	var cam_right := Vector3.RIGHT.rotated(Vector3.UP, yaw)
	var direction := (cam_right * input_vec.x - cam_forward * input_vec.y).normalized()
	var running := Input.is_action_pressed("run") or sprinting
	var top_speed := speed_sprint if running and input_vec.length() > 0.6 else (speed_run if input_vec.length() > 0.05 else speed_walk)
	if direction.length() > 0.01:
		velocity.x = move_toward(velocity.x, direction.x * top_speed, 24.0 * delta)
		velocity.z = move_toward(velocity.z, direction.z * top_speed, 24.0 * delta)
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-direction.x, -direction.z), 12.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 20.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 20.0 * delta)
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		double_jump_available = true
		if velocity.y < 0: velocity.y = -0.4
	if jump_queued or Input.is_action_just_pressed("jump"):
		if is_on_floor():
			velocity.y = jump_velocity
		elif double_jump_available:
			velocity.y = jump_velocity * 0.9
			double_jump_available = false
		jump_queued = false
	if swing_queued:
		swing.try_swing(self)
		swing_queued = false
	move_and_slide()
	anim.update_pose(visual, input_vec.length(), running, is_on_floor(), velocity.y, delta)

func camera_look(delta_yaw: float, delta_pitch: float) -> void:
	yaw -= delta_yaw
	if camera_pivot: camera_pivot.desired_pitch = clampf(camera_pivot.desired_pitch + delta_pitch, -0.75, 0.42)
