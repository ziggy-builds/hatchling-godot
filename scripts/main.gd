extends Node2D
## HATCHLING — Godot M1 playable slice.
## Port of Cat's HTML Hatchling design: Grassland + Great Lake shore + river,
## grow from hatchling by eating/drinking, herd/prey/predator AI, day/night.
## All art is original vector-style polygons drawn in code. No external assets.
## World is data-driven (dictionaries) and painter-sorted by Y each frame,
## mirroring the HTML game's 2.5D depth pass.

const WORLD_SIZE := 6000.0
const LAKE_CENTER := Vector2(1500, 1250)
const LAKE_RADII := Vector2(1150, 780)
const RIVER_POINTS: Array[Vector2] = [
	Vector2(2250, 1650), Vector2(2750, 2300), Vector2(3050, 3100),
	Vector2(3450, 3950), Vector2(3850, 4800), Vector2(4150, 6000)]
const RIVER_HALF_WIDTH := 135.0
const DAY_LENGTH := 240.0 # seconds per full day/night cycle
const STAGE_NAMES := ["Hatchling", "Juvenile", "Adult", "Elder"]
const STAGE_GROWTH := [0.0, 30.0, 85.0, 170.0]
const STAGE_SCALE := [0.55, 0.82, 1.15, 1.38]

var rng := RandomNumberGenerator.new()
var started := false
var time := 0.0
var day_t := 0.32 # 0=midnight .. 0.5=noon
var day_count := 1

# Player state
var player_pos := Vector2(3000, 3400)
var player_vel := Vector2.ZERO
var player_dir := -PI / 2
var hp := 100.0
var hunger := 82.0
var thirst := 82.0
var stamina := 100.0
var growth := 0.0
var deaths := 0
var bite_cooldown := 0.0
var message := ""
var message_t := 0.0
var prompt_text := ""

# Input
var joy_active := false
var joy_id := -1
var joy_base := Vector2.ZERO
var joy_vec := Vector2.ZERO
var sprint_held := false

# World data
var trees: Array = []
var ferns: Array = []
var rocks: Array = []
var dinos: Array = []

@onready var camera: Camera2D = $Camera2D
@onready var modulate_node: CanvasModulate = $CanvasModulate

func _ready() -> void:
	rng.seed = 20261219
	_generate_world()
	_spawn_wildlife()
	_build_ui()
	camera.position = player_pos
	_update_daylight()

# ---------------------------------------------------------------- world gen
func _rand_land_pos(margin: float) -> Vector2:
	for i in 60:
		var p := Vector2(rng.randf_range(margin, WORLD_SIZE - margin),
			rng.randf_range(margin, WORLD_SIZE - margin))
		if not _in_water(p, 60.0):
			return p
	return Vector2(WORLD_SIZE / 2, WORLD_SIZE / 2)

func _generate_world() -> void:
	# Trees: clustered groves + scattered, denser away from the lake shore.
	var groves: Array[Vector2] = []
	for i in 26:
		groves.append(_rand_land_pos(500))
	for i in 340:
		var p: Vector2
		if i < 240:
			var g: Vector2 = groves[rng.randi() % groves.size()]
			p = g + Vector2(rng.randfn(0, 340), rng.randfn(0, 340))
			p.x = clampf(p.x, 120, WORLD_SIZE - 120)
			p.y = clampf(p.y, 120, WORLD_SIZE - 120)
		else:
			p = _rand_land_pos(160)
		if _in_water(p, 90.0):
			continue
		trees.append({"pos": p, "r": rng.randf_range(46, 86),
			"shade": rng.randf_range(-0.06, 0.08), "seed": rng.randf() * 100.0})
	# Ferns / bushes: the food supply. Extra clumps near water.
	for i in 240:
		var p: Vector2
		if i < 90:
			var a := rng.randf() * TAU
			p = LAKE_CENTER + Vector2(cos(a) * LAKE_RADII.x, sin(a) * LAKE_RADII.y) * rng.randf_range(1.04, 1.3)
			p.x = clampf(p.x, 100, WORLD_SIZE - 100)
			p.y = clampf(p.y, 100, WORLD_SIZE - 100)
		else:
			p = _rand_land_pos(140)
		if _in_water(p, 10.0):
			continue
		ferns.append({"pos": p, "amount": 1.0, "regrow": 0.0, "seed": rng.randf() * 100.0})
	for i in 90:
		var p := _rand_land_pos(140)
		rocks.append({"pos": p, "r": rng.randf_range(16, 44), "seed": rng.randf() * 100.0})

func _spawn_wildlife() -> void:
	dinos.clear()
	# Triceratops grazer herd (two loose herds)
	var herd_centers := [Vector2(3900, 2200), Vector2(2100, 4300)]
	for i in 12:
		var c: Vector2 = herd_centers[i % 2]
		var p := c + Vector2(rng.randfn(0, 320), rng.randfn(0, 320))
		dinos.append(_make_dino("trike", p, rng.randf_range(0.95, 1.25)))
	# Compsognathus small prey, scattered near ferns/water
	for i in 15:
		dinos.append(_make_dino("compy", _rand_land_pos(300), rng.randf_range(0.8, 1.05)))
	# Utahraptor predators
	for i in 5:
		dinos.append(_make_dino("raptor", _rand_land_pos(700), rng.randf_range(0.95, 1.1)))

func _make_dino(species: String, pos: Vector2, scl: float) -> Dictionary:
	var hpv := 60.0
	if species == "trike":
		hpv = 220.0
	elif species == "compy":
		hpv = 28.0
	elif species == "raptor":
		hpv = 110.0
	return {"species": species, "pos": pos, "vel": Vector2.ZERO,
		"dir": rng.randf() * TAU, "state": "wander", "timer": rng.randf_range(1, 4),
		"target": pos, "hp": hpv, "max_hp": hpv, "scale": scl,
		"phase": rng.randf() * 100.0, "hunt_t": 0.0, "bite_t": 0.0, "prey": null}

# ---------------------------------------------------------------- geography
func _lake_norm(p: Vector2) -> float:
	var d := (p - LAKE_CENTER) / LAKE_RADII
	return d.length()

func _river_dist(p: Vector2) -> float:
	var best := 1e9
	for i in RIVER_POINTS.size() - 1:
		var a := RIVER_POINTS[i]
		var b := RIVER_POINTS[i + 1]
		var ab := b - a
		var t := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		best = minf(best, p.distance_to(a + ab * t))
	return best

func _in_water(p: Vector2, pad: float) -> bool:
	if _lake_norm(p) < 1.0 + pad / 900.0:
		return true
	return _river_dist(p) < RIVER_HALF_WIDTH + pad

func _near_shore(p: Vector2) -> bool:
	var ln := _lake_norm(p)
	if ln > 0.92 and ln < 1.22:
		return true
	var rd := _river_dist(p)
	return rd > RIVER_HALF_WIDTH - 60.0 and rd < RIVER_HALF_WIDTH + 130.0

# ---------------------------------------------------------------- player
func stage() -> int:
	var s := 0
	for i in STAGE_GROWTH.size():
		if growth >= STAGE_GROWTH[i]:
			s = i
	return s

func stage_name() -> String:
	return STAGE_NAMES[stage()]

func growth_frac() -> float:
	var s := stage()
	if s >= STAGE_GROWTH.size() - 1:
		return 1.0
	return (growth - STAGE_GROWTH[s]) / (STAGE_GROWTH[s + 1] - STAGE_GROWTH[s])

func clock_text() -> String:
	var hours := int(day_t * 24.0)
	var mins := int(fmod(day_t * 24.0, 1.0) * 60.0)
	return "%02d:%02d" % [hours, mins]

func start_game() -> void:
	started = true
	_show_message("Eat ferns, drink at the shore, grow up. Beware raptors at dusk.")

func _show_message(t: String) -> void:
	message = t
	message_t = 4.5

func _respawn() -> void:
	deaths += 1
	player_pos = Vector2(3000, 3400)
	player_vel = Vector2.ZERO
	hp = 100.0
	hunger = 80.0
	thirst = 80.0
	stamina = 100.0
	growth = maxf(0.0, growth * 0.5)
	_show_message("You died. A new hatchling cracks its shell… (deaths: %d)" % deaths)

func try_interact() -> void:
	if not started:
		return
	# Eat nearest fern with food left
	var best: Dictionary = {}
	var best_d := 120.0
	for f in ferns:
		if f.amount <= 0.05:
			continue
		var d: float = player_pos.distance_to(f.pos)
		if d < best_d:
			best_d = d
			best = f
	if not best.is_empty():
		var before := stage()
		best.amount = 0.0
		best.regrow = 45.0
		hunger = minf(100.0, hunger + 26.0)
		growth += 7.0
		hp = minf(100.0, hp + 3.0)
		if stage() > before:
			_show_message("You grew! Now a %s." % stage_name())
		else:
			_show_message("Munched a fern. Growth %d" % int(growth))
		return
	if _near_shore(player_pos) or _in_water(player_pos, 0.0):
		thirst = 100.0
		_show_message("Drank deep from the lake.")
		return
	_show_message("Nothing to eat or drink here.")

func _update_player(delta: float) -> void:
	var input_vec := joy_vec
	var kb := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		kb.x -= 1
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		kb.x += 1
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		kb.y -= 1
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		kb.y += 1
	if kb.length() > 0.1:
		input_vec = kb.normalized()
	var sprint := (sprint_held or Input.is_physical_key_pressed(KEY_SHIFT)) and stamina > 1.0
	var base_speed := 215.0 + stage() * 14.0
	var speed := base_speed * (1.55 if sprint and input_vec.length() > 0.1 else 1.0)
	if _in_water(player_pos, -30.0):
		speed *= 0.55 # wading
	var desired := input_vec * speed
	player_vel = player_vel.lerp(desired, clampf(delta * 7.0, 0.0, 1.0))
	player_pos += player_vel * delta
	player_pos.x = clampf(player_pos.x, 60, WORLD_SIZE - 60)
	player_pos.y = clampf(player_pos.y, 60, WORLD_SIZE - 60)
	if player_vel.length() > 12.0:
		player_dir = lerp_angle(player_dir, player_vel.angle(), clampf(delta * 8.0, 0.0, 1.0))
	# Tree/rock collision: soft push-out
	for t in trees:
		var d: Vector2 = player_pos - t.pos
		var dist := d.length()
		var min_d: float = t.r * 0.32 + 16.0
		if dist > 0.01 and dist < min_d:
			player_pos = t.pos + d / dist * min_d
	for r in rocks:
		var d2: Vector2 = player_pos - r.pos
		var dist2 := d2.length()
		var min_d2: float = r.r * 0.8 + 14.0
		if dist2 > 0.01 and dist2 < min_d2:
			player_pos = r.pos + d2 / dist2 * min_d2
	# Stats
	hunger = maxf(0.0, hunger - delta * 0.55)
	thirst = maxf(0.0, thirst - delta * 0.75)
	if sprint and input_vec.length() > 0.1:
		stamina = maxf(0.0, stamina - delta * 16.0)
	else:
		stamina = minf(100.0, stamina + delta * 11.0)
	if hunger <= 0.0 or thirst <= 0.0:
		hp -= delta * 2.2
	elif hunger > 45.0 and thirst > 45.0:
		hp = minf(100.0, hp + delta * 1.1)
	bite_cooldown = maxf(0.0, bite_cooldown - delta)
	if hp <= 0.0:
		_respawn()
	# Prompt
	prompt_text = ""
	for f in ferns:
		if f.amount > 0.05 and player_pos.distance_to(f.pos) < 120.0:
			prompt_text = "Fern — tap EAT (E)"
			break
	if prompt_text == "" and (_near_shore(player_pos) or _in_water(player_pos, 0.0)):
		prompt_text = "Shore — tap DRINK (E)"

# ---------------------------------------------------------------- wild AI
func _is_night() -> bool:
	return day_t < 0.24 or day_t > 0.78

func _nearest_predator(p: Vector2) -> Dictionary:
	var best: Dictionary = {}
	var best_d := 1e9
	for d in dinos:
		if d.species != "raptor" or d.hp <= 0:
			continue
		var dist: float = p.distance_to(d.pos)
		if dist < best_d:
			best_d = dist
			best = d
	return best

func _steer(d: Dictionary, desired: Vector2, delta: float, turn: float = 3.2) -> void:
	# Separation: don't pile/clip through neighbours
	var sep := Vector2.ZERO
	for o in dinos:
		if o == d or o.hp <= 0:
			continue
		var diff: Vector2 = d.pos - o.pos
		var dist := diff.length()
		var min_d := 62.0 * float(d.scale)
		if dist > 0.01 and dist < min_d:
			sep += diff / dist * (min_d - dist) / min_d
	desired += sep * 190.0
	d.vel = d.vel.lerp(desired, clampf(delta * turn, 0.0, 1.0))
	d.pos += d.vel * delta
	d.pos.x = clampf(d.pos.x, 70, WORLD_SIZE - 70)
	d.pos.y = clampf(d.pos.y, 70, WORLD_SIZE - 70)
	if d.vel.length() > 10.0:
		d.dir = lerp_angle(d.dir, d.vel.angle(), clampf(delta * 5.0, 0.0, 1.0))

func _wander(d: Dictionary, delta: float, speed: float) -> void:
	d.timer -= delta
	if d.timer <= 0.0 or d.pos.distance_to(d.target) < 60.0:
		d.timer = rng.randf_range(3.0, 8.0)
		var t: Vector2 = d.pos + Vector2(rng.randfn(0, 620), rng.randfn(0, 620))
		t.x = clampf(t.x, 200, WORLD_SIZE - 200)
		t.y = clampf(t.y, 200, WORLD_SIZE - 200)
		if _in_water(t, 40.0):
			t = d.pos
		d.target = t
		d.state = "graze" if rng.randf() < 0.45 else "wander"
	if d.state == "graze":
		_steer(d, Vector2.ZERO, delta)
	else:
		_steer(d, (d.target - d.pos).normalized() * speed, delta)

func _update_dino(d: Dictionary, delta: float) -> void:
	if d.hp <= 0.0:
		return
	d.bite_t = maxf(0.0, d.bite_t - delta)
	var species: String = d.species
	if species == "trike":
		var pred := _nearest_predator(d.pos)
		if not pred.is_empty() and d.pos.distance_to(pred.pos) < 430.0:
			d.state = "flee"
			_steer(d, (d.pos - pred.pos).normalized() * 235.0, delta, 4.0)
		elif stage() >= 2 and player_pos.distance_to(d.pos) < 190.0:
			# Herd shies away from a big player
			_steer(d, (d.pos - player_pos).normalized() * 150.0, delta)
		elif _is_night() and rng.randf() < 0.7:
			_steer(d, Vector2.ZERO, delta) # resting herd
		else:
			_wander(d, delta, 62.0)
	elif species == "compy":
		var threat := Vector2.INF
		var pred2 := _nearest_predator(d.pos)
		if not pred2.is_empty() and d.pos.distance_to(pred2.pos) < 460.0:
			threat = pred2.pos
		if player_pos.distance_to(d.pos) < 210.0:
			threat = player_pos
		if threat != Vector2.INF:
			d.state = "flee"
			var away: Vector2 = (d.pos - threat).normalized()
			away = away.rotated(sin(time * 3.0 + d.phase) * 0.45) # zigzag
			_steer(d, away * 285.0, delta, 5.0)
		else:
			_wander(d, delta, 95.0)
	elif species == "raptor":
		_update_raptor(d, delta)

func _update_raptor(d: Dictionary, delta: float) -> void:
	var activity := 1.18 if (_is_night() or (day_t > 0.68 and day_t <= 0.78)) else 0.92
	d.hunt_t -= delta
	# Pick/validate prey: compys first, player if small enough, never adult trikes solo
	var prey_pos := Vector2.INF
	var prey_is_player := false
	var prey_ref: Dictionary = {}
	if d.prey != null and typeof(d.prey) == TYPE_DICTIONARY and not d.prey.is_empty() and d.prey.hp > 0:
		prey_ref = d.prey
		prey_pos = prey_ref.pos
	if prey_pos == Vector2.INF or d.hunt_t <= 0.0:
		d.prey = null
		var best_d := 1500.0 * activity
		for o in dinos:
			if o.species == "compy" and o.hp > 0:
				var dist: float = d.pos.distance_to(o.pos)
				if dist < best_d:
					best_d = dist
					prey_ref = o
					prey_pos = o.pos
		if stage() < 2:
			var pd: float = d.pos.distance_to(player_pos)
			if pd < best_d * 0.9:
				prey_ref = {}
				prey_pos = player_pos
				prey_is_player = true
		if prey_pos != Vector2.INF:
			if prey_is_player:
				d.prey = null
			else:
				d.prey = prey_ref
			d.hunt_t = rng.randf_range(9.0, 14.0) # give up if outrun
			d.state = "hunt"
	if prey_pos == Vector2.INF:
		_wander(d, delta, 78.0 * activity)
		return
	# Fairness: prey in deep water breaks the hunt
	if _in_water(prey_pos, -40.0):
		d.prey = null
		d.hunt_t = 0.0
		_wander(d, delta, 70.0)
		return
	var dist2: float = d.pos.distance_to(prey_pos)
	var speed := (205.0 if dist2 > 380.0 else 318.0) * activity # stalk, then burst
	# Lead the target slightly
	var lead := prey_pos
	if not prey_ref.is_empty():
		lead += prey_ref.vel * clampf(dist2 / 320.0, 0.0, 0.8)
	_steer(d, (lead - d.pos).normalized() * speed, delta, 4.2)
	if dist2 < 74.0 and d.bite_t <= 0.0:
		d.bite_t = 0.9
		if prey_is_player:
			hp -= 9.0 if stage() == 0 else 6.0
			_show_message("A raptor bit you! Run, or reach the water!")
			if hp <= 0.0:
				_respawn()
		elif not prey_ref.is_empty():
			prey_ref.hp -= 16.0
			if prey_ref.hp <= 0.0:
				d.prey = null
				d.hunt_t = 0.0
				d.state = "feed"
				d.timer = 5.0
				# Respawn a fresh compy far away later via timer on the corpse
				prey_ref.timer = 20.0

func _update_wildlife(delta: float) -> void:
	for d in dinos:
		if d.hp <= 0.0:
			d.timer -= delta
			if d.timer <= 0.0:
				var nd := _make_dino(d.species, _rand_land_pos(600), d.scale)
				d.merge(nd, true)
			continue
		_update_dino(d, delta)
	for f in ferns:
		if f.amount <= 0.05:
			f.regrow -= delta
			if f.regrow <= 0.0:
				f.amount = 1.0

# ---------------------------------------------------------------- loop
func _process(delta: float) -> void:
	time += delta
	if message_t > 0.0:
		message_t -= delta
		if message_t <= 0.0:
			message = ""
	if started:
		day_t += delta / DAY_LENGTH
		if day_t >= 1.0:
			day_t -= 1.0
			day_count += 1
			_show_message("Day %d dawns over the Great Lake." % day_count)
		_update_player(delta)
		_update_wildlife(delta)
	_update_daylight()
	# Smooth camera with velocity lookahead
	var cam_target := player_pos + player_vel * 0.55
	camera.position = camera.position.lerp(cam_target, clampf(delta * 4.5, 0.0, 1.0))
	camera.position.x = clampf(camera.position.x, 206, WORLD_SIZE - 206)
	camera.position.y = clampf(camera.position.y, 458, WORLD_SIZE - 458)
	queue_redraw()

func _update_daylight() -> void:
	# Keyframe tint by time of day
	var keys := [
		[0.0, Color(0.32, 0.38, 0.62)], [0.22, Color(0.38, 0.42, 0.66)],
		[0.30, Color(1.0, 0.78, 0.62)], [0.38, Color(1, 1, 1)],
		[0.62, Color(1, 1, 1)], [0.72, Color(1.0, 0.72, 0.55)],
		[0.80, Color(0.4, 0.42, 0.68)], [1.0, Color(0.32, 0.38, 0.62)]]
	for i in keys.size() - 1:
		var a: Array = keys[i]
		var b: Array = keys[i + 1]
		if day_t >= a[0] and day_t <= b[0]:
			var t: float = (day_t - float(a[0])) / maxf(b[0] - a[0], 0.0001)
			modulate_node.color = (a[1] as Color).lerp(b[1], t)
			return

# ---------------------------------------------------------------- input / UI
func _unhandled_input(event: InputEvent) -> void:
	if not started:
		return
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed and t.position.x < 260 and joy_id == -1:
			joy_id = t.index
			joy_active = true
			joy_base = t.position
			joy_vec = Vector2.ZERO
		elif not t.pressed and t.index == joy_id:
			joy_id = -1
			joy_active = false
			joy_vec = Vector2.ZERO
	elif event is InputEventScreenDrag:
		var dr := event as InputEventScreenDrag
		if dr.index == joy_id:
			var off: Vector2 = dr.position - joy_base
			joy_vec = off / 52.0
			if joy_vec.length() > 1.0:
				joy_vec = joy_vec.normalized()
			if joy_vec.length() < 0.14:
				joy_vec = Vector2.ZERO
	elif event is InputEventKey:
		var k := event as InputEventKey
		if k.pressed and not k.echo and (k.physical_keycode == KEY_E or k.physical_keycode == KEY_SPACE):
			try_interact()

func _make_button(text: String, rect: Rect2, font_size: int) -> Button:
	var b := Button.new()
	b.text = text
	b.position = rect.position
	b.size = rect.size
	b.add_theme_font_size_override("font_size", font_size)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.16, 0.12, 0.72)
	sb.border_color = Color(1, 1, 1, 0.55)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(16)
	b.add_theme_stylebox_override("normal", sb)
	var sb2 := sb.duplicate() as StyleBoxFlat
	sb2.bg_color = Color(0.25, 0.4, 0.25, 0.85)
	b.add_theme_stylebox_override("pressed", sb2)
	b.add_theme_stylebox_override("hover", sb2)
	return b

func _build_ui() -> void:
	var layer := $HUDLayer
	# Action buttons (bottom right)
	var eat_btn := _make_button("EAT /\nDRINK", Rect2(412 - 116, 915 - 176, 92, 92), 17)
	eat_btn.pressed.connect(try_interact)
	layer.add_child(eat_btn)
	var sprint_btn := _make_button("SPRINT", Rect2(412 - 116, 915 - 286, 92, 64), 15)
	sprint_btn.button_down.connect(func() -> void: sprint_held = true)
	sprint_btn.button_up.connect(func() -> void: sprint_held = false)
	layer.add_child(sprint_btn)
	# Title screen
	var title := Control.new()
	title.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.1, 0.09, 0.82)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	title.add_child(bg)
	var name_lbl := Label.new()
	name_lbl.text = "HATCHLING"
	name_lbl.add_theme_font_size_override("font_size", 54)
	name_lbl.add_theme_color_override("font_color", Color(0.98, 0.9, 0.7))
	name_lbl.position = Vector2(0, 190)
	name_lbl.size = Vector2(412, 70)
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_child(name_lbl)
	var sub := Label.new()
	sub.text = "Godot M1 · playable slice\n\nYou are a Parasaurolophus hatchling on the\nGrassland shore of the Great Lake.\nEat ferns. Drink. Grow. Don't get eaten.\n\nLeft thumb: move · Buttons: eat/drink, sprint\nKeyboard: WASD/arrows, Shift, E"
	sub.add_theme_font_size_override("font_size", 17)
	sub.add_theme_color_override("font_color", Color(0.92, 0.95, 0.9))
	sub.position = Vector2(0, 280)
	sub.size = Vector2(412, 240)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_child(sub)
	var start_btn := _make_button("HATCH", Rect2(106, 560, 200, 68), 26)
	start_btn.pressed.connect(func() -> void:
		title.queue_free()
		start_game())
	title.add_child(start_btn)
	var ver := Label.new()
	ver.text = "HATCHLING — Godot M1 · v0.1.0 · sibling of the HTML game"
	ver.add_theme_font_size_override("font_size", 12)
	ver.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	ver.position = Vector2(0, 880)
	ver.size = Vector2(412, 20)
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_child(ver)
	layer.add_child(title)

# ---------------------------------------------------------------- debug hooks
func debug_state() -> Dictionary:
	var counts := {}
	for d in dinos:
		counts[d.species] = int(counts.get(d.species, 0)) + 1
	return {"started": started, "player_pos": str(player_pos), "hp": hp,
		"hunger": hunger, "thirst": thirst, "growth": growth, "stage": stage_name(),
		"wild_total": dinos.size(), "wild_counts": counts,
		"trees": trees.size(), "ferns": ferns.size(), "day_t": day_t}

func debug_force_eat() -> Dictionary:
	if not started:
		start_game()
	ferns.append({"pos": player_pos + Vector2(30, 0), "amount": 1.0, "regrow": 0.0, "seed": 1.0})
	var g0 := growth
	try_interact()
	return {"growth_before": g0, "growth_after": growth, "hunger": hunger}

# ---------------------------------------------------------------- drawing
func _view_rect() -> Rect2:
	var vp := get_viewport_rect().size
	return Rect2(camera.position - vp / 2 - Vector2(220, 220), vp + Vector2(440, 440))

func _hash2(x: int, y: int) -> float:
	var n := sin(float(x) * 127.1 + float(y) * 311.7) * 43758.5453
	return n - floor(n)

func _draw() -> void:
	var view := _view_rect()
	# Ground: biome-tinted grass cells with deterministic variation
	var cell := 300.0
	var x0 := int(floor(view.position.x / cell))
	var x1 := int(floor(view.end.x / cell))
	var y0 := int(floor(view.position.y / cell))
	var y1 := int(floor(view.end.y / cell))
	for cx in range(x0, x1 + 1):
		for cy in range(y0, y1 + 1):
			var h := _hash2(cx, cy)
			var base := Color(0.36, 0.55, 0.27).lerp(Color(0.55, 0.62, 0.3), h)
			# Golden dry tint away from water, deeper green near lake
			var center := Vector2((cx + 0.5) * cell, (cy + 0.5) * cell)
			var ln := _lake_norm(center)
			if ln < 1.6:
				base = base.lerp(Color(0.24, 0.48, 0.26), clampf(1.6 - ln, 0.0, 0.6))
			draw_rect(Rect2(cx * cell, cy * cell, cell + 1, cell + 1), base)
			# Grass tufts
			for i in 7:
				var gx := cx * cell + _hash2(cx * 7 + i, cy) * cell
				var gy := cy * cell + _hash2(cx, cy * 7 + i) * cell
				if _in_water(Vector2(gx, gy), 0.0):
					continue
				var sway := sin(time * 1.6 + gx * 0.01 + gy * 0.013) * 2.0
				var gc := base.darkened(0.18)
				draw_line(Vector2(gx, gy), Vector2(gx + sway, gy - 9), gc, 1.6)
				draw_line(Vector2(gx + 3, gy), Vector2(gx + 5 + sway, gy - 7), gc, 1.4)
	# Sandy shore then lake
	_draw_ellipse(LAKE_CENTER, LAKE_RADII * 1.045, Color(0.82, 0.74, 0.52))
	_draw_ellipse(LAKE_CENTER, LAKE_RADII, Color(0.2, 0.5, 0.74))
	_draw_ellipse(LAKE_CENTER + Vector2(-160, -110), LAKE_RADII * 0.72, Color(0.28, 0.58, 0.8, 0.55))
	# River: sand banks, water, moving current glints
	for i in RIVER_POINTS.size() - 1:
		draw_line(RIVER_POINTS[i], RIVER_POINTS[i + 1], Color(0.82, 0.74, 0.52), RIVER_HALF_WIDTH * 2 + 36)
	for i in RIVER_POINTS.size() - 1:
		draw_line(RIVER_POINTS[i], RIVER_POINTS[i + 1], Color(0.22, 0.52, 0.76), RIVER_HALF_WIDTH * 2)
	for i in 26:
		var seg := i % (RIVER_POINTS.size() - 1)
		var t := fmod(time * 0.05 + _hash2(i, 99), 1.0)
		var p: Vector2 = RIVER_POINTS[seg].lerp(RIVER_POINTS[seg + 1], t)
		p += Vector2(sin(i * 7.0) * 60.0, cos(i * 5.0) * 40.0)
		if view.has_point(p):
			draw_arc(p, 16.0 + 8.0 * sin(time + i), 0.2, 2.4, 10, Color(1, 1, 1, 0.28), 2.0)
	# Lake sparkle
	for i in 22:
		var a := _hash2(i, 7) * TAU
		var rr := sqrt(_hash2(i, 13)) * 0.88
		var p := LAKE_CENTER + Vector2(cos(a) * LAKE_RADII.x, sin(a) * LAKE_RADII.y) * rr
		if view.has_point(p):
			var tw := 0.5 + 0.5 * sin(time * 2.0 + i * 1.7)
			draw_line(p - Vector2(9, 0), p + Vector2(9, 0), Color(1, 1, 1, 0.1 + 0.22 * tw), 2.0)
	# Y-sorted drawables: ferns, rocks, trees, dinos, player
	var items: Array = []
	for f in ferns:
		if view.has_point(f.pos):
			items.append([f.pos.y, 0, f])
	for r in rocks:
		if view.has_point(r.pos):
			items.append([r.pos.y, 1, r])
	for t in trees:
		if view.has_point(t.pos):
			items.append([t.pos.y, 2, t])
	for d in dinos:
		if d.hp > 0 and view.has_point(d.pos):
			items.append([d.pos.y, 3, d])
	items.append([player_pos.y, 4, null])
	items.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for it in items:
		match int(it[1]):
			0: _draw_fern(it[2])
			1: _draw_rock(it[2])
			2: _draw_tree(it[2])
			3: _draw_dino(it[2].species, it[2].pos, it[2].dir, it[2].scale,
				it[2].vel.length(), it[2].phase, false)
			4: _draw_dino("para", player_pos, player_dir, STAGE_SCALE[stage()],
				player_vel.length(), 0.0, true)

func _draw_ellipse(c: Vector2, radii: Vector2, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 48:
		var a := TAU * float(i) / 48.0
		pts.append(c + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	draw_colored_polygon(pts, col)

func _draw_fern(f: Dictionary) -> void:
	var p: Vector2 = f.pos
	if f.amount <= 0.05:
		draw_circle(p, 7, Color(0.4, 0.45, 0.25, 0.6)) # eaten stump, regrowing
		return
	draw_circle(p + Vector2(3, 4), 15, Color(0, 0, 0, 0.16))
	for i in 7:
		var a := -PI / 2 + (float(i) - 3.0) * 0.42 + sin(time * 1.4 + f.seed + i) * 0.05
		var tip := p + Vector2(cos(a), sin(a)) * (26.0 + 6.0 * sin(f.seed + i * 2.0))
		var mid := p + Vector2(cos(a), sin(a)) * 14.0 + Vector2(0, -4)
		var col := Color(0.16, 0.5, 0.24).lerp(Color(0.35, 0.72, 0.3), float(i) / 7.0)
		draw_line(p, mid, col.darkened(0.15), 3.4)
		draw_line(mid, tip, col, 2.6)
	draw_circle(p, 5, Color(0.2, 0.55, 0.26))

func _draw_rock(r: Dictionary) -> void:
	var p: Vector2 = r.pos
	var rad: float = r.r
	draw_circle(p + Vector2(4, rad * 0.35), rad * 0.85, Color(0, 0, 0, 0.18))
	var pts := PackedVector2Array()
	for i in 7:
		var a: float = TAU * float(i) / 7.0 + float(r.seed)
		var rr := rad * (0.78 + 0.3 * _hash2(i, int(r.seed)))
		pts.append(p + Vector2(cos(a) * rr, sin(a) * rr * 0.78))
	draw_colored_polygon(pts, Color(0.52, 0.52, 0.55))
	var top := PackedVector2Array()
	for i in 5:
		var a2: float = TAU * float(i) / 5.0 + float(r.seed) + 0.4
		top.append(p + Vector2(cos(a2) * rad * 0.55, sin(a2) * rad * 0.4 - rad * 0.18))
	draw_colored_polygon(top, Color(0.66, 0.66, 0.68))

func _draw_tree(t: Dictionary) -> void:
	var p: Vector2 = t.pos
	var r: float = t.r
	# Cast shadow + trunk (canopy lifted, like the HTML 2.5D pass)
	draw_circle(p + Vector2(r * 0.35, r * 0.22), r * 0.95, Color(0, 0, 0, 0.2))
	draw_line(p, p + Vector2(0, -r * 0.55), Color(0.36, 0.25, 0.16), r * 0.22)
	draw_line(p + Vector2(0, -r * 0.3), p + Vector2(-r * 0.3, -r * 0.62), Color(0.36, 0.25, 0.16), r * 0.11)
	draw_line(p + Vector2(0, -r * 0.38), p + Vector2(r * 0.32, -r * 0.66), Color(0.36, 0.25, 0.16), r * 0.11)
	var canopy_c := p + Vector2(0, -r * 0.78)
	var sway := sin(time * 0.9 + t.seed) * 2.0
	var base := Color(0.15, 0.42, 0.2).lightened(t.shade)
	# Lobe-cluster canopy: dark underside, mid lobes, lit top
	for i in 6:
		var a: float = TAU * float(i) / 6.0 + float(t.seed)
		var off := Vector2(cos(a) * r * 0.52 + sway, sin(a) * r * 0.34)
		draw_circle(canopy_c + off + Vector2(0, 6), r * 0.52, base.darkened(0.32))
	for i in 6:
		var a2: float = TAU * float(i) / 6.0 + float(t.seed) + 0.3
		var off2 := Vector2(cos(a2) * r * 0.48 + sway, sin(a2) * r * 0.3)
		draw_circle(canopy_c + off2, r * 0.5, base)
	draw_circle(canopy_c + Vector2(sway - r * 0.14, -r * 0.2), r * 0.55, base.lightened(0.16))
	draw_circle(canopy_c + Vector2(sway - r * 0.3, -r * 0.34), r * 0.3, base.lightened(0.3))

func _poly(points: Array, pos: Vector2, dir: float, scl: float, col: Color) -> void:
	var pts := PackedVector2Array()
	var c := cos(dir)
	var s := sin(dir)
	for pt in points:
		var v: Vector2 = pt * scl
		pts.append(pos + Vector2(v.x * c - v.y * s, v.x * s + v.y * c))
	draw_colored_polygon(pts, col)

func _pt(x: float, y: float, pos: Vector2, dir: float, scl: float) -> Vector2:
	var v := Vector2(x, y) * scl
	return pos + v.rotated(dir)

func _draw_dino(species: String, pos: Vector2, dir: float, scl: float,
		speed: float, phase: float, is_player: bool) -> void:
	var body := Color(0.55, 0.62, 0.42)
	var belly := Color(0.82, 0.84, 0.66)
	var dark := Color(0.34, 0.42, 0.27)
	match species:
		"trike":
			body = Color(0.62, 0.58, 0.45); belly = Color(0.85, 0.8, 0.66); dark = Color(0.42, 0.39, 0.3)
		"compy":
			body = Color(0.72, 0.62, 0.34); belly = Color(0.92, 0.86, 0.62); dark = Color(0.5, 0.42, 0.22)
		"raptor":
			body = Color(0.78, 0.45, 0.24); belly = Color(0.94, 0.78, 0.58); dark = Color(0.45, 0.24, 0.14)
		"para":
			body = Color(0.42, 0.66, 0.55); belly = Color(0.8, 0.9, 0.76); dark = Color(0.24, 0.45, 0.38)
	var bob := sin(time * (4.0 + speed * 0.045) + phase) * clampf(speed / 60.0, 0.0, 1.0) * 2.2
	var p := pos + Vector2(0, bob * 0.4)
	# Contact shadow
	draw_circle(pos + Vector2(5, 12 * scl), 34 * scl, Color(0, 0, 0, 0.22))
	if is_player:
		draw_arc(pos, 46 * scl + 6, 0, TAU, 32, Color(1, 0.9, 0.3, 0.75), 2.4)
	# Legs (animated swing)
	var swing := sin(time * (5.0 + speed * 0.05) + phase) * clampf(speed / 55.0, 0.0, 1.0)
	var leg_col := dark
	var leg_w := 7.0 * scl
	var hips := [Vector2(20, 10), Vector2(20, -10), Vector2(-24, 11), Vector2(-24, -11)]
	if species == "compy" or species == "raptor":
		hips = [Vector2(-6, 8), Vector2(-6, -8)]
	for i in hips.size():
		var hip: Vector2 = hips[i]
		var ph := swing if i % 2 == 0 else -swing
		var foot := hip + Vector2(ph * 13.0, 16.0 if hip.y > 0 else -2.0)
		draw_line(_pt(hip.x, hip.y, p, dir, scl), _pt(foot.x, foot.y, p, dir, scl), leg_col, leg_w)
	# Tail
	var tail_len := 58.0
	if species == "compy":
		tail_len = 66.0
	elif species == "trike":
		tail_len = 34.0
	_poly([Vector2(-30, -9), Vector2(-30 - tail_len, sin(time * 2.2 + phase) * 5.0),
		Vector2(-30, 9)], p, dir, scl, dark)
	# Body
	_poly([Vector2(38, 0), Vector2(24, -19), Vector2(-6, -24), Vector2(-34, -14),
		Vector2(-38, 2), Vector2(-24, 17), Vector2(8, 22), Vector2(30, 13)], p, dir, scl, body)
	_poly([Vector2(30, 4), Vector2(8, 18), Vector2(-20, 14), Vector2(-28, 2),
		Vector2(0, -4)], p, dir, scl, belly)
	# Back stripes / pattern
	for i in 4:
		var bx := 18.0 - float(i) * 13.0
		draw_line(_pt(bx, -16, p, dir, scl), _pt(bx - 4, 2, p, dir, scl),
			dark, 4.5 * scl)
	# Head per species
	match species:
		"para":
			# Long neck + duck bill + swept crest
			_poly([Vector2(30, -8), Vector2(52, -20), Vector2(66, -14), Vector2(64, -4),
				Vector2(48, 2), Vector2(34, 8)], p, dir, scl, body)
			_poly([Vector2(56, -18), Vector2(34, -34), Vector2(46, -12)], p, dir, scl, dark)
			draw_circle(_pt(58, -11, p, dir, scl), 3.2 * scl, Color(0.08, 0.08, 0.08))
		"trike":
			# Frill + horns + beak
			draw_circle(_pt(38, 0, p, dir, scl), 24 * scl, dark)
			draw_circle(_pt(42, 0, p, dir, scl), 19 * scl, body.lightened(0.12))
			_poly([Vector2(48, -8), Vector2(72, -13), Vector2(56, -1)], p, dir, scl, Color(0.92, 0.9, 0.82))
			_poly([Vector2(48, 8), Vector2(72, 13), Vector2(56, 1)], p, dir, scl, Color(0.92, 0.9, 0.82))
			_poly([Vector2(54, -4), Vector2(74, 0), Vector2(54, 5)], p, dir, scl, Color(0.88, 0.85, 0.74))
			draw_circle(_pt(52, -8, p, dir, scl), 3 * scl, Color(0.08, 0.08, 0.08))
			draw_circle(_pt(52, 8, p, dir, scl), 3 * scl, Color(0.08, 0.08, 0.08))
		"raptor":
			# Lean head, jaw, sickle claw hint
			_poly([Vector2(32, -7), Vector2(58, -10), Vector2(70, -3), Vector2(58, 4),
				Vector2(36, 8)], p, dir, scl, body)
			_poly([Vector2(48, 3), Vector2(66, 2), Vector2(52, 9)], p, dir, scl, belly)
			for i in 4:
				var tx := 52.0 + float(i) * 4.5
				draw_line(_pt(tx, 2, p, dir, scl), _pt(tx + 1, 7, p, dir, scl),
					Color(0.95, 0.94, 0.88), 1.8 * scl)
			draw_circle(_pt(50, -5, p, dir, scl), 3.4 * scl, Color(0.1, 0.05, 0.05))
			draw_arc(_pt(-2, 20, p, dir, scl), 9 * scl, dir + 2.6, dir + 4.4, 8,
				Color(0.92, 0.9, 0.82), 2.6 * scl)
		"compy":
			_poly([Vector2(30, -6), Vector2(54, -8), Vector2(62, -2), Vector2(48, 5),
				Vector2(32, 7)], p, dir, scl, body)
			draw_circle(_pt(48, -4, p, dir, scl), 3.6 * scl, Color(0.08, 0.08, 0.08))
	# Eye shine at night
	if _is_night():
		var eye_col := Color(1, 0.72, 0.3, 0.9) if species == "raptor" else Color(0.75, 1, 0.7, 0.8)
		draw_circle(_pt(54, -6, p, dir, scl), 2.2 * scl, eye_col)
