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
## pure function of viewport size. Landscape (aspect > 1.05) is first-class;
## portrait keeps stacked species cards plus a dismissible "rotate for
## wider view" hint. Because compute_layout is pure, headless verification
## asserts rect geometry at 915x412 / 844x390 / 412x915 / 1280x720 without
## needing pixels (debug_layout_checks in main3d.gd).
##
## v0.5.2 bigger buttons (Cat, second ask: "Increase the button
## sizes"): decisively larger cluster — BITE ~124px, unique attacks
## ~96px, SPRINT/EAT ~88px, joystick base ~160px on Cat's phone
## (landscape 915x412; portrait same physical sizes). Cluster geometry
## reworked to fit 915x412 / 844x390 / 915x360 (browser chrome) and
## 412x915 with >=12px edge gaps and no HUD collisions; labels scaled
## up with the buttons; hit pad a flat +10px.
##
## v0.5.1 attack kits (Cat: default bite + 2 species-unique attacks,
## dedicated buttons): 5-button right cluster — BITE biggest in the
## corner, the two unique attacks arced above/left (labels/icons from
## species.gd, change with the pick), SPRINT + EAT placed clear with
## mis-tap gaps; per-attack cooldown sweeps + stamina-grey state.
##
## v0.5.0 selection screen (Cat: all 4 species playable): title cards
## are the picker — tap a card (big target, role "species"), selected
## card highlighted, PLAY starts as that species; last pick persisted
## in main. Cards show diet + difficulty + attack from species.gd.
##
## v0.7.1 touch zones (Cat: "The left side with joystick wants to
## work the camera sometimes instead of just the right side"): the old
## fallthrough claimed joystick only for x<48% AND y>35%, so a left
## thumb landing high — or a second left finger while the joystick was
## taken — became ORBIT. Now touch zones are decisive: left 45% is
## joystick-only (second left finger ignored, never orbit), right 55%
## is orbit-only (never joystick), buttons/HUD hit-tested first, role
## locked per finger across the boundary. A re-press on a touch index
## still in the table replaces the stale entry (missed release) instead
## of inheriting its old role. Desktop mouse keeps its legacy zones.
##
## v0.3.6 control-scheme rework (Cat's landscape screenshot: "buttons are
## really small and hard to hit the one needed"): the stacked rectangles
## are gone. Classic mobile action cluster under the right thumb — BITE a
## big round button in the bottom-right corner, SPRINT arced above-left,
## EAT arced left, generous gaps, circular hit tests (nearest button wins,
## so a mis-tap between neighbours can't fire the wrong one). Joystick
## base ~140px. HUD scaled up: taller/wider bars, bigger minimap + text.

var game: Node = null
const Species := preload("res://scripts/species.gd")
const MOUSE_ID := -100
const VERSION := "v0.8.0"
var touches: Dictionary = {} # pointer id -> {role:String, pos:Vector2, origin:Vector2}
var joy_active := false
var joy_id := -1
var joy_origin := Vector2.ZERO
var joy_vec := Vector2.ZERO
var orbit_id := -1
var sprint_held := false
var eat_held := false
var rest_held := false # v0.7.2 REST button held visual
var bite_held := false
var attack_held := [false, false, false] # v0.5.1 per-attack held state
var eat_repeat_t := 0.0 # hold-to-repeat timer for EAT/DRINK
var disp_fracs := [1.0, 1.0, 1.0, 1.0, 0.0] # v0.7.0 smoothed bar fills (ghost trail)
var hud_time := 0.0 # v0.7.0 low-HP pulse clock
var rotate_hint_dismissed := false
var L: Dictionary = {} # current layout metrics from compute_layout()
var _layout_vp := Vector2(-1, -1)
var _layout_started := false # LOOK pill moves title->HUD on start
var btn_eat := Rect2()
var btn_sprint := Rect2()
var btn_bite := Rect2()
var btn_atk1 := Rect2() # v0.5.1 unique attack 1
var btn_atk2 := Rect2() # v0.5.1 unique attack 2
var btn_rest := Rect2() # v0.7.2 rest/wake
var btn_play := Rect2()
var hit_eat := Rect2() # hit areas are larger than the visuals
var look_minus := Rect2() # v0.3.5 LOOK sensitivity -/+ (title + HUD)
var look_plus := Rect2()
var hit_sprint := Rect2()
var hit_bite := Rect2()
var hit_atk1 := Rect2()
var hit_atk2 := Rect2()

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layout(get_viewport_rect().size)

## Pure responsive layout: every HUD rect/anchor/font size for a viewport.
## No state read or written, so verification can call it for any size.
static func compute_layout(vp: Vector2) -> Dictionary:
	var landscape := vp.x > vp.y * 1.05
	var margin := clampf(minf(vp.x, vp.y) * 0.034, 10.0, 18.0)
	# UI scale follows the SHORT edge, re-tuned v0.3.6: at Cat's phone
	# (short edge ~390-412 CSS px) ui ~= 0.95-1.0 and the sizes below are
	# already the big thumb sizes; desktop grows only slightly.
	var ui := clampf(minf(vp.x, vp.y) / 412.0, 0.92, 1.15)
	# --- Stat bars, top-left (scaled up v0.3.6: readable at arm's length) ---
	var bar_w := minf(340.0, vp.x * 0.36) if landscape else minf(vp.x * 0.60, 260.0)
	# Short landscape (browser chrome, ~360px usable): slimmer bars so
	# clock/trait text stays clear of the bigger joystick hint below.
	var bar_h := (24.0 if vp.y >= 380.0 else 20.0) if landscape else 26.0
	var bar_gap := 5.0
	var bars: Array = []
	for i in 5:
		bars.append(Rect2(margin, margin + i * (bar_h + bar_gap), bar_w, bar_h))
	var bars_bottom: float = bars[4].position.y + bar_h
	var clock_pos := Vector2(margin, bars_bottom + 26.0)
	var trait_pos := Vector2(margin, clock_pos.y + 23.0)
	# --- Minimap, top-right (bigger v0.3.6) ---
	var mm_r := clampf(vp.y * 0.14, 52.0, 62.0) if landscape else 62.0
	var mm_c := Vector2(vp.x - mm_r - margin, mm_r + margin)
	# --- Action cluster (v0.3.6, 5 buttons v0.5.1, decisively bigger
	# v0.5.2): BITE in the corner, unique attacks arced above/upper-left,
	# SPRINT + EAT clear of them; centre distances leave >=12px of clear
	# gap between circle edges at every asserted size (debug_layout_checks)
	# so a mis-tap lands on nothing (or the nearest button), never a
	# neighbour. Landscape spreads further left/up to fit the bigger
	# circles (orbit keeps the centre); portrait stacks the attacks up
	# the right edge with SPRINT/EAT in a left column (joystick owns
	# bottom-left, so nothing may drift into it).
	var bite_r := 62.0 * ui # ~124px diameter on Cat's phone
	var atk_r := 48.0 * ui # ~96px unique-attack buttons
	var btn_r := 44.0 * ui # ~88px SPRINT / EAT
	var bite_c := Vector2(vp.x - margin - bite_r, vp.y - margin - bite_r)
	var atk1_c: Vector2
	var atk2_c: Vector2
	var sprint_c: Vector2
	var eat_c: Vector2
	var rest_c: Vector2
	var rest_r := 36.0 * ui # ~72px REST button (v0.7.2)
	if landscape:
		atk1_c = bite_c + Vector2(-8.0, -126.0) * ui
		atk2_c = bite_c + Vector2(-134.0, -114.0) * ui
		sprint_c = bite_c + Vector2(-132.0, 0.0) * ui
		eat_c = bite_c + Vector2(-286.0, -92.0) * ui
		rest_c = eat_c + Vector2(0.0, 104.0) * ui # below EAT, clear gaps
	else:
		# Portrait: attacks stacked up the right edge, SPRINT/EAT in a
		# column to their left (height to spare; keeps clear of the
		# joystick bottom-left + version pill bottom-centre).
		atk1_c = bite_c + Vector2(0.0, -124.0) * ui
		atk2_c = bite_c + Vector2(0.0, -236.0) * ui
		sprint_c = bite_c + Vector2(-120.0, -144.0) * ui
		eat_c = bite_c + Vector2(-120.0, -256.0) * ui
		rest_c = eat_c + Vector2(0.0, -104.0) * ui # above EAT column
	var bite := Rect2(bite_c - Vector2(bite_r, bite_r), Vector2(bite_r, bite_r) * 2.0)
	var atk1 := Rect2(atk1_c - Vector2(atk_r, atk_r), Vector2(atk_r, atk_r) * 2.0)
	var atk2 := Rect2(atk2_c - Vector2(atk_r, atk_r), Vector2(atk_r, atk_r) * 2.0)
	var sprint := Rect2(sprint_c - Vector2(btn_r, btn_r), Vector2(btn_r, btn_r) * 2.0)
	var eat := Rect2(eat_c - Vector2(btn_r, btn_r), Vector2(btn_r, btn_r) * 2.0)
	var rest := Rect2(rest_c - Vector2(rest_r, rest_r), Vector2(rest_r, rest_r) * 2.0)
	var hit_pad := 10.0 # hit circles are visual radius + 10px at every size
	# --- Joystick, bottom-left thumb zone (~160px base v0.5.2) ---
	var joy_base_r := 80.0 * ui
	var joy_hint := Vector2(margin + joy_base_r + 6.0, vp.y - margin - joy_base_r)
	# --- Centre messages: toast sits top-centre in the gap between bars
	# and minimap in landscape (clear of the cluster); banner under it.
	var toast_w := minf(400.0, vp.x * 0.44) if landscape else minf(640.0, vp.x - 2.0 * margin - 8.0)
	var toast_cx := (margin + bar_w + vp.x - margin - mm_r * 2.0) * 0.5 if landscape else vp.x * 0.5
	var toast := Rect2(toast_cx - toast_w / 2.0,
		(margin + 2.0) if landscape else trait_pos.y + 143.0, toast_w, 42.0)
	var banner_y := toast.position.y + 68.0 if landscape else trait_pos.y + 132.0
	# Prompt bottom-centre, above the LOOK pill + version pill stack.
	var prompt_y := vp.y - margin - 92.0 if landscape else vp.y * 0.80
	# --- Version pill: bottom-centre in landscape (corners are thumbs),
	# bottom-centre in portrait too (cluster + joystick own the corners).
	var pill_w := 110.0
	var pill := Rect2(vp.x * 0.5 - pill_w / 2.0, vp.y - margin - 34.0, pill_w, 34.0)
	# --- Rotate hint (portrait only, dismissible, never in landscape) ---
	var hint_w := minf(280.0, vp.x - 2.0 * margin)
	var rotate_hint := Rect2(vp.x * 0.5 - hint_w / 2.0, trait_pos.y + 14.0, hint_w, 38.0) \
		if not landscape else Rect2()
	# --- Title screen ---
	var play_w := 240.0
	var play_h := 60.0 if landscape else 66.0
	var play := Rect2(vp.x * 0.5 - play_w / 2.0,
		vp.y - margin - play_h - (6.0 if landscape else 0.0), play_w, play_h) \
		if landscape else Rect2(vp.x * 0.5 - play_w / 2.0, vp.y * 0.80, play_w, play_h)
	# --- LOOK sensitivity -/+ (v0.3.5, bigger targets v0.3.6): HUD pill
	# bottom-centre above the version pill; title pill top-right corner.
	var look_w := 204.0
	var look_h := 42.0
	# Portrait: bottom-centre would hit joystick + cluster, so the HUD
	# pill sits under the rotate hint instead.
	var look_control := Rect2(vp.x * 0.5 - look_w / 2.0,
		vp.y - margin - 34.0 - look_h - 8.0, look_w, look_h) if landscape \
		else Rect2(vp.x * 0.5 - look_w / 2.0, trait_pos.y + 60.0, look_w, look_h)
	var look_title := Rect2(vp.x - margin - look_w, margin, look_w, look_h)
	var cards: Array = []
	if landscape:
		# v0.8.0 six species: 3 across x 2 rows, tagline to PLAY.
		var card_top := 112.0
		var card_gap := 8.0
		var card_h := (play.position.y - card_top - 12.0 - card_gap) / 2.0
		var card_w := (vp.x - 2.0 * margin - 2.0 * card_gap) / 3.0
		for i in 6:
			cards.append(Rect2(margin + (i % 3) * (card_w + card_gap),
				card_top + ((i - i % 3) / 3) * (card_h + card_gap), card_w, card_h))
	else:
		# Six species portrait: 2 cols x 3 rows of big tap targets.
		var card_y := vp.y * 0.40
		var card_gap := 8.0
		var card_w := (vp.x - 2.0 * margin - card_gap) / 2.0
		for i in 6:
			cards.append(Rect2(margin + (i % 2) * (card_w + card_gap),
				card_y + ((i - i % 2) / 2) * 72.0, card_w, 64.0))
	return {
		"vp": vp, "landscape": landscape, "margin": margin, "ui": ui,
		"bars": bars, "bar_font": 16 if landscape else 16,
		"clock_pos": clock_pos, "trait_pos": trait_pos,
		"clock_font": 19 if landscape else 20, "trait_font": 15 if landscape else 15,
		"mm_center": mm_c, "mm_radius": mm_r,
		"btn_eat": eat, "btn_sprint": sprint, "btn_bite": bite, "btn_play": play,
		"btn_atk1": atk1, "btn_atk2": atk2, "btn_rest": rest,
		"btn_eat_center": eat_c, "btn_sprint_center": sprint_c, "btn_bite_center": bite_c,
		"btn_atk1_center": atk1_c, "btn_atk2_center": atk2_c,
		"btn_rest_center": rest_c, "rest_radius": rest_r,
		"btn_radius": btn_r, "bite_radius": bite_r, "atk_radius": atk_r, "hit_pad": hit_pad,
		"hit_eat": eat.grow(hit_pad), "hit_sprint": sprint.grow(hit_pad),
		"hit_bite": bite.grow(hit_pad), "hit_atk1": atk1.grow(hit_pad),
		"hit_rest": rest.grow(hit_pad),
		"hit_atk2": atk2.grow(hit_pad),
		"joy_hint_center": joy_hint, "joy_hint_radius": joy_base_r,
		"joy_base_radius": joy_base_r, "joy_knob_radius": 39.0 * ui,
		"joy_travel": 66.0 * ui,
		# v0.7.1 decisive touch zones: left 45% joystick-only, right
		# 55% orbit-only, full height (buttons/HUD hit-tested first).
		"zone_split_x": vp.x * 0.45,
		"joy_zone": Rect2(0, 0, vp.x * 0.45, vp.y),
		"orbit_zone": Rect2(vp.x * 0.45, 0, vp.x * 0.55, vp.y),
		"bars_rect": Rect2(margin, margin, bar_w, trait_pos.y + 6.0 - margin),
		"mm_rect": Rect2(mm_c - Vector2(mm_r, mm_r), Vector2(mm_r, mm_r) * 2.0),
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
	btn_atk1 = L["btn_atk1"]
	btn_atk2 = L["btn_atk2"]
	btn_rest = L["btn_rest"]
	btn_play = L["btn_play"]
	hit_eat = L["hit_eat"]
	hit_sprint = L["hit_sprint"]
	hit_bite = L["hit_bite"]
	hit_atk1 = L["hit_atk1"]
	hit_atk2 = L["hit_atk2"]
	var lc: Rect2 = L["look_title"] if not game.started else L["look_control"]
	look_minus = Rect2(lc.position, Vector2(52, lc.size.y))
	look_plus = Rect2(lc.position + Vector2(lc.size.x - 52, 0), Vector2(52, lc.size.y))

func _process(delta: float) -> void:
	_layout(get_viewport_rect().size)
	hud_time += delta
	# v0.7.0 bar smoothing: displayed fill eases toward the true value
	# (damage shows as a pale ghost draining behind the red fill).
	if game != null and game.started:
		var targets := [game.hp / game.hp_max(), game.hunger / game.hunger_cap(),
			game.thirst / game.thirst_cap(), game.stamina / game.stamina_pool(),
			game.growth_frac()]
		for i in 5:
			var k := 1.0 - exp(-6.0 * delta) if targets[i] < disp_fracs[i] else 1.0 - exp(-14.0 * delta)
			disp_fracs[i] = lerpf(float(disp_fracs[i]), clampf(float(targets[i]), 0.0, 1.0), k)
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
	rest_held = false
	bite_held = false
	attack_held = [false, false, false]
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
			"rest":
				rest_held = true
			"bite":
				bite_held = true
				attack_held[0] = true
			"atk1":
				attack_held[1] = true
			"atk2":
				attack_held[2] = true

## v0.3.6 circular hit test for the action cluster: a press counts for a
## button only inside its hit circle (visual radius + pad); if circles
## overlap, the nearest centre (normalised by radius) wins — a thumb
## landing between BITE and SPRINT fires the one it is actually closest
## to, never both, never the farther neighbour.
func _button_at(pos: Vector2) -> String:
	var best := ""
	var best_score := 1.0
	var pad: float = L["hit_pad"]
	var defs := [["bite", L["btn_bite_center"], float(L["bite_radius"])],
		["atk1", L["btn_atk1_center"], float(L["atk_radius"])],
		["atk2", L["btn_atk2_center"], float(L["atk_radius"])],
		["sprint", L["btn_sprint_center"], float(L["btn_radius"])],
		["eat", L["btn_eat_center"], float(L["btn_radius"])],
		["rest", L["btn_rest_center"], float(L["rest_radius"])]]
	for d in defs:
		var score: float = pos.distance_to(d[1]) / (float(d[2]) + pad)
		if score <= 1.0 and score < best_score:
			best_score = score
			best = String(d[0])
	return best

## v0.7.1: HUD surfaces that eat a touch (ignored) instead of falling
## through to joystick/orbit — stat bars + clock/trait, minimap,
## LOOK pill body (its -/+ ends are handled before this), version pill.
func _hud_at(pos: Vector2) -> bool:
	if (L["bars_rect"] as Rect2).has_point(pos):
		return true
	if pos.distance_to(L["mm_center"]) <= float(L["mm_radius"]):
		return true
	if (L["look_control"] as Rect2).has_point(pos):
		return true
	if (L["version_pill"] as Rect2).has_point(pos):
		return true
	return false

func _press(id: int, pos: Vector2) -> void:
	# v0.7.1: a press on an index still in the table means its release
	# was missed (browser cancel, focus loss) — replace the stale entry
	# rather than inheriting its role (a stale orbit finger re-pressing
	# on the left was another camera-leak path).
	if touches.has(id):
		touches.erase(id)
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
	elif game.started and _hud_at(pos):
		role = "ignored" # HUD eats the touch; never joystick/orbit
	elif not game.started and (L["look_title"] as Rect2).has_point(pos):
		role = "ignored" # LOOK pill body on title (ends handled above)
	elif not game.started:
		var picked := ""
		for i in (L["cards"] as Array).size():
			if (L["cards"][i] as Rect2).has_point(pos):
				picked = String(Species.ORDER[i])
		if picked != "":
			role = "species"
			game.select_species(picked)
		elif btn_play.has_point(pos):
			role = "play"
			game.start_game()
	elif _button_at(pos) == "bite":
		role = "bite"
		game.try_attack(0) # instant on touch-down, cooldown-gated in main
	elif _button_at(pos) == "atk1":
		role = "atk1"
		game.try_attack(1)
	elif _button_at(pos) == "atk2":
		role = "atk2"
		game.try_attack(2)
	elif _button_at(pos) == "eat":
		role = "eat"
		eat_repeat_t = 0.0
		game.try_eat_drink() # instant on touch-down, not on release
	elif _button_at(pos) == "rest":
		role = "rest"
		game.toggle_rest() # v0.7.2 lie down / rise, instant on touch-down
	elif _button_at(pos) == "sprint":
		role = "sprint" # held state; engages this same frame in main
	elif id == MOUSE_ID:
		# Desktop mouse keeps its legacy zones (left-lower = joystick,
		# elsewhere orbit) — decisive zones below are for touch thumbs.
		if pos.x < vp.x * 0.48 and pos.y > vp.y * 0.35 and not _role_taken("joy"):
			role = "joy"
		elif not _role_taken("orbit"):
			role = "orbit"
	elif pos.x < float(L["zone_split_x"]):
		# LEFT ZONE: joystick only, full height, floating origin where
		# the thumb lands. A second left finger while the joystick is
		# taken is IGNORED — it must never become camera orbit.
		if not _role_taken("joy"):
			role = "joy"
	elif not _role_taken("orbit"):
		# RIGHT ZONE: orbit only; never starts the joystick. A second
		# right finger while orbiting is ignored (falls through).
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
			var travel: float = L["joy_travel"]
			var off: Vector2 = pos - t["origin"]
			if off.length() > travel:
				# Rolling origin: thumb past the rim drags the base with it,
				# so direction changes at full tilt respond immediately
				# instead of waiting for the thumb to re-enter the circle.
				t["origin"] = pos - off.normalized() * travel
				off = off.normalized() * travel
			t["vec"] = off / travel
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
		if e.pressed and not e.canceled:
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

func _bar(rect: Rect2, frac: float, color: Color, label: String, font_size: int, ghost: float = -1.0) -> void:
	draw_rect(rect, Color(0, 0, 0, 0.45))
	var f := clampf(frac, 0.0, 1.0)
	if ghost > f: # v0.7.0 pale ghost = recently lost amount draining away
		draw_rect(Rect2(rect.position + Vector2(2, 2), Vector2((rect.size.x - 4) * clampf(ghost, 0.0, 1.0), rect.size.y - 4)), Color(1, 0.92, 0.80, 0.55))
	draw_rect(Rect2(rect.position + Vector2(2, 2), Vector2((rect.size.x - 4) * f, rect.size.y - 4)), color)
	draw_rect(rect, Color(1, 1, 1, 0.28), false, 1.0)
	draw_string(ThemeDB.fallback_font, rect.position + Vector2(9, rect.size.y - 6), label,
		HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(1, 1, 1, 0.95))

## LOOK -/+ pill: tap ends to tune orbit sensitivity (persisted in main).
func _draw_look_control(rect: Rect2) -> void:
	draw_rect(rect, Color(0.02, 0.06, 0.04, 0.78))
	draw_rect(rect, Color(1, 1, 1, 0.45), false, 1.5)
	_center_text(rect.position.x + 26, rect.get_center().y + 9, "−", 28, Color.WHITE, 52)
	_center_text(rect.get_center().x, rect.get_center().y + 6,
		"LOOK %.1fx" % game.look_sens, 17, Color(0.92, 0.95, 0.88), rect.size.x - 108.0)
	_center_text(rect.position.x + rect.size.x - 26, rect.get_center().y + 9, "+", 28, Color.WHITE, 52)

func _draw_rotate_hint() -> void:
	if rotate_hint_dismissed or bool(L["landscape"]):
		return
	var rect: Rect2 = L["rotate_hint"]
	draw_rect(rect, Color(0.02, 0.06, 0.04, 0.72))
	draw_rect(rect, Color(1, 1, 1, 0.45), false, 1.5)
	_center_text(rect.get_center().x, rect.get_center().y + 5,
		"↻ Rotate for a wider view  ✕", 16, Color(0.92, 0.95, 0.88, 0.95), rect.size.x - 12.0)

## One round action-cluster button: semi-transparent fill so the world
## shows through, bright ring + fill while held.
func _draw_action_button(center: Vector2, radius: float, col: Color,
		col_held: Color, held: bool, label: String, font_size: int) -> void:
	draw_circle(center, radius, col_held if held else col)
	draw_arc(center, radius, 0, TAU, 56,
		Color(1, 1, 1, 0.95 if held else 0.80), 4.0 if held else 3.0)
	if label != "":
		_center_text(center.x, center.y + font_size * 0.36, label, font_size,
			Color.WHITE, radius * 2.0 - 10.0)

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
			"Choose your dinosaur · Hatch. Grow. Survive.",
			15 if landscape else 16, Color(0.92, 0.95, 0.88), vp.x)
		# Species picker cards (v0.5.0): tap to select; selected card
		# highlighted with gold border + SELECTED tag. Diet, difficulty
		# and attack come from the species table.
		var ids: Array = Species.ORDER
		for i in ids.size():
			var id: String = ids[i]
			var st: Dictionary = Species.get_species(id)
			var card: Rect2 = L["cards"][i]
			var selected: bool = game.selected_species == id
			var col := Color(0.55, 0.90, 0.55) if id == "para" else (Color(0.95, 0.55, 0.45) if id in ["raptor", "carno"] else (Color(0.45, 0.85, 0.75) if id == "omni" else Color(0.90, 0.92, 0.85)))
			draw_rect(card, Color(0.10, 0.16, 0.08, 0.78) if selected else Color(0.02, 0.07, 0.05, 0.62))
			draw_rect(card, Color(0.95, 0.80, 0.35) if selected else Color(col.r, col.g, col.b, 0.55),
				false, 3.5 if selected else 1.5)
			if landscape:
				var tx := card.position.x + 9.0
				var tw := card.size.x - 18.0
				draw_string(font, Vector2(tx, card.position.y + 24), String(st["name"]),
					HORIZONTAL_ALIGNMENT_LEFT, tw, 16, col)
				draw_string(font, Vector2(tx, card.position.y + 42),
					"%s · %s" % [st["diet"], st["difficulty"]],
					HORIZONTAL_ALIGNMENT_LEFT, tw, 12, Color(0.95, 0.85, 0.55))
				draw_multiline_string(font, Vector2(tx, card.position.y + 60), String(st["role"]),
					HORIZONTAL_ALIGNMENT_LEFT, tw, 12, 2, Color(0.88, 0.92, 0.84))
				var kit: Array = st["attacks"]
				draw_string(font, Vector2(tx, card.position.y + 78),
					"⚔ %s · %s · %s" % [kit[0]["label"], kit[1]["label"], kit[2]["label"]],
					HORIZONTAL_ALIGNMENT_LEFT, tw, 12, Color(1.0, 0.82, 0.55))
				if card.size.y > 150.0:
					draw_multiline_string(font, Vector2(tx, card.position.y + 94), "+ " + String(st["strengths"]),
						HORIZONTAL_ALIGNMENT_LEFT, tw, 12, 3, Color(0.82, 0.90, 0.80))
					draw_multiline_string(font, Vector2(tx, card.position.y + card.size.y - 34.0),
						"− " + String(st["weaknesses"]),
						HORIZONTAL_ALIGNMENT_LEFT, tw, 12, 3, Color(0.92, 0.80, 0.72))
				if selected:
					_center_text(card.get_center().x, card.position.y + card.size.y - 8.0,
						"★ SELECTED", 13, Color(0.95, 0.85, 0.45), tw)
			else:
				_center_text(card.get_center().x, card.position.y + 20,
					"%s — %s" % [st["name"], st["difficulty"]], 17, col, card.size.x - 16.0)
				_center_text(card.get_center().x, card.position.y + 38,
					"%s · ⚔ %s/%s/%s" % [st["diet"], st["attacks"][0]["label"], st["attacks"][1]["label"], st["attacks"][2]["label"]],
					13, Color(0.82, 0.90, 0.80), card.size.x - 16.0)
				_center_text(card.get_center().x, card.position.y + 55,
					"★ SELECTED" if selected else "− %s" % st["weaknesses"], 13,
					Color(0.95, 0.85, 0.45) if selected else Color(0.92, 0.80, 0.72),
					card.size.x - 16.0)
		draw_rect(btn_play, Color(0.16, 0.42, 0.20, 0.95))
		draw_rect(btn_play, Color(0.95, 0.85, 0.55), false, 3.0)
		_center_text(btn_play.get_center().x, btn_play.get_center().y + 9,
			"PLAY AS %s" % String(Species.get_species(game.selected_species)["name"]).to_upper(),
			22, Color.WHITE, btn_play.size.x - 12.0)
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
	var hp_frac: float = game.hp / game.hp_max()
	var hp_col := Color(0.75, 0.25, 0.22)
	if hp_frac < 0.28: # v0.7.0 low-HP pulse
		hp_col = hp_col.lerp(Color(1.0, 0.45, 0.30), 0.5 + 0.5 * sin(hud_time * 7.0))
	_bar(bars[0], hp_frac, hp_col, "HP %d" % int(maxf(0.0, game.hp)), bf, float(disp_fracs[0]))
	_bar(bars[1], game.hunger / game.hunger_cap(), Color(0.35, 0.72, 0.30), "Food %d" % int(game.hunger), bf, float(disp_fracs[1]))
	_bar(bars[2], game.thirst / game.thirst_cap(), Color(0.25, 0.55, 0.90), "Water %d" % int(game.thirst), bf, float(disp_fracs[2]))
	_bar(bars[3], game.stamina / game.stamina_pool(), Color(0.92, 0.75, 0.25), "Stamina", bf, float(disp_fracs[3]))
	_bar(bars[4], game.growth_frac(), Color(0.75, 0.55, 0.95),
		"%s  ·  growth %d%%" % [game.stage_name(), int(game.growth_frac() * 100.0)], bf)
	draw_string(font, L["clock_pos"], "Day %d   %s" % [game.day, game.clock_text()],
		HORIZONTAL_ALIGNMENT_LEFT, -1, int(L["clock_font"]), Color(1, 1, 1, 0.92))
	draw_string(font, L["trait_pos"], String(game.P()["trait"]),
		HORIZONTAL_ALIGNMENT_LEFT, -1, int(L["trait_font"]), Color(0.85, 0.92, 0.80, 0.85))
	# v0.7.2 bleed severity / resting indicator under the trait line.
	if int(game.player_bleed_stacks) > 0:
		var bp: Vector2 = L["trait_pos"] + Vector2(0, 24)
		draw_rect(Rect2(bp - Vector2(4, 17), Vector2(196, 24)), Color(0.25, 0.03, 0.03, 0.78))
		draw_string(font, bp, "🩸 BLEEDING x%d — REST!" % int(game.player_bleed_stacks),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1.0, 0.55, 0.45))
	elif bool(game.player_resting):
		var rp: Vector2 = L["trait_pos"] + Vector2(0, 24)
		draw_rect(Rect2(rp - Vector2(4, 17), Vector2(150, 24)), Color(0.03, 0.10, 0.16, 0.78))
		draw_string(font, rp, "💤 RESTING…", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.65, 0.85, 1.0))
	# v0.6.0 damage-direction indicator: red arc segment pointing
	# toward the attacker, fading over ~0.9s.
	if float(game.dmg_dir_t) > 0.0:
		var centre := vp * 0.5
		var rad := minf(vp.x, vp.y) * 0.30
		var a0 := -PI / 2.0 + float(game.dmg_dir_angle)
		var alpha := clampf(float(game.dmg_dir_t) / 0.9, 0.0, 1.0) * 0.85
		draw_arc(centre, rad, a0 - 0.45, a0 + 0.45, 24,
			Color(0.95, 0.25, 0.18, alpha), 10.0, true)
	if game.sense_warning != "":
		_center_text(vp.x * 0.5, float(L["banner_y"]), game.sense_warning, 20, Color(1.0, 0.72, 0.45, 0.97), minf(600.0, vp.x * 0.62))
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
	for b in game.blood_drops: # v0.7.2 blood trail dots
		draw_circle(mm_c + Vector2(b["pos"].x, b["pos"].z) * mm_scale, 2.2, Color(0.80, 0.15, 0.12, 0.8))
	for m in game.meats:
		draw_circle(mm_c + Vector2(m["pos"].x, m["pos"].z) * mm_scale, 4.0, Color(0.85, 0.35, 0.25))
	for d in game.wild:
		if d["species"] in ["raptor", "carno"]:
			draw_circle(mm_c + Vector2(d["pos"].x, d["pos"].z) * mm_scale, 4.5,
				Color(0.55, 0.85, 0.95) if game.player_species in ["raptor", "carno"] else Color(0.95, 0.25, 0.2))
		elif d["species"] == game.player_species:
			draw_circle(mm_c + Vector2(d["pos"].x, d["pos"].z) * mm_scale, 3.5, Color(0.65, 0.90, 0.60))
		elif game.player_species in ["raptor", "carno"] and d["species"] in ["compy", "omni"]:
			draw_circle(mm_c + Vector2(d["pos"].x, d["pos"].z) * mm_scale, 3.0, Color(0.95, 0.85, 0.45))
	draw_circle(mm_c + Vector2(game.player_pos.x, game.player_pos.z) * mm_scale, 5.5, Color(1, 0.95, 0.6))

	# Action cluster (v0.3.6, 5 buttons v0.5.1, bigger v0.5.2): big round
	# semi-transparent buttons under the right thumb — BITE corner,
	# unique attacks arced above/left, SPRINT + EAT clear of them.
	# Pressed state same frame; cooldown pie sweep + stamina-grey per
	# attack; labels/icons from the species kit (change with the pick).
	var ui: float = L["ui"]
	_draw_action_button(L["btn_eat_center"], float(L["btn_radius"]),
		Color(0.13, 0.38, 0.17, 0.72), Color(0.30, 0.72, 0.32, 0.95),
		eat_held, game.eat_label(), int(20.0 * ui))
	_draw_action_button(L["btn_sprint_center"], float(L["btn_radius"]),
		Color(0.50, 0.34, 0.10, 0.72), Color(0.92, 0.66, 0.16, 0.96),
		sprint_held, "SHAKE!" if not game.player_latched_by.is_empty() else "SPRINT", int(19.0 * ui))
	var hud_kit: Array = game.P()["attacks"]
	var atk_centers: Array = [L["btn_bite_center"], L["btn_atk1_center"], L["btn_atk2_center"]]
	var atk_radii: Array = [float(L["bite_radius"]), float(L["atk_radius"]), float(L["atk_radius"])]
	var atk_cols: Array = [Color(0.55, 0.16, 0.12, 0.78), Color(0.62, 0.30, 0.08, 0.78),
		Color(0.42, 0.18, 0.52, 0.78)]
	var atk_held_cols: Array = [Color(0.88, 0.28, 0.18, 0.97), Color(0.95, 0.52, 0.14, 0.97),
		Color(0.68, 0.34, 0.88, 0.97)]
	for slot in 3:
		var c: Vector2 = atk_centers[slot]
		var r: float = atk_radii[slot]
		var afford: bool = game.attack_affordable(slot)
		var col: Color = atk_cols[slot] if afford else Color(0.25, 0.25, 0.25, 0.62)
		_draw_action_button(c, r, col, atk_held_cols[slot],
			bool(attack_held[slot]), "", int(23.0 * ui))
		var frac: float = game.attack_cd_frac(slot)
		if frac > 0.0:
			var pts := PackedVector2Array([c])
			var steps := 24
			for i in steps + 1:
				var a := -PI * 0.5 + TAU * frac * float(i) / float(steps)
				pts.append(c + Vector2(cos(a), sin(a)) * r)
			draw_colored_polygon(pts, Color(0, 0, 0, 0.45))
		var label_col := Color.WHITE if afford else Color(0.75, 0.75, 0.75, 0.85)
		_center_text(c.x, c.y - 2.0 * ui, String(hud_kit[slot]["icon"]),
			int(23.0 * ui), label_col, r * 2.0 - 8.0)
		var btn_label := String(hud_kit[slot]["label"])
		if slot == 1 and game.latch_active:
			btn_label = "JUMP OFF" # v0.6.2 latched: pounce button releases
		_center_text(c.x, c.y + 23.0 * ui, btn_label,
			int((24.0 if slot == 0 else 17.0) * ui), label_col, r * 2.0 - 6.0)

	_draw_action_button(L["btn_rest_center"], float(L["rest_radius"]),
		Color(0.10, 0.24, 0.38, 0.72), Color(0.25, 0.55, 0.85, 0.95),
		rest_held or bool(game.player_resting),
		"WAKE" if bool(game.player_resting) else "REST", int(17.0 * ui))
	# Joystick: ~160px base, big knob (v0.5.2).
	var joy_base_r: float = L["joy_base_radius"]
	var joy_knob_r: float = L["joy_knob_radius"]
	var joy_travel: float = L["joy_travel"]
	if joy_active:
		draw_circle(joy_origin, joy_base_r, Color(0.04, 0.10, 0.06, 0.30))
		draw_arc(joy_origin, joy_base_r, 0, TAU, 48, Color(1, 1, 1, 0.85), 3.5)
		var knob := joy_origin + joy_vec * joy_travel
		draw_circle(knob, joy_knob_r, Color(0.10, 0.28, 0.14, 0.72))
		draw_arc(knob, joy_knob_r, 0, TAU, 40, Color(1, 1, 1, 0.9), 2.5)
	else:
		var hint: Vector2 = L["joy_hint_center"]
		draw_circle(hint, joy_base_r, Color(0.04, 0.10, 0.06, 0.24))
		draw_arc(hint, joy_base_r, 0, TAU, 48, Color(1, 1, 1, 0.65), 3.5)
		draw_circle(hint, joy_knob_r, Color(0.10, 0.28, 0.14, 0.50))
		draw_arc(hint, joy_knob_r, 0, TAU, 40, Color(1, 1, 1, 0.55), 2.5)
	_draw_look_control(L["look_control"])
	_version_pill(L["version_pill"], VERSION, 19)
