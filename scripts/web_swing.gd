extends Node

var cooldown := 0.0
var line: MeshInstance3D

func _ready() -> void:
	line = MeshInstance3D.new()
	line.name = "WebLine"
	var mesh := ImmediateMesh.new()
	line.mesh = mesh
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color("ffc9ee")
	material.emission_enabled = true
	material.emission = Color("ff6ec6")
	line.material_override = material
	get_parent().add_child.call_deferred(line)

func try_swing(player: CharacterBody3D) -> void:
	if cooldown > 0.0: return
	cooldown = 0.65
	# Prototype traversal impulse: web anchor is a visible building point in facing direction.
	var forward := -player.global_basis.z
	var anchor := player.global_position + forward * 12.0 + Vector3.UP * 8.0
	player.velocity += forward * 9.0 + Vector3.UP * 8.5
	_draw_line(player.global_position + Vector3.UP * 1.7, anchor)

func _draw_line(a: Vector3, b: Vector3) -> void:
	if not is_instance_valid(line): return
	var mesh := line.mesh as ImmediateMesh
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES, line.material_override)
	mesh.surface_add_vertex(a)
	mesh.surface_add_vertex(b)
	mesh.surface_end()
	line.visible = true
	get_tree().create_timer(0.22).timeout.connect(func(): if is_instance_valid(line): line.visible = false)

func _process(delta: float) -> void:
	cooldown = maxf(0.0, cooldown - delta)
