extends RefCounted
## Rigged GLB model wrapper. See CREDITS.md.
## Para/Trike/Raptor: Quaternius "Animated LowPoly Dinosaurs" (CC0).
## Compsognathus (v0.5.6): Polyfork CC BY 4.0 rigged GLB (Idle/Walk/Run),
## replacing the procedural compy so all four species share the same
## low-poly flat-shaded art family. dino_factory.gd kept as fallback.
##
## Pack models face +Z and are authored huge (Para ~10.3m bone length,
## Trike ~16m, Raptor ~10.9m); BASE_SCALE normalises them to game size
## (adult Para ~4.6m, Trike ~4.8m, Raptor ~3.4m) and the inner node is
## yawed PI so they face -Z like the procedural models / movement math.

const DinoFactory := preload("res://scripts/dino_factory.gd")

const SCENES := {
	"para": preload("res://assets/dinos/parasaurolophus.glb"),
	"trike": preload("res://assets/dinos/triceratops.glb"),
	"raptor": preload("res://assets/dinos/velociraptor.glb"),
	"compy": preload("res://assets/dinos/compsognathus.glb"),
}
const BASE_SCALE := {"para": 0.45, "trike": 0.30, "raptor": 0.31, "compy": 1.44}
const CLIP_NAMES := {
	"para": "Parasaurolophus", "trike": "Triceratops", "raptor": "Velociraptor",
	"compy": "", # Polyfork clips are plain Idle/Walk/Run
}
# Reference ground speeds (m/s at scale 1.0) the authored clips read right at;
# playback speed = actual / reference, clamped, to avoid foot-sliding.
const WALK_REF := {"para": 2.2, "trike": 1.8, "raptor": 2.0, "compy": 1.4}
const RUN_REF := {"para": 7.0, "trike": 7.0, "raptor": 8.5, "compy": 5.5}
const RUN_THRESHOLD := 3.6 # m/s: above this, run clip instead of walk
const FAR_ANIM_DIST := 120.0 # beyond this, animation advances at ~8Hz

static var _rng := RandomNumberGenerator.new()

## Returns parts Dictionary compatible with main3d placement:
## {root, body, species, base_scale, anim (AnimationPlayer|null),
##  clips {idle/walk/run/attack/death/jump -> clip name}, current, acc}
static func build(species: String, tint_variation: bool = false) -> Dictionary:
	if not SCENES.has(species):
		var parts := DinoFactory.build(species)
		parts["species"] = species
		parts["base_scale"] = 1.0
		parts["anim"] = null
		parts["clips"] = {}
		parts["current"] = ""
		parts["acc"] = 0.0
		parts["procedural"] = true
		return parts
	var root := Node3D.new()
	var inner: Node3D = SCENES[species].instantiate()
	inner.rotation.y = PI # pack faces +Z; game convention is -Z
	root.add_child(inner)
	var ap: AnimationPlayer = null
	var stack: Array = [inner]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if n is AnimationPlayer:
			ap = n
		elif n is MeshInstance3D:
			var mi := n as MeshInstance3D
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			_tint(mi, species, tint_variation)
	var clips := {}
	if ap != null:
		# Manual advance: lets us throttle far-away dinos for phone perf.
		ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		var prefix: String = CLIP_NAMES[species]
		for key in ["Idle", "Walk", "Run", "Attack", "Death", "Jump"]:
			for clip in ap.get_animation_list():
				if clip.ends_with(prefix + "_" + key) or clip == key:
					clips[key.to_lower()] = clip
					if key in ["Idle", "Walk", "Run"]:
						ap.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
		# Compy GLB ships Idle/Walk/Run only: attack/screech ride the Run
		# clip (code motion sells pounce/screech), death settles to Idle.
		if not clips.has("attack") and clips.has("run"):
			clips["attack"] = clips["run"]
		if not clips.has("death") and clips.has("idle"):
			clips["death"] = clips["idle"]
	return {
		"root": root, "body": inner, "species": species,
		"base_scale": float(BASE_SCALE[species]), "anim": ap,
		"clips": clips, "current": "", "acc": 0.0, "procedural": false,
	}

## Species base tint (v0.3.7): pack materials read pale blue-grey under
## sky ambient — Cat's screenshot player especially. Multiply albedo
## toward each species' identity colour; wild individuals then get
## per-individual variation on top. Player gets base tint only.
const BASE_TINT := {
	"para": Color(0.66, 0.82, 0.56),   # olive-green, kills blue-grey
	"trike": Color(0.80, 0.76, 0.68),  # stone (v0.4.2 desaturated)
	"raptor": Color(0.60, 0.57, 0.52), # grey-brown (v0.4.2: was solid red at dusk)
	"compy": Color(0.82, 0.95, 0.72),  # olive over Polyfork tan palette
}

static func _tint(mi: MeshInstance3D, species: String, variation: bool) -> void:
	if _rng.seed == 0:
		_rng.seed = 20261219
	var warm := _rng.randf_range(-0.03, 0.04) if variation else 0.0
	var bright := _rng.randf_range(0.88, 1.10) if variation else 1.0
	var base: Color = BASE_TINT.get(species, Color(1, 1, 1))
	for i in mi.mesh.get_surface_count():
		var m := mi.get_surface_override_material(i)
		if m == null:
			m = mi.mesh.surface_get_material(i)
		if m is StandardMaterial3D:
			var dup := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
			var c := dup.albedo_color
			# Keep near-white/pale markings (belly, crest) from going
			# muddy: tint strength scales down as albedo gets brighter.
			var lum := (c.r + c.g + c.b) / 3.0
			var t := base.lerp(Color(1, 1, 1), clampf((lum - 0.55) * 1.2, 0.0, 0.65))
			dup.albedo_color = Color(
				clampf((c.r * t.r + warm) * bright, 0.0, 1.0),
				clampf(c.g * t.g * bright, 0.0, 1.0),
				clampf((c.b * t.b - warm * 0.6) * bright, 0.0, 1.0), c.a)
			dup.roughness = maxf(dup.roughness, 0.75)
			mi.set_surface_override_material(i, dup)

## Drive animation from locomotion state. force_clip ("attack"/"death")
## overrides locomotion while non-empty. dist = distance to player for LOD.
static func update_anim(parts: Dictionary, speed: float, delta: float,
		dist: float = 0.0, force_clip: String = "") -> void:
	var ap: AnimationPlayer = parts.get("anim")
	if ap == null:
		return # procedural fallback: main drives DinoFactory.animate instead
	var species: String = parts["species"]
	var want := "idle"
	var rate := 1.0
	if force_clip != "":
		want = force_clip
	elif speed > RUN_THRESHOLD:
		want = "run"
		rate = clampf(speed / float(RUN_REF[species]), 0.65, 1.55)
	elif speed > 0.35:
		want = "walk"
		rate = clampf(speed / float(WALK_REF[species]), 0.6, 1.7)
	var clips: Dictionary = parts["clips"]
	if clips.has(want) and String(parts["current"]) != want:
		ap.play(clips[want], 0.2) # 0.2s crossfade
		parts["current"] = want
	ap.speed_scale = rate
	# LOD: far dinos advance animation at ~8Hz instead of every frame.
	if dist > FAR_ANIM_DIST:
		parts["acc"] = float(parts["acc"]) + delta
		if float(parts["acc"]) >= 0.12:
			ap.advance(float(parts["acc"]))
			parts["acc"] = 0.0
	else:
		ap.advance(delta)
