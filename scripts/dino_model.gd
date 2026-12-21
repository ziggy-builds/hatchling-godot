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
	# v0.8.0 Cat uploads (Dino Survival scaffold): rigged theropods,
	# Idle shipped; Walk/Run/Attack/Death/Jump authored in Blender.
	"carno": preload("res://assets/dinos/carnotaurus.glb"),
	"omni": preload("res://assets/dinos/omniraptor.glb"),
}
const BASE_SCALE := {"para": 0.45, "trike": 0.30, "raptor": 0.31, "compy": 1.44,
	"carno": 0.72, "omni": 0.62} # uploads are metres: carno 8.8m->6.3m, omni 4.8m->3.0m
const CLIP_NAMES := {
	"para": "Parasaurolophus", "trike": "Triceratops", "raptor": "Velociraptor",
	"compy": "", # Polyfork clips are plain Idle/Walk/Run
	"carno": "", "omni": "", # plain Idle/Walk/Run/Attack/Death/Jump
}
# Reference ground speeds (m/s at scale 1.0) the authored clips read right at;
# playback speed = actual / reference, clamped, to avoid foot-sliding.
const WALK_REF := {"para": 2.2, "trike": 1.8, "raptor": 2.0, "compy": 1.4, "carno": 2.4, "omni": 1.8}
const RUN_REF := {"para": 7.0, "trike": 7.0, "raptor": 8.5, "compy": 5.5, "carno": 8.0, "omni": 7.0}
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
		parts["face"] = {"meshes": 0, "features": 0, "bone": ""}
		parts["flash_t"] = 0.0
		parts["procedural"] = true
		return parts
	var root := Node3D.new()
	var meshes: Array = []
	var inner: Node3D = SCENES[species].instantiate()
	# Pack faces +Z (yaw PI); Cat uploads already face glTF -Z.
	inner.rotation.y = 0.0 if species in ["carno", "omni"] else PI
	root.add_child(inner)
	var ap: AnimationPlayer = null
	var skeleton: Skeleton3D = null
	var stack: Array = [inner]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if n is AnimationPlayer:
			ap = n
		elif n is Skeleton3D:
			skeleton = n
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
	var face := _attach_face(skeleton, species)
	return {
		"root": root, "body": inner, "species": species, "face": face,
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
uniform int pattern = 0; // 0 none, 1 flank stripes, 2 frill rings, 3 dorsal+tail bands, 4 spots, 5 horn/crest gradient
uniform float pattern_strength = 1.0;
uniform float body_len = 4.0;
uniform float body_h = 2.0;
uniform float vertex_scale = 45.0; // skeleton-space unit -> adult metres
uniform int axis_mode = 0; // 0 Quaternius, 1 compy, 2 uploads (x side, y up, head -z)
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
	} else if (axis_mode == 1) {
		bpos = vec3(VERTEX.x, VERTEX.y, VERTEX.z) * vertex_scale;
		bnormal = normalize(NORMAL);
	} else {
		bpos = vec3(VERTEX.x, VERTEX.y, -VERTEX.z) * vertex_scale;
		bnormal = normalize(vec3(NORMAL.x, NORMAL.y, -NORMAL.z));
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
	float detail_k = 1.0; // v0.7.8: frill/head detail reduction (crackle)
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
		col = mix(col, accent_color.rgb, rings * 0.07 * pattern_strength);
		detail_k = 1.0 - head_m * 0.82; // frill reads smooth, no crackle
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
	} else if (pattern == 5) { // Horns/crest/beak: dark base -> pale tip
		float grad = smoothstep(0.52, 1.05, up_n + along_n * 0.45);
		col = mix(dorsal_color.rgb, belly_color.rgb, grad);
		float beak_m = smoothstep(0.22, 0.38, along_n) * smoothstep(0.52, 0.24, up_n);
		col = mix(col, accent_color.rgb, beak_m * 0.38);
	} else if (pattern == 4) { // Compy: dappled spots
		float spots = smoothstep(0.60, 0.74, vnoise(vec2(along_n * 14.0, up_n * 7.0) + bpos.x * 3.0));
		col = mix(col, accent_color.rgb, spots * (flank_m + dorsal_m * 0.6) * 0.26 * pattern_strength);
	}
	// Jaw shading: lower head falls into soft shadow (v0.7.8 faces).
	float jaw_m = smoothstep(0.14, 0.32, along_n) * smoothstep(0.50, 0.20, up_n);
	col *= 1.0 - jaw_m * 0.14;
	// Two-octave macro mottling: breaks tiling, flanks never read flat.
	col *= 0.88 + vnoise(bpos.zy * 0.55 + bpos.x * 0.7) * 0.16
		+ vnoise(bpos.zy * 2.3 + 7.0) * 0.08;
	// Scale detail multiply; fades with distance (no shimmer/knit far).
	float dist_fade = mix(1.0, 0.15, smoothstep(10.0, 26.0, length(VERTEX)));
	vec3 detail_mul = mix(vec3(1.0), detail.rgb,
		detail_strength * dist_fade * detail_k);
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
	NORMAL = normalize(abs(det) * NORMAL - bump_strength * dist_fade * detail_k * grad);
	EMISSION = vec3(0.85, 0.25, 0.12) * flash;
}
// v0.9.0 toon banding (direction A, Cat pick): stepped diffuse in
// light() following the FlexibleToonShaderGD pattern (MIT, see
// CREDITS.md) — cuts/wrap/attenuation/rim — merged with the hide
// albedo above so pattern/faces stay, light goes clean-banded.
// Soft band edges (smoothstep across each cut) avoid aliasing
// shimmer at phone size; shadow floor keeps form in shade.
void light() {
	float atten = ATTENUATION;
	float x = clamp(dot(NORMAL, LIGHT) * 0.5 + 0.62, 0.0, 1.0); // wrap
	float cuts = 3.0;
	float s = x * cuts;
	float band = (floor(s) + smoothstep(0.32, 0.68, fract(s))) / cuts;
	band = mix(0.30, 1.0, clamp(band, 0.0, 1.0)); // iter1: shade side was near-black
	band *= mix(0.30, 1.0, atten); // cast shadow still reads
	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * band / PI;
	// Stepped specular: one clean highlight, no PBR smear.
	vec3 h = normalize(LIGHT + VIEW);
	float spec = step(0.86, pow(max(dot(NORMAL, h), 0.0), 42.0)) * atten;
	SPECULAR_LIGHT += spec * 0.10 * LIGHT_COLOR / PI;
	// Sky rim on the lit side: separates dino from foliage.
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	DIFFUSE_LIGHT += ALBEDO * rim * 0.30 * x * LIGHT_COLOR / PI;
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
			"Red": {"base": "8f6242", "detail": 0.2, "dorsal": "6f4526", "belly": "a8763f", "accent": "6f4526", "str": 1.0, "rough": 0.8, "pattern": 5},
		}},
	"trike": {"len": 4.8, "h": 1.9, "basis": 60.0, "variant": "coarse",
		"freq": 1.05, "bump": 0.025, "pattern": 2,
		"mats": {
			"Purple": {"base": "94836a", "dorsal": "6f6049", "belly": "cfc0a2", "accent": "77644e", "str": 1.0},
			"LightBrown": {"base": "a08e70", "dorsal": "77684e", "belly": "d8c8a8", "accent": "77644e", "str": 0.7},
			"Brown": {"base": "ddd2b8", "dorsal": "a08a68", "belly": "f0e6cc", "accent": "77644e", "str": 1.0, "rough": 0.85, "pattern": 5, "detail": 0.15},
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
	"carno": {"len": 6.3, "h": 2.45, "basis": 0.72, "variant": "coarse",
		"freq": 0.95, "bump": 0.026, "pattern": 3,
		"mats": {
			"carnotaurus_Body": {"base": "a97a5c", "dorsal": "6f4a38", "belly": "d9c39e", "accent": "a8643c", "str": 0.8},
			"carnotaurus_Horn": {"base": "ddd2b8", "dorsal": "a08a68", "belly": "f0e6cc", "accent": "77644e", "str": 1.0, "rough": 0.85, "pattern": 5, "detail": 0.15},
			"_default": {"base": "a97a5c", "dorsal": "6f4a38", "belly": "d9c39e", "accent": "a8643c", "str": 0.8},
		}},
	"omni": {"len": 3.0, "h": 1.15, "basis": 0.62, "variant": "fine",
		"freq": 1.35, "bump": 0.022, "pattern": 4,
		"mats": {
			"omniraptor_Body": {"base": "93a06e", "dorsal": "5d6b40", "belly": "e0d9b8", "accent": "5d6b40", "str": 1.0},
			"omniraptor_Horn": {"base": "ddd2b8", "dorsal": "a08a68", "belly": "f0e6cc", "accent": "77644e", "str": 1.0, "rough": 0.85, "pattern": 5, "detail": 0.15},
			"_default": {"base": "93a06e", "dorsal": "5d6b40", "belly": "e0d9b8", "accent": "5d6b40", "str": 1.0},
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
		m.set_shader_parameter("axis_mode", 1 if species == "compy" else (2 if species in ["carno", "omni"] else 0))
		m.set_shader_parameter("scale_freq", float(cfg["freq"]))
		m.set_shader_parameter("bump_strength", float(cfg["bump"]) * float(pal.get("detail", 0.9)) / 0.9)
		m.set_shader_parameter("detail_strength", float(pal.get("detail", 0.9)))
		m.set_shader_parameter("rough_base", float(pal.get("rough", 1.0)))
		m.set_shader_parameter("use_vcolor", float(pal.get("vcolor", 0.0)))
		m.set_shader_parameter("flash", 0.0)
		mi.set_surface_override_material(i, m)


## --- v0.7.8 facial details (Cat screenshot: "You can't see any
## facial details" — blank trike face, flat pale horns, crackle
## frill). The GLBs ship no eyes/nostrils/mouth. Face features are
## ONE combined vertex-coloured mesh per finish (glossy: iris/
## pupil/highlight/teeth; matte: socket/brow/nostril/mouth/beak)
## attached to the Head bone via BoneAttachment3D — 2 draw calls
## per dino, tracks head animation and growth scale, rigs/clips
## untouched. Coordinates are adult metres relative to the Head
## bone origin in (side, forward, up); bone-local units are
## metres / SURFACE basis (the skeleton basis magnitude at scale
## 1), so growth scaling on the root carries the face with it.
## Quaternius bone axes are (side, forward, up); compy bone axes
## are (-side, up, forward).
const FACE := {
	"para": {"eye": [0.155, 0.28, 0.02], "eye_r": 0.055, "iris": "7a5526",
		"brow": "4c5c38", "nostril": [0.070, 0.56, 0.06], "nostril_r": 0.028,
		"mouth": [0.085, 0.46, -0.12], "mouth_len": 0.18, "teeth": 0,
		"beak": [0.0, 0.55, -0.06], "beak_r": [0.075, 0.08, 0.055], "beak_col": "7c5638"},
	"trike": {"eye": [0.35, 0.34, 0.08], "eye_r": 0.058, "iris": "4a3420",
		"brow": "6f6049", "nostril": [0.14, 0.58, -0.16], "nostril_r": 0.038,
		"mouth": [0.21, 0.48, -0.30], "mouth_len": 0.22, "teeth": 0,
		"beak": [0.0, 0.58, -0.30], "beak_r": [0.10, 0.09, 0.07], "beak_col": "9a8560"},
	"raptor": {"eye": [0.140, 0.23, -0.02], "eye_r": 0.050, "iris": "f0b040",
		"brow": "3a2f26", "nostril": [0.055, 0.34, -0.02], "nostril_r": 0.020,
		"mouth": [0.115, 0.26, -0.10], "mouth_len": 0.24, "teeth": 4,
		"beak": [], "beak_r": [], "beak_col": "8a7350"},
	"compy": {"eye": [0.042, 0.075, 0.035], "eye_r": 0.031, "iris": "3a2c1c",
		"brow": "6a7748", "nostril": [0.020, 0.15, 0.008], "nostril_r": 0.011,
		"mouth": [0.032, 0.11, -0.032], "mouth_len": 0.11, "teeth": 3,
		"beak": [], "beak_r": [], "beak_col": "8a7350"},
	"carno": {"eye": [0.20, 0.30, 0.10], "eye_r": 0.055, "iris": "c98a30",
		"brow": "54382c", "nostril": [0.075, 0.52, 0.02], "nostril_r": 0.030,
		"mouth": [0.16, 0.36, -0.14], "mouth_len": 0.34, "teeth": 5,
		"beak": [], "beak_r": [], "beak_col": "8a7350"},
	"omni": {"eye": [0.09, 0.15, 0.04], "eye_r": 0.036, "iris": "d8a840",
		"brow": "47543a", "nostril": [0.035, 0.26, 0.0], "nostril_r": 0.015,
		"mouth": [0.07, 0.19, -0.06], "mouth_len": 0.22, "teeth": 4,
		"beak": [], "beak_r": [], "beak_col": "8a7350"},
}
static var _face_cache := {}
static var _face_mats := {}

## Rest-pose inverse head-bone rotations (rows), measured from the
## idle pose: bone local axes are pitched (Quaternius head bones
## point local +Y forward, +Z up-back), so desired body-space
## offsets (side, up, -forward) are rotated into bone space here.
## Features then sit correctly at rest and rotate with the head.
const FACE_ROT := {
	"para": [Vector3(0.8701, 0.4899, 0.0538), Vector3(0.0502, 0.0205, -0.9985), Vector3(-0.4903, 0.8715, -0.0068)],
	"trike": [Vector3(0.8563, 0.5033, -0.1164), Vector3(0.0497, -0.3045, -0.9512), Vector3(-0.5142, 0.8087, -0.2857)],
	"raptor": [Vector3(0.8761, 0.4776, -0.0665), Vector3(0.0459, -0.2197, -0.9745), Vector3(-0.4800, 0.8507, -0.2144)],
	"compy": [Vector3(-0.9984, -0.0051, 0.0556), Vector3(-0.0067, 0.9996, -0.0282), Vector3(-0.0554, -0.0286, -0.9981)],
	# Uploads: head bone local (side, forward, up) — render-verified.
	"carno": [Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)],
	"omni": [Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)],
}

static func _face_point(p: Vector3, species: String, basis: float) -> Vector3:
	var w := Vector3(p.x, p.z, -p.y) # (side, forward, up) -> body (x, up, -forward)
	var rows: Array = FACE_ROT[species]
	return Vector3(rows[0].dot(w), rows[1].dot(w), rows[2].dot(w)) / basis

static func _face_dir(d: Vector3, species: String) -> Vector3:
	var w := Vector3(d.x, d.z, -d.y)
	var rows: Array = FACE_ROT[species]
	return Vector3(rows[0].dot(w), rows[1].dot(w), rows[2].dot(w)).normalized()

static func _add_ellipsoid(a: Dictionary, centre: Vector3, radii: Vector3,
		col: Color, species: String, basis: float) -> void:
	var lon := 10
	var lat := 7
	var base: int = a["verts"].size()
	for j in lat + 1:
		var phi := -PI / 2.0 + PI * float(j) / float(lat)
		for i in lon + 1:
			var th := TAU * float(i) / float(lon)
			var dir := Vector3(cos(phi) * sin(th), cos(phi) * cos(th), sin(phi))
			# dir in (side, forward, up); radii match those axes.
			var local := centre + Vector3(dir.x * radii.x, dir.y * radii.y, dir.z * radii.z)
			a["verts"].append(_face_point(local, species, basis))
			a["normals"].append(_face_dir(Vector3(dir.x / maxf(radii.x, 0.001),
				dir.y / maxf(radii.y, 0.001), dir.z / maxf(radii.z, 0.001)), species))
			a["colors"].append(col)
	for j in lat:
		for i in lon:
			var r0 := base + j * (lon + 1) + i
			var r1 := r0 + lon + 1
			a["index"].append_array([r0, r1, r0 + 1, r0 + 1, r1, r1 + 1])

static func _add_cone(a: Dictionary, base_c: Vector3, tip: Vector3,
		radius: float, col: Color, species: String, basis: float) -> void:
	var axis := (tip - base_c).normalized()
	var side := axis.cross(Vector3(0, 1, 0))
	if side.length() < 0.1:
		side = axis.cross(Vector3(1, 0, 0))
	side = side.normalized()
	var up2 := side.cross(axis).normalized()
	var seg := 7
	var base: int = a["verts"].size()
	for i in seg + 1:
		var th := TAU * float(i) / float(seg)
		var off := (side * cos(th) + up2 * sin(th)) * radius
		a["verts"].append(_face_point(base_c + off, species, basis))
		a["normals"].append(_face_dir(off.normalized(), species))
		a["colors"].append(col)
	a["verts"].append(_face_point(tip, species, basis))
	a["normals"].append(_face_dir(axis, species))
	a["colors"].append(col)
	var tip_i: int = a["verts"].size() - 1
	for i in seg:
		a["index"].append_array([base + i, tip_i, base + i + 1])

static func _face_arrays() -> Dictionary:
	return {"verts": PackedVector3Array(), "normals": PackedVector3Array(),
		"colors": PackedColorArray(), "index": PackedInt32Array()}

static func _finish_face_mesh(a: Dictionary) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = a["verts"]
	arrays[Mesh.ARRAY_NORMAL] = a["normals"]
	arrays[Mesh.ARRAY_COLOR] = a["colors"]
	arrays[Mesh.ARRAY_INDEX] = a["index"]
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

static func _build_face(species: String) -> Dictionary:
	if _face_cache.has(species):
		return _face_cache[species]
	var cfg: Dictionary = FACE[species]
	var basis := float(SURFACE[species]["basis"])
	var glossy := _face_arrays()
	var matte := _face_arrays()
	var features := 0
	var eye: Array = cfg["eye"]
	var er := float(cfg["eye_r"])
	var iris := Color.html(String(cfg["iris"]))
	var brow := Color.html(String(cfg["brow"]))
	var dark := Color(0.08, 0.06, 0.05)
	for sx in [-1.0, 1.0]:
		var ec := Vector3(sx * float(eye[0]), float(eye[1]), float(eye[2]))
		# Socket shadow + brow ridge (matte), then iris/pupil/highlight.
		_add_ellipsoid(matte, ec + Vector3(-sx * er * 0.18, 0, 0),
			Vector3(er * 0.42, er * 1.28, er * 1.28), dark, species, basis)
		_add_ellipsoid(matte, ec + Vector3(sx * er * 0.10, er * 0.15, er * 0.88),
			Vector3(er * 0.55, er * 1.55, er * 0.42), brow, species, basis)
		_add_ellipsoid(glossy, ec, Vector3(er * 0.55, er, er), iris, species, basis)
		var slit := 0.38 if species in ["raptor", "carno", "omni"] else 0.58
		_add_ellipsoid(glossy, ec + Vector3(sx * er * 0.42, er * 0.08, 0),
			Vector3(er * 0.34, er * slit, er * 0.52), Color(0.02, 0.02, 0.02), species, basis)
		_add_ellipsoid(glossy, ec + Vector3(sx * er * 0.62, er * 0.38, er * 0.48),
			Vector3(er * 0.20, er * 0.22, er * 0.22), Color(1, 1, 1), species, basis)
		features += 5
		var nos: Array = cfg["nostril"]
		var nr := float(cfg["nostril_r"])
		_add_ellipsoid(matte, Vector3(sx * float(nos[0]), float(nos[1]), float(nos[2])),
			Vector3(nr * 0.7, nr * 1.25, nr * 0.8), dark, species, basis)
		features += 1
		var mo: Array = cfg["mouth"]
		var mlen := float(cfg["mouth_len"])
		_add_ellipsoid(matte, Vector3(sx * float(mo[0]), float(mo[1]), float(mo[2])),
			Vector3(0.011, mlen * 0.5, 0.013), dark, species, basis)
		features += 1
		var teeth := int(cfg["teeth"])
		for ti in teeth:
			var tf := float(ti) / maxf(float(teeth - 1), 1.0)
			var tc := Vector3(sx * float(mo[0]),
				float(mo[1]) + mlen * (0.34 - tf * 0.68), float(mo[2]) - 0.008)
			_add_cone(glossy, tc, tc + Vector3(0, -0.006, -er * 0.42),
				er * 0.13, Color.html("d8cfb4"), species, basis)
			features += 1
	if not (cfg["beak"] as Array).is_empty():
		var bk: Array = cfg["beak"]
		var br: Array = cfg["beak_r"]
		_add_ellipsoid(matte, Vector3(float(bk[0]), float(bk[1]), float(bk[2])),
			Vector3(float(br[0]), float(br[1]), float(br[2])),
			Color.html(String(cfg["beak_col"])), species, basis)
		features += 1
	var out := {"glossy": _finish_face_mesh(glossy),
		"matte": _finish_face_mesh(matte), "features": features}
	_face_cache[species] = out
	return out

static func _attach_face(skeleton: Skeleton3D, species: String) -> Dictionary:
	if skeleton == null or not FACE.has(species):
		return {"meshes": 0, "features": 0, "bone": ""}
	if _face_mats.is_empty():
		var g := StandardMaterial3D.new()
		g.vertex_color_use_as_albedo = true
		g.roughness = 0.16
		g.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.roughness = 0.82
		m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON # v0.9.0 banded like skin
		_face_mats = {"glossy": g, "matte": m}
	var built := _build_face(species)
	var attach := BoneAttachment3D.new()
	attach.bone_name = "Head"
	skeleton.add_child(attach)
	var count := 0
	for kind in ["matte", "glossy"]:
		var mi := MeshInstance3D.new()
		mi.mesh = built[kind]
		mi.material_override = _face_mats[kind]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		attach.add_child(mi)
		count += 1
	return {"meshes": count, "features": int(built["features"]), "bone": "Head"}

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
