extends Control
## HUD + touch controls for Hatchling 3D. Drawn in code; talks to main via `game`.
##
## v0.3.3 multi-touch architecture: every pointer (touch index, or MOUSE_ID
## for the desktop mouse) gets ONE role at press time — "joy", "orbit",
## "sprint", "eat", "bite", "play" or "ignored" — stored in `touches`.
## The role never changes while that finger is down, and releasing a finger
## removes only its own entry. Joystick + orbit + SPRINT + EAT + BITE can
## therefore all be active at once (headline case: steer + orbit + sprint).
## Derived state (joy_vec, sprint_held, ...) is recomputed from `touches`
## after every event; input events are applied immediately in _input, so
## main's _process sees them the same frame (no one-frame lag).

var game: Node = null
const Species := preload("res://scripts/species.gd")
const MOUSE_ID := -100
const JOY_RADIUS := 70.0
var touches: Dictionary = {} # pointer id -> {role:String, pos:Vector2, origin:Vector2}
var joy_active := false
var joy_id := -1
var joy_origin := Vector2.ZERO
var joy_vec := Vector2.ZERO
var orbit_id := -1
var sprint_held := false
var eat_held := false
var bite_held := false
var eat_repeat_t := 0.0 # hold-to-repeat timer for EAT/DRINK
var btn_eat := Rect2()
var btn_sprint := Rect2()
var btn_bite := Rect2()
var btn_play := Rect2()
var hit_eat := Rect2() # hit areas are larger than the visuals
var hit_sprint := Rect2()
var hit_bite := Rect2()

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layout(get_viewport_rect().size)

## Button geometry, computed from the viewport (not only during _draw, so
## hit areas are valid before the first frame and after any resize).
## Right-thumb column, bottom up: EAT, SPRINT, BITE (largest, on top).
func _layout(vp: Vector2) -> void:
	var btn_w := 112.0
	var btn_h := 60.0
	var btn_x := vp.x - btn_w - 20.0
	btn_eat = Rect2(btn_x, vp.y - btn_h - 96.0, btn_w, btn_h)
	btn_sprint = Rect2(btn_x, vp.y - btn_h * 2.0 - 112.0, btn_w, btn_h)
	btn_bite = Rect2(vp.x - 124.0 - 16.0, vp.y - btn_h * 2.0 - 112.0 - 76.0, 124.0, 68.0)
	hit_eat = btn_eat.grow_individual(16, 7, 16, 7)
	hit_sprint = btn_sprint.grow_individual(16, 7, 16, 7)
	hit_bite = btn_bite.grow_individual(16, 7, 16, 7)
	btn_play = Rect2(vp.x * 0.5 - 110, vp.y * 0.80, 220, 62)

func _process(delta: float) -> void:
	_layout(get_viewport_rect().size)
	# EAT/DRINK hold-to-repeat: first bite is instant on press; holding
	# repeats after 0.45s, then every 0.35s (main's eat cooldown also gates).
	if eat_held and game != null and game.started:
		eat_repeat_t += delta
		if eat_repeat_t >= 0.45:
			eat_repeat_t = 0.10
			game.try_eat_drink()
	else:
		eat_repeat_t = 0.0
	queue_redraw()

func _role_taken(role: String) -> bool:
	for id in touches:
		if touches[id]["role"] == role:
			return true
	return false

## Recompute derived control state from the live pointer table.
func _sync() -> void:
	joy_active = false
	joy_id = -1
	joy_vec = Vector2.ZERO
	orbit_id = -1
	sprint_held = false
	eat_held = false
	bite_held = false
	for id in touches:
		var t: Dictionary = touches[id]
		match String(t["role"]):
			"joy":
				joy_active = true
				joy_id = id
				joy_origin = t["origin"]
				joy_vec = t["vec"]
			"orbit":
				orbit_id = id
			"sprint":
				sprint_held = true
			"eat":
				eat_held = true
			"bite":
				bite_held = true

func _press(id: int, pos: Vector2) -> void:
	if touches.has(id):
		return
	_layout(get_viewport_rect().size)
	var vp := get_viewport_rect().size
	var role := "ignored"
	if not game.started:
		if btn_play.has_point(pos):
			role = "play"
			game.start_game()
	elif hit_bite.has_point(pos):
		role = "bite"
		game.try_bite() # instant on touch-down, cooldown-gated in main
	elif hit_eat.has_point(pos):
		role = "eat"
		eat_repeat_t = 0.0
		game.try_eat_drink() # instant on touch-down, not on release
	elif hit_sprint.has_point(pos):
		role = "sprint" # held state; engages this same frame in main
	elif pos.x < vp.x * 0.48 and pos.y > vp.y * 0.35 and not _role_taken("joy"):
		role = "joy" # floating origin where the thumb lands
	elif not _role_taken("orbit"):
		role = "orbit"
	touches[id] = {"role": role, "pos": pos, "origin": pos, "vec": Vector2.ZERO}
	_sync()
	queue_redraw() # pressed visual state this frame, not next

func _drag(id: int, pos: Vector2, relative: Vector2) -> void:
	if not touches.has(id):
		return
	var t: Dictionary = touches[id]
	t["pos"] = pos
	match String(t["role"]):
		"joy":
			var off: Vector2 = pos - t["origin"]
			if off.length() > JOY_RADIUS:
				# Rolling origin: thumb past the rim drags the base with it,
				# so direction changes at full tilt respond immediately
				# instead of waiting for the thumb to re-enter the circle.
				t["origin"] = pos - off.normalized() * JOY_RADIUS
				off = off.normalized() * JOY_RADIUS
			t["vec"] = off / JOY_RADIUS
		"orbit":
			game.orbit_camera(relative) # applied now, same frame
		# Button fingers keep their role even if they slide off the
		# button (forgiving hold); they never become orbit/joystick.
	touches[id] = t
	_sync()
	queue_redraw()

func _release(id: int) -> void:
	# Only this finger's role ends; every other finger keeps working.
	touches.erase(id)
	_sync()
	queue_redraw()

func _input(event: InputEvent) -> void:
	if game == null:
		return
	if event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if e.pressed:
			_press(e.index, e.position)
		else:
			_release(e.index)
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		_drag(d.index, d.position, d.relative)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_press(MOUSE_ID, mb.position)
			else:
				_release(MOUSE_ID)
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if touches.has(MOUSE_ID):
			_drag(MOUSE_ID, mm.position, mm.relative)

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
		_center_text(vp.x * 0.5, vp.y * 0.40, "Hatch. Grow. Survive.  Left thumb: move · Right thumb: camera + buttons", 16, Color(0.92, 0.95, 0.88), vp.x)
		# Species cards (v0.3.2): who is who in the valley, from the table.
		var card_y := vp.y * 0.445
		for id in ["para", "trike", "compy", "raptor"]:
			var st: Dictionary = Species.get_species(id)
			var col := Color(0.55, 0.90, 0.55) if id == "para" else (Color(0.95, 0.55, 0.45) if id == "raptor" else Color(0.90, 0.92, 0.85))
			_center_text(vp.x * 0.5, card_y, "%s — %s" % [st["name"], st["role"]], 17, col, vp.x - 16)
			_center_text(vp.x * 0.5, card_y + 19, "+ %s" % st["strengths"], 13, Color(0.82, 0.90, 0.80), vp.x - 16)
			_center_text(vp.x * 0.5, card_y + 36, "− %s" % st["weaknesses"], 13, Color(0.92, 0.80, 0.72), vp.x - 16)
			card_y += 58
		_layout(vp)
		draw_rect(btn_play, Color(0.16, 0.42, 0.20, 0.95))
		draw_rect(btn_play, Color(0.95, 0.85, 0.55), false, 3.0)
		_center_text(btn_play.position.x + 110, btn_play.position.y + 41, "PLAY", 30, Color.WHITE, 220)
		_version_pill(Vector2(vp.x * 0.5, vp.y - 34), "HATCHLING Godot 3D  v0.3.3", 20)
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

	# Buttons bottom-right (geometry in _layout): EAT, SPRINT, BITE.
	# Pressed state is drawn the same frame the finger lands.
	_layout(vp)
	draw_rect(btn_eat, Color(0.13, 0.38, 0.17, 0.88) if not eat_held else Color(0.30, 0.72, 0.32, 0.97))
	draw_rect(btn_eat, Color(1, 1, 1, 0.9 if eat_held else 0.75), false, 3.0 if eat_held else 2.0)
	_center_text(btn_eat.position.x + btn_eat.size.x / 2.0, btn_eat.position.y + 38, game.eat_label(), 20, Color.WHITE, btn_eat.size.x - 16.0)
	draw_rect(btn_sprint, Color(0.50, 0.34, 0.10, 0.88) if not sprint_held else Color(0.92, 0.66, 0.16, 0.98))
	draw_rect(btn_sprint, Color(1, 1, 1, 0.9 if sprint_held else 0.75), false, 3.0 if sprint_held else 2.0)
	_center_text(btn_sprint.position.x + btn_sprint.size.x / 2.0, btn_sprint.position.y + 38, "SPRINT", 20, Color.WHITE, btn_sprint.size.x - 16.0)
	# BITE: largest button, top of the column; dark sweep = cooldown left.
	var bite_frac: float = game.bite_cd_frac()
	draw_rect(btn_bite, Color(0.55, 0.16, 0.12, 0.92) if not bite_held else Color(0.88, 0.28, 0.18, 0.98))
	if bite_frac > 0.0:
		draw_rect(Rect2(btn_bite.position, Vector2(btn_bite.size.x * bite_frac, btn_bite.size.y)), Color(0, 0, 0, 0.45))
	draw_rect(btn_bite, Color(1, 1, 1, 0.9 if bite_held else 0.75), false, 3.0 if bite_held else 2.0)
	_center_text(btn_bite.position.x + btn_bite.size.x / 2.0, btn_bite.position.y + 44, "BITE", 26, Color.WHITE, btn_bite.size.x - 16.0)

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
	_version_pill(Vector2(vp.x - 58, vp.y - 26), "v0.3.3", 18)
