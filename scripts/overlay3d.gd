extends Control
## HUD + touch controls for Hatchling 3D. Drawn in code; talks to main via `game`.
##
## v0.3.3 multi-touch architecture: every pointer (touch index, or MOUSE_ID
## for the desktop mouse) gets ONE role at press time — "joy", "orbit",
## "sprint", "eat", "bite", "play", "rotate_hint" or "ignored" — stored in
## `touches`. The role never changes while that finger is down, and releasing
## a finger removes only its own entry. Joystick + orbit + SPRINT + EAT +
## BITE can therefore all be active at once (headline case: steer + orbit +
## sprint). Derived state (joy_vec, sprint_held, ...) is recomputed from
## `touches` after every event; input events are applied immediately in
## _input, so main's _process sees them the same frame (no one-frame lag).
##
## v0.3.4 responsive layout: ALL geometry comes from compute_layout(vp), a
## pure function of viewport size. Landscape (aspect > 1.05) is first-class:
## compact stat bars top-left, smaller minimap top-right, BITE/SPRINT/EAT
## column anchored bottom-right inside thumb reach, joystick hint bottom-
## left, species cards 4-across on the title screen. Portrait keeps the
## v0.3.3 arrangement (cards stacked, taller bars) plus a dismissible
## "rotate for wider view" hint. Because compute_layout is pure, headless
## verification asserts rect geometry at 915x412 / 844x390 / 412x915 /
## 1280x720 without needing pixels (debug_layout_checks in main3d.gd).

var game: Node = null
const Species := preload("res://scripts/species.gd")
const MOUSE_ID := -100
const JOY_RADIUS := 70.0
const VERSION := "v0.3.5"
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
var rotate_hint_dismissed := false
var L: Dictionary = {} # current layout metrics from compute_layout()
var _layout_vp := Vector2(-1, -1)
var _layout_started := false # LOOK pill moves title->HUD on start
var btn_eat := Rect2()
var btn_sprint := Rect2()
var btn_bite := Rect2()
var btn_play := Rect2()
var hit_eat := Rect2() # hit areas are larger than the visuals
var look_minus := Rect2() # v0.3.5 LOOK sensitivity -/+ (title + HUD)
var look_plus := Rect2()
var hit_sprint := Rect2()
var hit_bite := Rect2()

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layout(get_viewport_rect().size)

## Pure responsive layout: every HUD rect/anchor/font size for a viewport.
## No state read or written, so verification can call it for any size.
static func compute_layout(vp: Vector2) -> Dictionary:
	var landscape := vp.x > vp.y * 1.05
	var margin := clampf(minf(vp.x, vp.y) * 0.035, 10.0, 18.0)
	# UI scale follows the SHORT edge: a 915x412 phone and a 412x915 phone
	# get the same physical button size; desktop grows only slightly.
	var ui := clampf(minf(vp.x, vp.y) / 412.0, 0.80, 1.15)
	# --- Stat bars, top-left ---
	var bar_w := minf(270.0, vp.x * 0.30) if landscape else minf(vp.x * 0.52, 230.0)
	var bar_h := 18.0 if landscape else 22.0
	var bar_gap := 4.0
	var bars: Array = []
	for i in 5:
		bars.append(Rect2(margin, margin + i * (bar_h + bar_gap), bar_w, bar_h))
	var bars_bottom: float = bars[4].position.y + bar_h
	var clock_pos := Vector2(margin, bars_bottom + (20.0 if landscape else 24.0))
	var trait_pos := Vector2(margin, clock_pos.y + (18.0 if landscape else 22.0))
	# --- Minimap, top-right (smaller in landscape: height is precious) ---
	var mm_r := clampf(vp.y * 0.105, 34.0, 46.0) if landscape else 52.0
	var mm_c := Vector2(vp.x - mm_r - margin, mm_r + margin)
	# --- Buttons: right-thumb column anchored bottom-right.
	# Bottom up: EAT, SPRINT, BITE (largest, on top). Portrait leaves room
	# under EAT for the version pill; landscape sits flush to the corner.
	var btn_w := 112.0 * ui
	var btn_h := (54.0 if landscape else 60.0) * ui
	var bite_w := 124.0 * ui
	var bite_h := (62.0 if landscape else 68.0) * ui
	var gap := 8.0 * ui
	var col_bottom := vp.y - margin if landscape else vp.y - 96.0
	var eat := Rect2(vp.x - margin - btn_w, col_bottom - btn_h, btn_w, btn_h)
	var sprint := Rect2(vp.x - margin - btn_w, eat.position.y - gap - btn_h, btn_w, btn_h)
	var bite := Rect2(vp.x - margin - bite_w, sprint.position.y - gap - bite_h, bite_w, bite_h)
	# --- Joystick hint, bottom-left thumb zone ---
	var joy_hint_r := 48.0 * ui if landscape else 52.0
	var joy_hint := Vector2(margin + joy_hint_r + 14.0, vp.y - margin - joy_hint_r - 8.0) \
		if landscape else Vector2(86, vp.y - 110)
	# --- Centre-screen messages: kept clear of bars (left) + minimap (right)
	# by sitting below both in landscape; portrait keeps v0.3.3 positions.
	var banner_y := maxf(trait_pos.y + 16.0, mm_c.y + mm_r + 24.0) if landscape else vp.y * 0.145
	var toast_w := minf(640.0, vp.x - 2.0 * margin - 8.0)
	var toast := Rect2(vp.x * 0.5 - toast_w / 2.0,
		(banner_y + 12.0) if landscape else vp.y * 0.20 - 30.0, toast_w, 42.0)
	var prompt_y := vp.y - margin - 6.0 if landscape else vp.y * 0.80
	# --- Version pill: bottom-centre in landscape (corners are thumbs),
	# bottom-right in portrait (under the button column, as before).
	var pill_w := 96.0
	var pill := Rect2(vp.x * 0.5 - pill_w / 2.0, vp.y - margin - 30.0, pill_w, 30.0) \
		if landscape else Rect2(vp.x - 58.0 - pill_w / 2.0, vp.y - 26.0 - 15.0, pill_w, 30.0)
	# --- Rotate hint (portrait only, dismissible, never in landscape) ---
	var hint_w := minf(264.0, vp.x - 2.0 * margin)
	var rotate_hint := Rect2(vp.x * 0.5 - hint_w / 2.0, trait_pos.y + 14.0, hint_w, 34.0) \
		if not landscape else Rect2()
	# --- Title screen ---
	var play_w := 220.0
	var play_h := 56.0 if landscape else 62.0
	var play := Rect2(vp.x * 0.5 - play_w / 2.0,
		vp.y - margin - play_h - (6.0 if landscape else 0.0), play_w, play_h) \
		if landscape else Rect2(vp.x * 0.5 - 110.0, vp.y * 0.80, 220.0, 62.0)
	# --- LOOK sensitivity -/+ (v0.3.5): HUD pill bottom-centre above the
	# version pill (clear of both thumbs); title pill top-right corner.
	var look_w := 176.0
	var look_h := 34.0
	# Portrait: bottom-centre would hit joystick hint + button column, so
	# the HUD pill sits under the trait line instead.
	var look_control := Rect2(vp.x * 0.5 - look_w / 2.0,
		vp.y - margin - 30.0 - look_h - 8.0, look_w, look_h) if landscape \
		else Rect2(vp.x * 0.5 - look_w / 2.0, trait_pos.y + 54.0, look_w, look_h)
	var look_title := Rect2(vp.x - margin - look_w, margin, look_w, look_h)
	var cards: Array = []
	if landscape:
		# 4 across, between tagline and PLAY.
		var card_top := 118.0
		var card_h := minf(play.position.y - card_top - 12.0, 230.0)
		var card_gap := 10.0
		var card_w := (vp.x - 2.0 * margin - 3.0 * card_gap) / 4.0
		for i in 4:
			cards.append(Rect2(margin + i * (card_w + card_gap), card_top, card_w, card_h))
	else:
		# Stacked full-width rows (v0.3.3 arrangement, now with panels).
		var card_y := vp.y * 0.445
		for i in 4:
			cards.append(Rect2(margin, card_y + i * 58.0, vp.x - 2.0 * margin, 52.0))
	return {
		"vp": vp, "landscape": landscape, "margin": margin, "ui": ui,
		"bars": bars, "bar_font": 13 if landscape else 15,
		"clock_pos": clock_pos, "trait_pos": trait_pos,
		"clock_font": 16 if landscape else 18, "trait_font": 13 if landscape else 14,
		"mm_center": mm_c, "mm_radius": mm_r,
		"btn_eat": eat, "btn_sprint": sprint, "btn_bite": bite, "btn_play": play,
		"hit_eat": eat.grow_individual(16, 7, 16, 7),
		"hit_sprint": sprint.grow_individual(16, 7, 16, 7),
		"hit_bite": bite.grow_individual(16, 7, 16, 7),
		"joy_hint_center": joy_hint, "joy_hint_radius": joy_hint_r,
		"joy_zone": Rect2(0, vp.y * 0.35, vp.x * 0.42, vp.y * 0.65),
		"banner_y": banner_y, "toast_rect": toast, "prompt_y": prompt_y,
		"version_pill": pill, "rotate_hint": rotate_hint, "cards": cards,
		"look_control": look_control, "look_title": look_title,
		"title_font": 50 if landscape else 64,
		"title_y": 52.0 if landscape else vp.y * 0.30,
	}

## Apply layout for the live viewport (cached; recomputed on resize/rotate).
func _layout(vp: Vector2) -> void:
	if vp == _layout_vp and _layout_started == game.started and not L.is_empty():
		return
	_layout_vp = vp
	_layout_started = game.started
	L = compute_layout(vp)
	btn_eat = L["btn_eat"]
	btn_sprint = L["btn_sprint"]
	btn_bite = L["btn_bite"]
	btn_play = L["btn_play"]
	hit_eat = L["hit_eat"]
	hit_sprint = L["hit_sprint"]
	hit_bite = L["hit_bite"]
	var lc: Rect2 = L["look_title"] if not game.started else L["look_control"]
	look_minus = Rect2(lc.position, Vector2(44, lc.size.y))
	look_plus = Rect2(lc.position + Vector2(lc.size.x - 44, 0), Vector2(44, lc.size.y))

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
	# Dismissible rotate hint (portrait only) eats its own tap first.
	if not rotate_hint_dismissed and not bool(L["landscape"]) \
			and (L["rotate_hint"] as Rect2).has_point(pos):
		role = "rotate_hint"
		rotate_hint_dismissed = true
	elif look_minus.has_point(pos):
		role = "look_minus"
		game.adjust_look_sens(-1)
	elif look_plus.has_point(pos):
		role = "look_plus"
		game.adjust_look_sens(1)
	elif not game.started:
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

func _version_pill(rect: Rect2, text: String, font_size: int) -> void:
	draw_rect(rect, Color(0.02, 0.06, 0.04, 0.88))
	draw_rect(rect, Color(0.95, 0.80, 0.35), false, 2.5)
	_center_text(rect.get_center().x, rect.get_center().y + font_size * 0.36,
		text, font_size, Color(1.0, 0.88, 0.45), rect.size.x - 8.0)

func _bar(rect: Rect2, frac: float, color: Color, label: String, font_size: int) -> void:
	draw_rect(rect, Color(0, 0, 0, 0.45))
	var f := clampf(frac, 0.0, 1.0)
	draw_rect(Rect2(rect.position + Vector2(2, 2), Vector2((rect.size.x - 4) * f, rect.size.y - 4)), color)
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(8, rect.size.y - 4), label,
		HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(1, 1, 1, 0.95))

## LOOK -/+ pill: tap ends to tune orbit sensitivity (persisted in main).
func _draw_look_control(rect: Rect2) -> void:
	draw_rect(rect, Color(0.02, 0.06, 0.04, 0.78))
	draw_rect(rect, Color(1, 1, 1, 0.45), false, 1.5)
	_center_text(rect.position.x + 22, rect.get_center().y + 8, "−", 24, Color.WHITE, 44)
	_center_text(rect.get_center().x, rect.get_center().y + 6,
		"LOOK %.1fx" % game.look_sens, 15, Color(0.92, 0.95, 0.88), rect.size.x - 92.0)
	_center_text(rect.position.x + rect.size.x - 22, rect.get_center().y + 8, "+", 24, Color.WHITE, 44)

func _draw_rotate_hint() -> void:
	if rotate_hint_dismissed or bool(L["landscape"]):
		return
	var rect: Rect2 = L["rotate_hint"]
	draw_rect(rect, Color(0.02, 0.06, 0.04, 0.72))
	draw_rect(rect, Color(1, 1, 1, 0.45), false, 1.5)
	_center_text(rect.get_center().x, rect.get_center().y + 5,
		"↻ Rotate for a wider view  ✕", 14, Color(0.92, 0.95, 0.88, 0.95), rect.size.x - 12.0)

func _draw() -> void:
	if game == null:
		return
	var vp := get_viewport_rect().size
	_layout(vp)
	var font := ThemeDB.fallback_font
	var landscape: bool = L["landscape"]
	if not game.started:
		draw_rect(Rect2(Vector2.ZERO, vp), Color(0.04, 0.10, 0.07, 0.55))
		var title_y: float = L["title_y"]
		_center_text(vp.x * 0.5, title_y, "HATCHLING", int(L["title_font"]), Color(0.95, 0.85, 0.55), vp.x)
		_center_text(vp.x * 0.5, title_y + (30.0 if landscape else 44.0),
			"Godot 3D  ·  Jurassic Valley", 20 if landscape else 24, Color(0.85, 0.92, 0.80), vp.x)
		_center_text(vp.x * 0.5, title_y + (54.0 if landscape else vp.y * 0.10),
			"Hatch. Grow. Survive.  Left thumb: move · Right thumb: camera + buttons",
			15 if landscape else 16, Color(0.92, 0.95, 0.88), vp.x)
		# Species cards (v0.3.2): who is who in the valley, from the table.
		# Landscape: 4 across with wrapped traits. Portrait: stacked rows.
		var ids := ["para", "trike", "compy", "raptor"]
		for i in 4:
			var id: String = ids[i]
			var st: Dictionary = Species.get_species(id)
			var card: Rect2 = L["cards"][i]
			var col := Color(0.55, 0.90, 0.55) if id == "para" else (Color(0.95, 0.55, 0.45) if id == "raptor" else Color(0.90, 0.92, 0.85))
			draw_rect(card, Color(0.02, 0.07, 0.05, 0.62))
			draw_rect(card, Color(col.r, col.g, col.b, 0.55), false, 1.5)
			if landscape:
				var tx := card.position.x + 9.0
				var tw := card.size.x - 18.0
				draw_string(font, Vector2(tx, card.position.y + 24), String(st["name"]),
					HORIZONTAL_ALIGNMENT_LEFT, tw, 16, col)
				draw_multiline_string(font, Vector2(tx, card.position.y + 44), String(st["role"]),
					HORIZONTAL_ALIGNMENT_LEFT, tw, 12, 2, Color(0.88, 0.92, 0.84))
				draw_multiline_string(font, Vector2(tx, card.position.y + 80), "+ " + String(st["strengths"]),
					HORIZONTAL_ALIGNMENT_LEFT, tw, 12, 3, Color(0.82, 0.90, 0.80))
				draw_multiline_string(font, Vector2(tx, card.position.y + card.size.y - 34.0),
					"− " + String(st["weaknesses"]),
					HORIZONTAL_ALIGNMENT_LEFT, tw, 12, 3, Color(0.92, 0.80, 0.72))
			else:
				_center_text(card.get_center().x, card.position.y + 18,
					"%s — %s" % [st["name"], st["role"]], 17, col, card.size.x - 16.0)
				_center_text(card.get_center().x, card.position.y + 35,
					"+ %s" % st["strengths"], 13, Color(0.82, 0.90, 0.80), card.size.x - 16.0)
				_center_text(card.get_center().x, card.position.y + 50,
					"− %s" % st["weaknesses"], 13, Color(0.92, 0.80, 0.72), card.size.x - 16.0)
		draw_rect(btn_play, Color(0.16, 0.42, 0.20, 0.95))
		draw_rect(btn_play, Color(0.95, 0.85, 0.55), false, 3.0)
		_center_text(btn_play.get_center().x, btn_play.get_center().y + 11, "PLAY", 30, Color.WHITE, btn_play.size.x - 16.0)
		_version_pill(Rect2(vp.x - 166.0, vp.y - 46.0, 150.0, 32.0) if landscape
			else Rect2(vp.x * 0.5 - 120.0, vp.y - 51.0, 240.0, 34.0),
			("HATCHLING  " + VERSION) if landscape else ("HATCHLING Godot 3D  " + VERSION),
			17 if landscape else 20)
		_draw_look_control(L["look_title"])
		_draw_rotate_hint()
		return

	# Stat bars top-left
	var bars: Array = L["bars"]
	var bf: int = L["bar_font"]
	_bar(bars[0], game.hp / game.hp_max(), Color(0.75, 0.25, 0.22), "HP %d" % int(maxf(0.0, game.hp)), bf)
	_bar(bars[1], game.hunger / game.hunger_cap(), Color(0.35, 0.72, 0.30), "Food %d" % int(game.hunger), bf)
	_bar(bars[2], game.thirst / game.thirst_cap(), Color(0.25, 0.55, 0.90), "Water %d" % int(game.thirst), bf)
	_bar(bars[3], game.stamina / game.stamina_pool(), Color(0.92, 0.75, 0.25), "Stamina", bf)
	_bar(bars[4], game.growth_frac(), Color(0.75, 0.55, 0.95),
		"%s  ·  growth %d%%" % [game.stage_name(), int(game.growth_frac() * 100.0)], bf)
	draw_string(font, L["clock_pos"], "Day %d   %s" % [game.day, game.clock_text()],
		HORIZONTAL_ALIGNMENT_LEFT, -1, int(L["clock_font"]), Color(1, 1, 1, 0.92))
	draw_string(font, L["trait_pos"], "Para: keen senses · deep stamina · thirsty",
		HORIZONTAL_ALIGNMENT_LEFT, -1, int(L["trait_font"]), Color(0.85, 0.92, 0.80, 0.85))
	if game.sense_warning != "":
		_center_text(vp.x * 0.5, float(L["banner_y"]), game.sense_warning, 19, Color(1.0, 0.72, 0.45, 0.97), vp.x - 24)
	if game.toast != "":
		var trect: Rect2 = L["toast_rect"]
		var tw := font.get_string_size(game.toast, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		var tsize := 22
		while tw > trect.size.x - 16.0 and tsize > 13:
			tsize -= 1
			tw = font.get_string_size(game.toast, HORIZONTAL_ALIGNMENT_LEFT, -1, tsize).x
		draw_rect(trect, Color(0, 0, 0, 0.35))
		_center_text(trect.get_center().x, trect.get_center().y + tsize * 0.36, game.toast,
			tsize, Color(1, 0.95, 0.75, 0.98), trect.size.x - 16.0)
	if game.prompt != "":
		_center_text(vp.x * 0.5, float(L["prompt_y"]), game.prompt, 20, Color(1, 1, 1, 0.95), vp.x)
	_draw_rotate_hint()

	# Minimap top-right
	var mm_r: float = L["mm_radius"]
	var mm_c: Vector2 = L["mm_center"]
	draw_circle(mm_c, mm_r, Color(0.05, 0.12, 0.08, 0.55))
	draw_arc(mm_c, mm_r, 0, TAU, 48, Color(1, 1, 1, 0.5), 2.0)
	var mm_scale := mm_r / 210.0
	# lake
	draw_circle(mm_c + Vector2(game.LAKE_C.x, game.LAKE_C.z) * mm_scale, game.LAKE_R * mm_scale, Color(0.25, 0.55, 0.90, 0.8))
	for d in game.wild:
		if d["species"] == "raptor":
			draw_circle(mm_c + Vector2(d["pos"].x, d["pos"].z) * mm_scale, 3.5, Color(0.95, 0.25, 0.2))
	draw_circle(mm_c + Vector2(game.player_pos.x, game.player_pos.z) * mm_scale, 4.5, Color(1, 0.95, 0.6))

	# Buttons bottom-right (geometry in compute_layout): EAT, SPRINT, BITE.
	# Pressed state is drawn the same frame the finger lands.
	draw_rect(btn_eat, Color(0.13, 0.38, 0.17, 0.88) if not eat_held else Color(0.30, 0.72, 0.32, 0.97))
	draw_rect(btn_eat, Color(1, 1, 1, 0.9 if eat_held else 0.75), false, 3.0 if eat_held else 2.0)
	_center_text(btn_eat.get_center().x, btn_eat.get_center().y + 7, game.eat_label(), 20, Color.WHITE, btn_eat.size.x - 16.0)
	draw_rect(btn_sprint, Color(0.50, 0.34, 0.10, 0.88) if not sprint_held else Color(0.92, 0.66, 0.16, 0.98))
	draw_rect(btn_sprint, Color(1, 1, 1, 0.9 if sprint_held else 0.75), false, 3.0 if sprint_held else 2.0)
	_center_text(btn_sprint.get_center().x, btn_sprint.get_center().y + 7, "SPRINT", 20, Color.WHITE, btn_sprint.size.x - 16.0)
	# BITE: largest button, top of the column; dark sweep = cooldown left.
	var bite_frac: float = game.bite_cd_frac()
	draw_rect(btn_bite, Color(0.55, 0.16, 0.12, 0.92) if not bite_held else Color(0.88, 0.28, 0.18, 0.98))
	if bite_frac > 0.0:
		draw_rect(Rect2(btn_bite.position, Vector2(btn_bite.size.x * bite_frac, btn_bite.size.y)), Color(0, 0, 0, 0.45))
	draw_rect(btn_bite, Color(1, 1, 1, 0.9 if bite_held else 0.75), false, 3.0 if bite_held else 2.0)
	_center_text(btn_bite.get_center().x, btn_bite.get_center().y + 9, "BITE", 26, Color.WHITE, btn_bite.size.x - 16.0)

	# Joystick
	if joy_active:
		draw_circle(joy_origin, 62, Color(0.04, 0.10, 0.06, 0.34))
		draw_arc(joy_origin, 62, 0, TAU, 40, Color(1, 1, 1, 0.85), 3.0)
		draw_circle(joy_origin + joy_vec * 62.0, 26, Color(0.10, 0.28, 0.14, 0.75))
		draw_arc(joy_origin + joy_vec * 62.0, 26, 0, TAU, 32, Color(1, 1, 1, 0.9), 2.0)
	else:
		var hint: Vector2 = L["joy_hint_center"]
		var hr: float = L["joy_hint_radius"]
		draw_circle(hint, hr, Color(0.04, 0.10, 0.06, 0.26))
		draw_arc(hint, hr, 0, TAU, 40, Color(1, 1, 1, 0.65), 3.0)
		draw_circle(hint, hr * 0.38, Color(0.10, 0.28, 0.14, 0.55))
	_draw_look_control(L["look_control"])
	_version_pill(L["version_pill"], VERSION, 18)
