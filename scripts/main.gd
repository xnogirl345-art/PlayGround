extends Node3D

const PlayerScript = preload("res://scripts/player_controller.gd")
const CityScript = preload("res://scripts/city_generator.gd")
const UIScript = preload("res://scripts/mobile_controls.gd")

func _ready() -> void:
	var city := Node3D.new()
	city.name = "City"
	city.set_script(CityScript)
	add_child(city)
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 1.2, 0)
	player.set_script(PlayerScript)
	player.add_to_group("hero")
	add_child(player)
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("100d2c")
	sky_mat.sky_horizon_color = Color("53305e")
	sky_mat.ground_bottom_color = Color("110f25")
	sky_mat.ground_horizon_color = Color("38274f")
	sky.sky_material = sky_mat
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("8e78bd")
	environment.ambient_light_energy = 0.42
	environment.fog_enabled = true
	environment.fog_light_color = Color("33214b")
	environment.fog_density = 0.008
	world_env.environment = environment
	add_child(world_env)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-42, -25, 0)
	moon.light_color = Color("aab7ff")
	moon.light_energy = 0.68
	moon.shadow_enabled = true
	add_child(moon)
	var ui := Control.new()
	ui.name = "MobileControls"
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.set_script(UIScript)
	add_child(ui)
