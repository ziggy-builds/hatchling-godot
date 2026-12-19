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
			_surface(mi, species, tint_variation)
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

## --- v0.7.5 surfacing (Cat, lead surfacing artist) ---
## Dino GLBs ship NO UVs, so skin detail is triplanar in BODY space:
## position relative to the model origin, projected on the facing
## basis, normalised by growth scale. Pattern sticks to the animal,
## never swims with world movement, and needs no re-export — rigs and
## clips are untouched, only surface materials are replaced.
## Hide textures are Blender-generated (~/workspace/blender/scripts/
## build_hide.py): fine pebbly tubercle skin (jittered Voronoi cells,
## shallow grooves, wrinkle creases, mottling), albedo detail RGB +
## height in alpha (derivative bump), roughness map, 512px + mips.
## hide_coarse (34 cells/tile) Para/Trike ~3cm tubercles, hide_fine
## (46/tile) Raptor/Compy ~1.5-2cm. v0.7.5 shield scales read as
## knitwear and v0.7.6 larger plates as cobblestone/turtle shell on
## Cat's phone — real hide detail is FINE and LOW contrast, visible
## close, melting to tone at distance; pattern is pigment, not plates.
const SCALE_TEX := {
	"coarse_albedo": preload("res://assets/textures/hide_coarse_albedo.png"),
	"coarse_rough": preload("res://assets/textures/hide_coarse_rough.png"),
	"fine_albedo": preload("res://assets/textures/hide_fine_albedo.png"),
	"fine_rough": preload("res://assets/textures/hide_fine_rough.png"),
}
const SKIN_SHADER := """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D scale_albedo : filter_linear_mipmap, repeat_enable;
uniform sampler2D scale_rough : filter_linear_mipmap, repeat_enable;
uniform vec4 base_color = vec4(0.4, 0.45, 0.3, 1.0);
uniform vec4 dorsal_color = vec4(0.25, 0.32, 0.18, 1.0);
uniform vec4 belly_color = vec4(0.85, 0.84, 0.68, 1.0);
uniform vec4 accent_color = vec4(0.65, 0.35, 0.15, 1.0);
uniform int pattern = 0; // 0 none, 1 flank stripes, 2 frill rings, 3 dorsal+tail bands, 4 spots
uniform float pattern_strength = 1.0;
uniform float body_len = 4.0;
uniform float body_h = 2.0;
uniform float vertex_scale = 45.0; // skeleton-space unit -> adult metres
uniform int axis_mode = 0; // 0 Quaternius (x side, y along, z up), 1 compy (x side, y up, z along)
uniform float scale_freq = 2.2; // texture tiles per body metre
uniform float detail_strength = 0.45;
uniform float bump_strength = 0.8;
uniform float rough_base = 1.0;
uniform float use_vcolor = 0.0;
uniform float flash = 0.0;
varying vec3 bpos;    // body space: x side, y up (m above origin), z along (head +)
varying vec3 bnormal;
varying vec4 vcolor;
float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}
float vnoise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash12(i), hash12(i + vec2(1, 0)), u.x),
		mix(hash12(i + vec2(0, 1)), hash12(i + vec2(1, 1)), u.x), u.y);
}
void vertex() {
	// VERTEX/NORMAL here are post-skinning, in skeleton space (tiny
	// units for the Quaternius pack). Remap axes to body space and
	// scale to adult metres; growth scaling is on the root node, so
	// pattern size tracks body size automatically.
	if (axis_mode == 0) {
		bpos = vec3(VERTEX.x, VERTEX.z, VERTEX.y) * vertex_scale;
		bnormal = normalize(vec3(NORMAL.x, NORMAL.z, NORMAL.y));
	} else {
		bpos = vec3(VERTEX.x, VERTEX.y, VERTEX.z) * vertex_scale;
		bnormal = normalize(NORMAL);
	}
	vcolor = COLOR;
}
vec4 tri_sample(sampler2D tex, vec3 p, vec3 blend) {
	return texture(tex, p.zy) * blend.x
		+ texture(tex, p.xz) * blend.y
		+ texture(tex, p.xy) * blend.z;
}
void fragment() {
	vec3 blend = pow(abs(bnormal), vec3(4.0));
	blend /= max(blend.x + blend.y + blend.z, 0.0001);
	float up_n0 = clamp(bpos.y / body_h, 0.0, 1.0);
	float along0 = bpos.z / body_len;
	// Region density: finer tubercles on legs/head, flank at base size.
	float density = 1.0 + 0.30 * smoothstep(0.35, 0.05, up_n0)
		+ 0.20 * smoothstep(0.18, 0.38, along0);
	vec3 tp = bpos * scale_freq * density;
	vec4 detail = tri_sample(scale_albedo, tp, blend);
	float rough = tri_sample(scale_rough, tp, blend).r;
	float up_n = clamp(bpos.y / body_h, 0.0, 1.0);
	float along_n = bpos.z / body_len; // head +, tail -
	// Countershading: dorsal dark on up-facing/high, belly pale low/down.
	float dorsal_m = smoothstep(0.45, 0.95, up_n) * smoothstep(-0.25, 0.45, bnormal.y);
	float belly_m = smoothstep(0.42, 0.08, up_n) * smoothstep(0.35, -0.35, bnormal.y);
	vec3 col = base_color.rgb;
	if (use_vcolor > 0.5) { float lum = dot(vcolor.rgb, vec3(0.333));
		col *= mix(vcolor.rgb, vec3(lum), 0.45) * 1.15; }
	col = mix(col, dorsal_color.rgb, dorsal_m * 0.75);
	col = mix(col, belly_color.rgb, belly_m * 0.72);
	float flank_m = smoothstep(0.35, 0.75, abs(bnormal.x))
		* smoothstep(0.08, 0.3, up_n) * smoothstep(0.95, 0.6, up_n);
	if (pattern == 1) { // Para: flank stripes sweeping toward the tail
		float s = sin(along_n * 26.0 + up_n * 5.0 + vnoise(bpos.zy * 1.5) * 2.0);
		float stripe = smoothstep(0.15, 0.75, s) * flank_m;
		col = mix(col, dorsal_color.rgb * 0.88, stripe * 0.26 * pattern_strength);
		float crest_line = smoothstep(0.86, 1.0, up_n) * smoothstep(0.0, 0.25, along_n);
		col = mix(col, accent_color.rgb, crest_line * 0.30 * pattern_strength);
	} else if (pattern == 2) { // Trike: frill rings + rust blotches
		float head_m = smoothstep(0.16, 0.30, along_n) * smoothstep(0.25, 0.5, up_n);
		float ring_d = length(vec2(bpos.x, bpos.y - body_h * 0.62));
		float rings = smoothstep(0.1, 0.8, sin(ring_d * 10.0 + vnoise(bpos.xy * 2.0) * 1.5)) * head_m;
		col = mix(col, accent_color.rgb, rings * 0.10 * pattern_strength);
		float blotch = smoothstep(0.55, 0.80, vnoise(bpos.zy * 1.1 + 4.0)) * flank_m;
		col = mix(col, accent_color.rgb * 0.9, blotch * 0.10 * pattern_strength);
	} else if (pattern == 3) { // Raptor: dorsal stripe + tail banding
		float stripe = smoothstep(0.30, 0.10, abs(bpos.x))
			* smoothstep(0.50, 0.85, up_n) * smoothstep(-0.1, 0.4, bnormal.y);
		col = mix(col, dorsal_color.rgb, stripe * 0.75 * pattern_strength);
		float tail_m = smoothstep(-0.16, -0.30, along_n);
		float bands = smoothstep(0.0, 0.7, sin(along_n * 34.0)) * tail_m;
		col = mix(col, dorsal_color.rgb, bands * 0.30 * pattern_strength);
		float flank_line = smoothstep(0.05, 0.015, abs(up_n - 0.52)) * flank_m;
		col = mix(col, accent_color.rgb, flank_line * 0.14 * pattern_strength);
	} else if (pattern == 4) { // Compy: dappled spots
		float spots = smoothstep(0.60, 0.74, vnoise(vec2(along_n * 14.0, up_n * 7.0) + bpos.x * 3.0));
		col = mix(col, accent_color.rgb, spots * (flank_m + dorsal_m * 0.6) * 0.26 * pattern_strength);
	}
	// Two-octave macro mottling: breaks tiling, flanks never read flat.
	col *= 0.88 + vnoise(bpos.zy * 0.55 + bpos.x * 0.7) * 0.16
		+ vnoise(bpos.zy * 2.3 + 7.0) * 0.08;
	// Scale detail multiply; fades with distance (no shimmer/knit far).
	float dist_fade = mix(1.0, 0.15, smoothstep(10.0, 26.0, length(VERTEX)));
	vec3 detail_mul = mix(vec3(1.0), detail.rgb,
		detail_strength * dist_fade);
	ALBEDO = col * detail_mul;
	ROUGHNESS = clamp(rough * rough_base + belly_m * 0.12, 0.3, 1.0);
	SPECULAR = 0.25;
	// Derivative bump from scale height (alpha): relief without tangents.
	float hgt = detail.a;
	vec3 dpx = dFdx(VERTEX); vec3 dpy = dFdy(VERTEX);
	float dhx = dFdx(hgt); float dhy = dFdy(hgt);
	vec3 r1 = cross(dpy, NORMAL); vec3 r2 = cross(NORMAL, dpx);
	float det = dot(dpx, r1);
	vec3 grad = sign(det) * (dhx * r1 + dhy * r2);
	NORMAL = normalize(abs(det) * NORMAL - bump_strength * dist_fade * grad);
	EMISSION = vec3(0.85, 0.25, 0.12) * flash;
}
"""

## Per-species surfacing: body metrics (adult metres, species.gd),
## basis_ref = mesh node scale x BASE_SCALE, scale variant/frequency,
## and per-material-name palettes (material names from the GLBs).
## Colours are sRGB hex; converted to linear when set as uniforms.
const SURFACE := {
	"para": {"len": 4.6, "h": 2.6, "basis": 45.0, "variant": "coarse",
		"freq": 0.90, "bump": 0.028, "pattern": 1,
		"mats": {
			"Green": {"base": "77875c", "dorsal": "4c5c38", "belly": "d8d6b4", "accent": "96714c", "str": 1.0},
			"LightYellow": {"base": "93a06e", "dorsal": "4c5c38", "belly": "dedbb8", "accent": "96714c", "str": 0.7},
			"LightGreen": {"base": "aeb894", "dorsal": "7d8f5a", "belly": "e2e0c2", "accent": "96714c", "str": 0.45},
			"Red": {"base": "8f6242", "detail": 0.35, "dorsal": "8a5a34", "belly": "c08d55", "accent": "6f4526", "str": 0.0, "rough": 0.8, "pattern": 0},
		}},
	"trike": {"len": 4.8, "h": 1.9, "basis": 60.0, "variant": "coarse",
		"freq": 1.05, "bump": 0.025, "pattern": 2,
		"mats": {
			"Purple": {"base": "94836a", "dorsal": "6f6049", "belly": "cfc0a2", "accent": "77644e", "str": 1.0},
			"LightBrown": {"base": "a08e70", "dorsal": "77684e", "belly": "d8c8a8", "accent": "77644e", "str": 0.7},
			"Brown": {"base": "ddd2b8", "dorsal": "bfb096", "belly": "e9e0ca", "accent": "77644e", "str": 0.0, "rough": 0.7, "pattern": 0, "detail": 0.3},
		}},
	"raptor": {"len": 3.4, "h": 1.7, "basis": 31.0, "variant": "fine",
		"freq": 1.15, "bump": 0.022, "pattern": 3,
		"mats": {
			"Brown": {"base": "87755f", "dorsal": "4a3d31", "belly": "d6c9ac", "accent": "8a5f45", "str": 1.0},
			"LightBrown": {"base": "96836a", "dorsal": "554636", "belly": "dbceae", "accent": "8a5f45", "str": 0.7},
			"Black": {"base": "3a302a", "dorsal": "2a211d", "belly": "5c4c42", "accent": "8a5f45", "str": 0.0, "rough": 0.65, "pattern": 0, "detail": 0.3},
		}},
	"compy": {"len": 1.9, "h": 0.95, "basis": 1.44, "variant": "fine",
		"freq": 1.55, "bump": 0.025, "pattern": 4,
		"mats": {
			"_default": {"base": "aeb28c", "dorsal": "6a7748", "belly": "e6dfc2", "accent": "55613a", "str": 1.0, "vcolor": 1.0},
		}},
}

static var _skin_shader: Shader = null

static func _hex(h: String, bright: float, warm: float) -> Color:
	var c := Color.html(h).srgb_to_linear()
	return Color(clampf(c.r * bright + warm, 0.0, 1.0),
		clampf(c.g * bright, 0.0, 1.0),
		clampf(c.b * bright - warm * 0.6, 0.0, 1.0))

static func _surface(mi: MeshInstance3D, species: String, variation: bool) -> void:
	if _rng.seed == 0:
		_rng.seed = 20261219
	if _skin_shader == null:
		_skin_shader = Shader.new()
		_skin_shader.code = SKIN_SHADER
	var warm := _rng.randf_range(-0.015, 0.02) if variation else 0.0
	var bright := _rng.randf_range(0.88, 1.10) if variation else 1.0
	var cfg: Dictionary = SURFACE.get(species, {})
	if cfg.is_empty():
		return
	for i in mi.mesh.get_surface_count():
		var src := mi.mesh.surface_get_material(i)
		var mat_name := src.resource_name if src != null else ""
		var mats: Dictionary = cfg["mats"]
		var pal: Dictionary = mats.get(mat_name, mats.get("_default", {}))
		if pal.is_empty():
			continue
		var m := ShaderMaterial.new()
		m.shader = _skin_shader
		m.set_shader_parameter("scale_albedo", SCALE_TEX[cfg["variant"] + "_albedo"])
		m.set_shader_parameter("scale_rough", SCALE_TEX[cfg["variant"] + "_rough"])
		m.set_shader_parameter("base_color", _hex(pal["base"], bright, warm))
		m.set_shader_parameter("dorsal_color", _hex(pal["dorsal"], bright, warm))
		m.set_shader_parameter("belly_color", _hex(pal["belly"], bright, warm))
		m.set_shader_parameter("accent_color", _hex(pal["accent"], bright, warm))
		m.set_shader_parameter("pattern", int(pal.get("pattern", cfg["pattern"])))
		m.set_shader_parameter("pattern_strength", float(pal.get("str", 1.0)))
		m.set_shader_parameter("body_len", float(cfg["len"]))
		m.set_shader_parameter("body_h", float(cfg["h"]))
		m.set_shader_parameter("vertex_scale", float(cfg["basis"]))
		m.set_shader_parameter("axis_mode", 1 if species == "compy" else 0)
		m.set_shader_parameter("scale_freq", float(cfg["freq"]))
		m.set_shader_parameter("bump_strength", float(cfg["bump"]) * float(pal.get("detail", 0.9)) / 0.9)
		m.set_shader_parameter("detail_strength", float(pal.get("detail", 0.9)))
		m.set_shader_parameter("rough_base", float(pal.get("rough", 1.0)))
		m.set_shader_parameter("use_vcolor", float(pal.get("vcolor", 0.0)))
		m.set_shader_parameter("flash", 0.0)
		mi.set_surface_override_material(i, m)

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
			if m is ShaderMaterial:
				(m as ShaderMaterial).set_shader_parameter("flash", 0.85 if on else 0.0)
			elif m is StandardMaterial3D:
				var sm := m as StandardMaterial3D
				sm.emission_enabled = on
				if on:
					sm.emission = Color(0.85, 0.25, 0.12)
					sm.emission_energy_multiplier = 0.85
