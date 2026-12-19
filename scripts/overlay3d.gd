extends Control
## HUD + touch controls for Hatchling 3D. Drawn in code; talks to main via `game`.

var game: Node = null
const Species := preload("res://scripts/species.gd")
var joy_active := false
var joy_id := -1
var joy_origin := Vector2.ZERO
var joy_vec := Vector2.ZERO
var orbit_id := -1
var orbit_last := Vector2.ZERO
var sprint_held := false
var btn_eat := Rect2()
var btn_sprint := Rect2()
var btn_play := Rect2()

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_delta: float) -> void:
	queue_redraw()

func _input(event: InputEvent) -> void:
	if game == null:
		return
	var vp := get_viewport_rect().size
	if event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if not game.started:
			if e.pressed and btn_play.has_point(e.position):
				game.start_game()
			return
		if e.pressed:
			if btn_eat.has_point(e.position):
				game.try_eat_drink()
			elif btn_sprint.has_point(e.position):
				sprint_held = true
			elif e.position.x < vp.x * 0.48 and e.position.y > vp.y * 0.35 and joy_id == -1:
				joy_id = e.index
				joy_active = true
				joy_origin = e.position
				joy_vec = Vector2.ZERO
			elif orbit_id == -1:
				orbit_id = e.index
				orbit_last = e.position
		else:
			if e.index == joy_id:
				joy_id = -1
				joy_active = false
				joy_vec = Vector2.ZERO
			if e.index == orbit_id:
				orbit_id = -1
			sprint_held = false
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if d.index == joy_id:
			var off := d.position - joy_origin
			if off.length() > 70.0:
				off = off.normalized() * 70.0
			joy_vec = off / 70.0
		elif d.index == orbit_id:
			game.orbit_camera(d.position - orbit_last)
			orbit_last = d.position
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if not game.started:
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and btn_play.has_point(mb.position):
				game.start_game()
			return
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and btn_eat.has_point(mb.position):
				game.try_eat_drink()
			elif mb.pressed and btn_sprint.has_point(mb.position):
				sprint_held = true
			elif mb.pressed and mb.position.x < vp.x * 0.48 and mb.position.y > vp.y * 0.35:
				joy_id = 99
				joy_active = true
				joy_origin = mb.position
				joy_vec = Vector2.ZERO
			elif mb.pressed:
				orbit_id = 98
				orbit_last = mb.position
			else:
				joy_id = -1
				orbit_id = -1
				joy_active = false
				joy_vec = Vector2.ZERO
				sprint_held = false
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if joy_id == 99:
			var off := mm.position - joy_origin
			if off.length() > 70.0:
				off = off.normalized() * 70.0
			joy_vec = off / 70.0
		elif orbit_id == 98:
			game.orbit_camera(mm.position - orbit_last)
			orbit_last = mm.position

func _center_text(center_x: float, y: float, text: String, font_size: int, color: Color, width: float = 400.0) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(center_x - width / 2.0, y), text,
		HORIZONTAL_ALIGNMENT_CENTER, width, font_size, color)

func _version_pill(center: Vector2, text: String, font_size: int) -> void:
	var tw := ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var rect := Rect2(center - Vector2(tw / 2.0 + 14, font_size * 0.85), Vector2(tw + 28, font_size * 1.7))
	draw_rect(rect, Color(0.02, 0.06, 0.04, 0.88))
	draw_rect(rect, Color(0.95, 0.80, 0.35), false, 2.5)
	_center_text(center.x, center.y + font_size * 0.36, text, font_size, Color(1.0, 0.88, 0.45), tw + 20)

func _bar(rect: Rect2, frac: float, color: Color, label: String) -> void:
	draw_rect(rect, Color(0, 0, 0, 0.45))
	var f := clampf(frac, 0.0, 1.0)
	draw_rect(Rect2(rect.position + Vector2(2, 2), Vector2((rect.size.x - 4) * f, rect.size.y - 4)), color)
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(8, rect.size.y - 5), label,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 1, 1, 0.95))

func _draw() -> void:
	if game == null:
		return
	var vp := get_viewport_rect().size
	var font := ThemeDB.fallback_font
	if not game.started:
		draw_rect(Rect2(Vector2.ZERO, vp), Color(0.04, 0.10, 0.07, 0.55))
		_center_text(vp.x * 0.5, vp.y * 0.30, "HATCHLING", 64, Color(0.95, 0.85, 0.55), vp.x)
		_center_text(vp.x * 0.5, vp.y * 0.30 + 44, "Godot 3D  ·  Jurassic Valley", 24, Color(0.85, 0.92, 0.80), vp.x)
		_center_text(vp.x * 0.5, vp.y * 0.40, "Hatch. Grow. Survive.  Left thumb: move · Right thumb: camera", 16, Color(0.92, 0.95, 0.88), vp.x)
		# Species cards (v0.3.2): who is who in the valley, from the table.
		var card_y := vp.y * 0.445
		for id in ["para", "trike", "compy", "raptor"]:
			var st: Dictionary = Species.get_species(id)
			var col := Color(0.55, 0.90, 0.55) if id == "para" else (Color(0.95, 0.55, 0.45) if id == "raptor" else Color(0.90, 0.92, 0.85))
			_center_text(vp.x * 0.5, card_y, "%s — %s" % [st["name"], st["role"]], 17, col, vp.x - 16)
			_center_text(vp.x * 0.5, card_y + 19, "+ %s" % st["strengths"], 13, Color(0.82, 0.90, 0.80), vp.x - 16)
			_center_text(vp.x * 0.5, card_y + 36, "− %s" % st["weaknesses"], 13, Color(0.92, 0.80, 0.72), vp.x - 16)
			card_y += 58
		btn_play = Rect2(vp.x * 0.5 - 110, vp.y * 0.80, 220, 62)
		draw_rect(btn_play, Color(0.16, 0.42, 0.20, 0.95))
		draw_rect(btn_play, Color(0.95, 0.85, 0.55), false, 3.0)
		_center_text(btn_play.position.x + 110, btn_play.position.y + 41, "PLAY", 30, Color.WHITE, 220)
		_version_pill(Vector2(vp.x * 0.5, vp.y - 34), "HATCHLING Godot 3D  v0.3.2", 20)
		return

	# Stat bars top-left
	var bw := minf(vp.x * 0.52, 230.0)
	_bar(Rect2(14, 16, bw, 22), game.hp / game.hp_max(), Color(0.75, 0.25, 0.22), "HP %d" % int(maxf(0.0, game.hp)))
	_bar(Rect2(14, 42, bw, 22), game.hunger / game.hunger_cap(), Color(0.35, 0.72, 0.30), "Food %d" % int(game.hunger))
	_bar(Rect2(14, 68, bw, 22), game.thirst / game.thirst_cap(), Color(0.25, 0.55, 0.90), "Water %d" % int(game.thirst))
	_bar(Rect2(14, 94, bw, 22), game.stamina / game.stamina_pool(), Color(0.92, 0.75, 0.25), "Stamina")
	_bar(Rect2(14, 120, bw, 22), game.growth_frac(), Color(0.75, 0.55, 0.95),
		"%s  ·  growth %d%%" % [game.stage_name(), int(game.growth_frac() * 100.0)])
	draw_string(font, Vector2(14, 166), "Day %d   %s" % [game.day, game.clock_text()],
		HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 1, 1, 0.92))
	draw_string(font, Vector2(14, 188), "Para: keen senses · deep stamina · thirsty",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.85, 0.92, 0.80, 0.85))
	if game.sense_warning != "":
		_center_text(vp.x * 0.5, vp.y * 0.145, game.sense_warning, 19, Color(1.0, 0.72, 0.45, 0.97), vp.x - 24)
	if game.toast != "":
		var tw := font.get_string_size(game.toast, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		var tsize := 22
		while tw > vp.x - 32.0 and tsize > 13:
			tsize -= 1
			tw = font.get_string_size(game.toast, HORIZONTAL_ALIGNMENT_LEFT, -1, tsize).x
		draw_rect(Rect2(10, vp.y * 0.20 - tsize - 8, vp.x - 20, tsize + 20), Color(0, 0, 0, 0.35))
		_center_text(vp.x * 0.5, vp.y * 0.20, game.toast, tsize, Color(1, 0.95, 0.75, 0.98), vp.x - 32.0)
	if game.prompt != "":
		_center_text(vp.x * 0.5, vp.y * 0.80, game.prompt, 20, Color(1, 1, 1, 0.95), vp.x)

	# Minimap top-right
	var mm_r := 52.0
	var mm_c := Vector2(vp.x - mm_r - 14, mm_r + 14)
	draw_circle(mm_c, mm_r, Color(0.05, 0.12, 0.08, 0.55))
	draw_arc(mm_c, mm_r, 0, TAU, 48, Color(1, 1, 1, 0.5), 2.0)
	var mm_scale := mm_r / 210.0
	# lake
	draw_circle(mm_c + Vector2(game.LAKE_C.x, game.LAKE_C.z) * mm_scale, game.LAKE_R * mm_scale, Color(0.25, 0.55, 0.90, 0.8))
	for d in game.wild:
		if d["species"] == "raptor":
			draw_circle(mm_c + Vector2(d["pos"].x, d["pos"].z) * mm_scale, 3.5, Color(0.95, 0.25, 0.2))
	draw_circle(mm_c + Vector2(game.player_pos.x, game.player_pos.z) * mm_scale, 4.5, Color(1, 0.95, 0.6))

	# Buttons bottom-right, inset from both edges (safe margin)
	var btn_w := 112.0
	var btn_h := 60.0
	var btn_x := vp.x - btn_w - 20.0
	btn_eat = Rect2(btn_x, vp.y - btn_h - 96.0, btn_w, btn_h)
	btn_sprint = Rect2(btn_x, vp.y - btn_h * 2.0 - 112.0, btn_w, btn_h)
	draw_rect(btn_eat, Color(0.13, 0.38, 0.17, 0.88))
	draw_rect(btn_eat, Color(1, 1, 1, 0.75), false, 2.0)
	_center_text(btn_eat.position.x + btn_w / 2.0, btn_eat.position.y + 38, game.eat_label(), 20, Color.WHITE, btn_w - 16.0)
	draw_rect(btn_sprint, Color(0.50, 0.34, 0.10, 0.88) if not sprint_held else Color(0.85, 0.60, 0.15, 0.95))
	draw_rect(btn_sprint, Color(1, 1, 1, 0.75), false, 2.0)
	_center_text(btn_sprint.position.x + btn_w / 2.0, btn_sprint.position.y + 38, "SPRINT", 20, Color.WHITE, btn_w - 16.0)

	# Joystick
	if joy_active:
		draw_circle(joy_origin, 62, Color(0.04, 0.10, 0.06, 0.34))
		draw_arc(joy_origin, 62, 0, TAU, 40, Color(1, 1, 1, 0.85), 3.0)
		draw_circle(joy_origin + joy_vec * 62.0, 26, Color(0.10, 0.28, 0.14, 0.75))
		draw_arc(joy_origin + joy_vec * 62.0, 26, 0, TAU, 32, Color(1, 1, 1, 0.9), 2.0)
	else:
		var hint := Vector2(86, vp.y - 110)
		draw_circle(hint, 52, Color(0.04, 0.10, 0.06, 0.26))
		draw_arc(hint, 52, 0, TAU, 40, Color(1, 1, 1, 0.65), 3.0)
		draw_circle(hint, 20, Color(0.10, 0.28, 0.14, 0.55))
	_version_pill(Vector2(vp.x - 58, vp.y - 26), "v0.3.2", 18)
