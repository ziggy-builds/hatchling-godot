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
		parts["blend"] = {"idle": 1.0, "walk": 0.0, "run": 0.0}
		parts["blend_speed"] = 0.0
		parts["meshes"] = []
		parts["flash_t"] = 0.0
		parts["procedural"] = true
		return parts
	var root := Node3D.new()
	var meshes: Array = []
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
			meshes.append(mi)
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
		# v0.6.0: locomotion blend state + hit-flash meshes.
		"blend": {"idle": 1.0, "walk": 0.0, "run": 0.0},
		"blend_speed": 0.0, "meshes": meshes, "flash_t": 0.0,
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

## Drive animation from locomotion state (v0.6.0 blend pass).
## BlendSpace-style weights idle/walk/run from smoothed speed; the
## dominant clip only changes when its weight beats the current clip's
## by a hysteresis margin, crossfading 0.28s — no clip popping at the
## walk/run threshold. force_clip ("attack"/"death") overrides while
## non-empty. dist = distance to player for LOD.
static func blend_weights(speed: float) -> Dictionary:
	var run_w := smoothstep(2.8, 4.6, speed)
	var idle_w := clampf(1.0 - speed / 0.9, 0.0, 1.0) * (1.0 - run_w)
	var walk_w := clampf(1.0 - idle_w - run_w, 0.0, 1.0)
	var total := maxf(idle_w + walk_w + run_w, 0.0001)
	return {"idle": idle_w / total, "walk": walk_w / total, "run": run_w / total}

static func update_anim(parts: Dictionary, speed: float, delta: float,
		dist: float = 0.0, force_clip: String = "") -> void:
	var ap: AnimationPlayer = parts.get("anim")
	if ap == null:
		return # procedural fallback: main drives DinoFactory.animate instead
	var species: String = parts["species"]
	# Smoothed speed so blend weights glide instead of jittering.
	var bs := lerpf(float(parts.get("blend_speed", 0.0)), speed,
		1.0 - exp(-8.0 * maxf(delta, 0.0)))
	parts["blend_speed"] = bs
	var weights := blend_weights(bs)
	parts["blend"] = weights
	var want := "idle"
	var rate := 1.0
	if force_clip != "":
		want = force_clip
		# Anticipation/strike/recovery read: attack clip plays a touch
		# fast so the strike lands inside the 0.55s override window.
		rate = 1.18 if force_clip == "attack" else 1.0
	else:
		var cur := String(parts["current"])
		var best := "idle"
		for k in ["idle", "walk", "run"]:
			if float(weights[k]) > float(weights[best]):
				best = k
		# Hysteresis: keep current locomotion clip unless beaten clearly.
		want = best
		if cur in ["idle", "walk", "run"] and cur != best \
				and float(weights[best]) < float(weights[cur]) + 0.14:
			want = cur
		rate = clampf(
			float(weights["walk"]) * bs / float(WALK_REF[species])
			+ float(weights["run"]) * bs / float(RUN_REF[species])
			+ float(weights["idle"]) * 1.0, 0.55, 1.65)
	var clips: Dictionary = parts["clips"]
	if clips.has(want) and String(parts["current"]) != want:
		ap.play(clips[want], 0.28 if force_clip == "" else 0.12)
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

## Hit flash (v0.6.0): brief warm emission on every surface material.
## Materials are already per-model duplicates from _tint, so flashing
## one dino never flashes the herd.
static func set_flash(parts: Dictionary, on: bool) -> void:
	for mi in parts.get("meshes", []):
		var mesh_i := mi as MeshInstance3D
		if mesh_i == null or mesh_i.mesh == null:
			continue
		for i in mesh_i.mesh.get_surface_count():
			var m := mesh_i.get_surface_override_material(i)
			if m is StandardMaterial3D:
				var sm := m as StandardMaterial3D
				sm.emission_enabled = on
				if on:
					sm.emission = Color(0.85, 0.25, 0.12)
					sm.emission_energy_multiplier = 0.85
