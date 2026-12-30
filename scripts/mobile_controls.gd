extends Control

var player: CharacterBody3D
var move_vector := Vector2.ZERO
var joystick_id := -1
var look_id := -1
var joy_origin := Vector2.ZERO
var jump_rect: Rect2
var sprint_rect: Rect2
var web_rect: Rect2
var is_sprinting := false
var comic_text := "THE CITY'S A LITTLE TOO QUIET..."
var comic_timer := 4.0

func _ready() -> void:
	player = get_tree().get_first_node_in_group("hero") as CharacterBody3D
	# Player is added immediately before this UI; group registration may happen next frame.
	if player == null:
		await get_tree().process_frame
		player = get_tree().get_first_node_in_group("hero") as CharacterBody3D
	set_process(true)

func _process(delta: float) -> void:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("hero") as CharacterBody3D
	comic_timer -= delta
	if comic_timer <= 0.0:
		comic_text = "TAP THE CITY. FIND YOUR RHYTHM." if comic_text.begins_with("THE") else "THE CITY'S A LITTLE TOO QUIET..."
		comic_timer = 8.5
	queue_redraw()

func _input(event: InputEvent) -> void:
	var size := get_viewport().get_visible_rect().size
	jump_rect = Rect2(size.x - 150, size.y - 148, 120, 120)
	sprint_rect = Rect2(size.x - 276, size.y - 102, 94, 82)
	web_rect = Rect2(size.x - 150, size.y - 285, 90, 86)
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < size.x * 0.42 and joystick_id == -1:
				joystick_id = event.index
				joy_origin = event.position
			elif jump_rect.has_point(event.position):
				if is_instance_valid(player): player.jump_queued = true
			elif sprint_rect.has_point(event.position):
				is_sprinting = true
				if is_instance_valid(player): player.sprinting = true
			elif web_rect.has_point(event.position):
				if is_instance_valid(player): player.swing_queued = true
			elif event.position.x > size.x * 0.42:
				look_id = event.index
		else:
			if event.index == joystick_id:
				joystick_id = -1
				move_vector = Vector2.ZERO
				if is_instance_valid(player): player.touch_move = Vector2.ZERO
			if event.index == look_id: look_id = -1
			if sprint_rect.has_point(event.position):
				is_sprinting = false
				if is_instance_valid(player): player.sprinting = false
	if event is InputEventScreenDrag:
		if event.index == joystick_id:
			var delta := event.position - joy_origin
			move_vector = Vector2(delta.x, delta.y).limit_length(68.0) / 68.0
			if is_instance_valid(player): player.touch_move = move_vector
		elif event.index == look_id and is_instance_valid(player):
			player.camera_look(event.relative.x * 0.006, event.relative.y * 0.004)

func _draw() -> void:
	var size := get_viewport().get_visible_rect().size
	jump_rect = Rect2(size.x - 150, size.y - 148, 120, 120)
	sprint_rect = Rect2(size.x - 276, size.y - 102, 94, 82)
	web_rect = Rect2(size.x - 150, size.y - 285, 90, 86)
	# Left analog pad.
	var base := joy_origin if joystick_id != -1 else Vector2(130, size.y - 132)
	draw_circle(base, 70, Color(0.08, 0.07, 0.16, 0.36))
	draw_arc(base, 70, 0, TAU, 48, Color(0.77, 0.67, 0.95, 0.62), 2.0, true)
	var knob := base + move_vector * 46.0
	draw_circle(knob, 29, Color(1.0, 0.23, 0.65, 0.52))
	draw_arc(knob, 29, 0, TAU, 40, Color(1, 0.8, 0.95, 0.78), 2.0, true)
	_draw_button(jump_rect, "JUMP", Color("ff4eae"), 28)
	_draw_button(sprint_rect, "RUN", Color("7046ac"), 21)
	_draw_button(web_rect, "WEB", Color("35d9ff"), 21)
	# Comic-style thought caption and objective card.
	var bubble := Rect2(size.x * 0.5 - 192, 22, 384, 58)
	draw_rect(bubble, Color(0.96, 0.94, 1.0, 0.91), true)
	draw_rect(bubble, Color("ff4eae"), false, 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(bubble.position.x + 16, bubble.position.y + 23), comic_text, HORIZONTAL_ALIGNMENT_CENTER, 352, 15, Color("21152e"))
	draw_string(ThemeDB.fallback_font, Vector2(bubble.position.x + 16, bubble.position.y + 44), "AFTERGLOW DISTRICT  •  ROAM / JUMP / SWING", HORIZONTAL_ALIGNMENT_CENTER, 352, 11, Color("644b7b"))
	draw_string(ThemeDB.fallback_font, Vector2(24, 34), "NEON THREAD", HORIZONTAL_ALIGNMENT_LEFT, 240, 22, Color("ff75c4"))
	draw_string(ThemeDB.fallback_font, Vector2(25, 55), "MOBILE PROTOTYPE   |   TOUCH RIGHT SIDE TO LOOK", HORIZONTAL_ALIGNMENT_LEFT, 360, 11, Color("d4d0e8"))

func _draw_button(rect: Rect2, label: String, color: Color, font_size: int) -> void:
	draw_circle(rect.get_center(), rect.size.x * 0.5, Color(color.r, color.g, color.b, 0.25))
	draw_arc(rect.get_center(), rect.size.x * 0.5, 0, TAU, 48, Color(color.r, color.g, color.b, 0.9), 3.0, true)
	draw_string(ThemeDB.fallback_font, rect.get_center() + Vector2(-font_size * 1.4, font_size * 0.35), label, HORIZONTAL_ALIGNMENT_CENTER, font_size * 2.8, font_size, Color.WHITE)
