extends Control
## HUD overlay: stat bars, minimap, joystick, prompts. Reads state from Main.
## Drawn in screen space (412x915 design viewport, stretched by project settings).

var game: Node = null

func _ready() -> void:
	game = get_tree().current_scene

func _process(_delta: float) -> void:
	queue_redraw()

func _bar(x: float, y: float, w: float, frac: float, col: Color, label: String) -> void:
	draw_rect(Rect2(x - 1, y - 1, w + 2, 13), Color(0, 0, 0, 0.45))
	draw_rect(Rect2(x, y, w, 11), Color(0.08, 0.1, 0.08, 0.75))
	draw_rect(Rect2(x, y, w * clampf(frac, 0.0, 1.0), 11), col)
	draw_string(get_theme_default_font(), Vector2(x + 3, y + 9), label,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1, 1, 1, 0.95))

func _draw() -> void:
	if game == null:
		game = get_tree().current_scene
		if game == null:
			return
	var vp := get_viewport_rect().size
	if not game.started:
		return
	# Stat bars top-left
	_bar(10, 10, 150, game.hp / 100.0, Color(0.85, 0.3, 0.25), "HEALTH")
	_bar(10, 27, 150, game.hunger / 100.0, Color(0.95, 0.65, 0.2), "HUNGER")
	_bar(10, 44, 150, game.thirst / 100.0, Color(0.3, 0.65, 0.95), "THIRST")
	_bar(10, 61, 150, game.stamina / 100.0, Color(0.45, 0.85, 0.4), "STAMINA")
	_bar(10, 78, 150, game.growth_frac(), Color(0.85, 0.75, 0.95), "GROWTH")
	var font := get_theme_default_font()
	var stage_text := "Parasaurolophus · %s · Day %d %s" % [game.stage_name(), game.day_count, game.clock_text()]
	draw_string(font, Vector2(11, 106), stage_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0, 0, 0, 0.55))
	draw_string(font, Vector2(10, 105), stage_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 1, 1, 0.95))
	if game.message != "":
		var tw := font.get_string_size(game.message, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		draw_rect(Rect2((vp.x - tw) / 2 - 10, 118, tw + 20, 26), Color(0, 0, 0, 0.45))
		draw_string(font, Vector2((vp.x - tw) / 2, 137), game.message,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 0.95, 0.8))
	# Minimap top-right (world 6000x6000 -> 104px)
	var mm := Rect2(vp.x - 114, 10, 104, 104)
	draw_rect(mm.grow(2), Color(0, 0, 0, 0.5))
	draw_rect(mm, Color(0.32, 0.5, 0.27, 0.92))
	var lake_c: Vector2 = mm.position + game.LAKE_CENTER / game.WORLD_SIZE * mm.size
	draw_circle(lake_c, 19, Color(0.25, 0.55, 0.8, 0.95))
	for d in game.dinos:
		var p: Vector2 = mm.position + d.pos / game.WORLD_SIZE * mm.size
		var c := Color(1, 1, 1, 0.8)
		if d.species == "raptor":
			c = Color(1, 0.3, 0.25, 0.95)
		elif d.species == "trike":
			c = Color(0.9, 0.85, 0.6, 0.9)
		draw_circle(p, 2.2, c)
	var pp: Vector2 = mm.position + game.player_pos / game.WORLD_SIZE * mm.size
	draw_circle(pp, 3.6, Color(1, 0.9, 0.2))
	draw_arc(pp, 5.5, 0, TAU, 20, Color(1, 1, 1, 0.9), 1.5)
	# Context prompt above action button
	if game.prompt_text != "":
		var pw := font.get_string_size(game.prompt_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		draw_string(font, Vector2(vp.x - 24 - pw, vp.y - 196), game.prompt_text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 1, 1, 0.95))
	# Floating joystick
	if game.joy_active:
		draw_circle(game.joy_base, 52, Color(1, 1, 1, 0.14))
		draw_arc(game.joy_base, 52, 0, TAU, 36, Color(1, 1, 1, 0.45), 2.0)
		draw_circle(game.joy_base + game.joy_vec * 38.0, 24, Color(1, 1, 1, 0.4))
	# Version marker
	draw_string(font, Vector2(10, vp.y - 8), "HATCHLING Godot M1 · v0.1.0",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1, 1, 1, 0.55))
