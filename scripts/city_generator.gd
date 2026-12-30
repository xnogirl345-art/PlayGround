extends Node3D

const NAVY := Color("11142e")
const CONCRETE := Color("28243f")
const PINK := Color("ff3da8")
const CYAN := Color("2bdfff")
const GOLD := Color("ffb34d")

func _ready() -> void:
	_build_district()

func _material(color: Color, glow: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.83
	if glow:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = 1.7
	return m

func _box(parent: Node3D, name: String, pos: Vector3, size: Vector3, color: Color, solid: bool = false, glow: bool = false) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.name = name
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.position = pos
	mesh.material_override = _material(color, glow)
	parent.add_child(mesh)
	if solid:
		var body := StaticBody3D.new()
		body.position = pos
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.add_child(collision)
		add_child(body)
	return mesh

func _building(x: float, z: float, w: float, d: float, h: float, index: int) -> void:
	var colors := [Color("24213c"), Color("30213e"), Color("1d2b45"), Color("3a2645")]
	var shell_color: Color = colors[index % colors.size()]
	_box(self, "Building_%02d" % index, Vector3(x, h * 0.5, z), Vector3(w, h, d), shell_color, true)
	# Roof cap, fire-escape ledges, and simple repeating neon window bands.
	_box(self, "RoofLip_%02d" % index, Vector3(x, h + 0.08, z), Vector3(w + 0.28, 0.16, d + 0.28), Color("4a3457"), false)
	var face_z := z - d * 0.5 - 0.035
	var rows := int(h / 1.7)
	for row in range(1, rows):
		var y := row * 1.7
		for col in range(maxi(2, int(w / 1.4))):
			var spacing := w / (maxi(2, int(w / 1.4)) + 1)
			var wx := x - w * 0.5 + spacing * (col + 1)
			var neon: Color = PINK if (col + row + index) % 5 == 0 else (CYAN if (col * 3 + row + index) % 7 == 0 else Color("605d86"))
			_box(self, "Window", Vector3(wx, y, face_z), Vector3(0.42, 0.92, 0.055), neon, false, neon == PINK or neon == CYAN)
	# Occasional rooftop water tank and glowing signboard.
	if index % 2 == 0:
		_box(self, "WaterTank", Vector3(x + w * 0.24, h + 0.72, z), Vector3(1.5, 1.3, 1.5), Color("373349"), false)
	_box(self, "NeonSign", Vector3(x, minf(h - 1.3, 7.0), face_z - 0.08), Vector3(minf(w * 0.68, 3.0), 0.34, 0.08), PINK if index % 2 == 0 else CYAN, false, true)

func _build_district() -> void:
	# One compact playable neighborhood; perimeter buildings make a readable skyline.
	_box(self, "DistrictGround", Vector3(0, -0.28, 0), Vector3(104, 0.5, 104), Color("17162b"), true)
	_box(self, "MainRoad", Vector3(0, -0.015, 0), Vector3(18, 0.04, 104), Color("10111f"))
	_box(self, "CrossRoad", Vector3(0, -0.005, 0), Vector3(104, 0.04, 13), Color("10111f"))
	# Crosswalk stripes and road lane marks.
	for side in [-1, 1]:
		for i in range(7):
			_box(self, "Crosswalk", Vector3(side * (10.5 + i * 1.05), 0.025, -8.3), Vector3(0.55, 0.025, 3.0), Color("b8b8d1"))
	for z in range(-48, 52, 8):
		_box(self, "LaneDash", Vector3(0, 0.03, z), Vector3(0.18, 0.02, 3.5), GOLD, false, true)
	# Sidewalk rings and plaza paving.
	for x in [-13.0, 13.0]: _box(self, "Sidewalk", Vector3(x, 0.03, 0), Vector3(8, 0.12, 104), Color("39344d"))
	for z in [-11.0, 11.0]: _box(self, "Sidewalk", Vector3(0, 0.03, z), Vector3(104, 0.12, 8), Color("39344d"))
	_box(self, "Plaza", Vector3(-2, 0.08, -2), Vector3(10, 0.12, 9), Color("40324f"))
	# Repeating curbs, street lamps, bollards and benches.
	for z in range(-44, 49, 11):
		for side in [-1, 1]:
			var lx := side * 17.0
			_box(self, "LampPost", Vector3(lx, 2.5, z), Vector3(0.12, 5.0, 0.12), Color("42415b"))
		_box(self, "LampGlow", Vector3(side * 17.0, 5.05, z), Vector3(0.75, 0.14, 0.75), CYAN if z % 2 == 0 else PINK, false, true)
		_box(self, "Bench", Vector3(side * 14.3, 0.55, z + 2.2), Vector3(2.0, 0.18, 0.55), Color("70415e"))
	# Small corner shops, storefront awnings and raised rooftop-to-rooftop traversal ledges.
	var positions := [Vector3(-29, 0, -29), Vector3(0, 0, -36), Vector3(29, 0, -29), Vector3(-37, 0, 0), Vector3(37, 0, 1), Vector3(-29, 0, 31), Vector3(0, 0, 37), Vector3(29, 0, 31)]
	var heights := [17.0, 27.0, 21.0, 33.0, 25.0, 22.0, 31.0, 18.0]
	for i in range(positions.size()):
		var p: Vector3 = positions[i]
		_building(p.x, p.z, 14.0 if absf(p.x) > 20 else 17.0, 13.0, heights[i], i)
	# Intentionally safe raised walkways: roof access ledges on two low blocks.
	_box(self, "RoofTraverse", Vector3(-29, 8.7, -18.0), Vector3(3.0, 0.45, 9.0), Color("453653"), true)
	_box(self, "RoofTraverse", Vector3(0, 13.7, -25.0), Vector3(3.0, 0.45, 8.0), Color("453653"), true)
	# Background skyline silhouettes (no collision to reduce physics cost).
	for i in range(18):
		var x := -52.0 + float(i % 6) * 20.8
		var z := -57.0 - floor(float(i) / 6.0) * 4.5
		var h := 35.0 + float((i * 13) % 29)
		_box(self, "Skyline", Vector3(x, h * 0.5, z), Vector3(12.0, h, 10.0), Color("17172e"))
