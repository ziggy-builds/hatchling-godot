extends Node3D
## HATCHLING — Godot 3D (v0.9.0).
## v0.9.0 (Cat pick "Build direction A" from GitHub research):
## 2.5D vivid-clean pass — toon banding merged into the dino hide
## shader + terrain shader (FlexibleToonShaderGD light() pattern,
## MIT) and DIFFUSE_TOON on environment MultiMesh materials;
## vivid grade (saturation/contrast up, ambient down so bands
## read, richer grass/sky palette); original stylized sky shader
## (gradient + sun disc/glow + procedural fbm clouds + stars,
## GDQuest stylized-sky pattern, MIT code / no CC-BY-NC-SA assets)
## driven by the day/night keyframes. debug_grade_checks extended.
## v0.8.0 (Cat uploads: "Use these files to enhance the game"):
## Carnotaurus + Omniraptor from his Dino Survival scaffold
## (generate_theropod.py bpy generator + rigged GLBs, Idle only;
## Walk/Run/Attack/Death/Jump authored in Blender). Both playable
## + wild (34 total): Carno horned sprint predator (headbutt dash,
## tail sweep), Omniraptor omnivore (ferns AND meat, sickle slash,
## dash leap). Trike herd defence + prey flight treat carno as a
## predator alongside raptor; raptors hunt omni.
## v0.7.8 (Cat screenshot: "You can't see any facial details"):
## faces for all 4 species — glossy eyes (iris/pupil/highlight),
## socket+brow, nostrils, mouth line, beak, raptor/compy teeth —
## one combined vertex-coloured mesh per finish on the Head bone
## (dino_model.gd FACE); horn/crest gradient shader pattern,
## frill detail reduction (no crackle), jaw shading.
## v0.7.7 (Cat screenshots v0.7.6: "Still looks weird" — shield
## plates read as cobblestone): realistic hide overhaul. Blender
## pebbly-tubercle textures (build_hide.py, fine/coarse 512px),
## desaturated species palettes, pigment-only patterns, blood
## trail drops are small deep-red alpha splats (no disc silhouette).
## v0.7.5 (Cat, lead surfacing artist: Blender + GitHub skin upgrade):
## dinosaur surfacing — Blender-generated reptile scale textures
## (assets/textures/scales_*, 256px) applied triplanar in body space
## (GLBs have no UVs; rigs/clips untouched), species palettes +
## patterns (Para flank stripes/crest, Trike frill rings, Raptor
## dorsal stripe/tail bands, Compy spots), countershading, derivative
## bump, metallic sheen removed. debug_surfacing_checks.
## v0.7.4 (Cat picked "Blender trees/rocks full set"): ALL 300
## valley trees are Blender GLB variants (7: broadleaf/emergent/
## buttress/conifer/palm/snag/sapling, habitat-distributed —
## palms near water, conifers foothills), 90 rocks (5 variants),
## 200 edible ferns (2 bright variants, readable as food) +
## wild-fern/bush decor; grass tufts stay procedural for perf.
## Colliders/grounding/culling preserved. debug_blender_checks.
## v0.7.3 (Cat: install Blender + test pipeline): Blender 4.5.2 LTS
## headless toolchain (~/workspace/blender/, script
## scripts/build_assets.py there). Original low-poly assets built in
## Blender Python, exported GLB: 3 jungle tree variants
## (assets/blender/tree_*.glb, vertex colours) instanced as 90 of
## the 300 valley trees (mixed with procedural), plus a rigged
## test critter (armature + Idle/Walk clips) proving the
## rigging/animation path. debug_blender_checks.
## v0.7.2 (Cat: blood system + rest, GitHub-informed): per-attack
## bleed chance (species.gd BLEED), raptor bonus chance/dps, stacking
## severity tiers, blood trail drops + scent tracking, REST button
## (lie down: staunch bleed, heal, stamina; vulnerable, slow rise,
## damage interrupts). GitHub status-effect/blood addons evaluated
## (CREDITS.md); patterns implemented originally. Jurassic-valley rebuild of the 2D M1 slice.
## v0.7.1 (Cat: left joystick side sometimes worked the camera):
## decisive touch zones — left 45% joystick-only full height (second
## left finger ignored, never orbit), right 55% orbit-only, buttons/
## HUD first, stale touch-index re-press replaces old role; mouse
## legacy zones kept. debug_touch_zone_checks.
## v0.7.0 (Cat: "Use Github to optimize and polish everything we have
## so far"): no new features — collider spatial grid, shadow/MSAA caps,
## MultiMesh visibility ranges, far-AI tick staggering, fern-regrow
## staggering, HUD bar smoothing, stuck-dino recovery. GitHub perf/
## polish tools evaluated (CREDITS.md); patterns implemented originally.
## v0.6.2 (Cat: raptor pounce attaches to larger dino's side until
## jump off / bucked off / stamina out; latching drains stamina;
## + "Use github"): flank-latch state machine for player+wild raptors,
## host buck/shake-off, DoT ticks. GitHub grapple/state-machine tools
## evaluated (CREDITS.md); attachment pattern implemented originally.
## v0.6.1 (Cat: "Increase raptors speed a Triceratops shouldn't be
## able to out ran them. Have the Triceratops go into defense or
## hostile mode when predators are close not run away" + "Use
## github for tools"): raptor cruise/sprint up (species.gd), burst
## stamina drain up so speed is finite; trike herd defence —
## face the predator, defensive front (adults outer), advance/
## gore/stomp, short leashed chase, flee ONLY if HP < 25% or
## overwhelmed (>=4 predators within 35m and outnumbered).
## GitHub steering/boids/behaviour-tree tools evaluated (see
## CREDITS.md); formation/arrive steering implemented originally.
## v0.5.2 (Cat, second ask: "Increase the button sizes"): decisively
## bigger touch cluster — BITE ~124px, unique attacks ~96px,
## SPRINT/EAT ~88px, joystick base ~160px on Cat's phone; cluster
## geometry reworked for 915x412 / 844x390 / 915x360 / 412x915 with
## >=12px edge gaps, no HUD collisions (debug_layout_checks).
## v0.5.1 (Cat: "Each dinosaur needs the default bite and then 2 attacks
## unique to their species with dedicated buttons"): 3-attack kits from
## species.gd — Para Bite/Kick/Charge, Trike Bite/Gore/Stomp, Compy
## Bite/Pounce/Screech, Raptor Bite/Pounce/Slash — dedicated buttons,
## stamina+cooldown gated, effects (knockback/slow/stun/bleed/latch/
## startle/knockdown), dash/leap motion, wild AI uses its kit too.
## v0.5.0 (Cat: "Add a dinosaur selection screen making all 4 species
## playable"): Para/Trike/Compy/Raptor all playable from a selection
## screen, fully data-driven from species.gd — diet (ferns vs meat
## carcasses), attack, senses, herd/flock/pack behaviour and ecosystem
## relations all follow the chosen species. Para/Trike/Raptor: Quaternius CC0 rigged
## models (see CREDITS.md); compy Polyfork CC BY; factory fallback.

const DinoFactory := preload("res://scripts/dino_factory.gd")
const DinoModel := preload("res://scripts/dino_model.gd")
const Species := preload("res://scripts/species.gd") # v0.3.2 stat table
const Overlay := preload("res://scripts/overlay3d.gd") # v0.3.4 responsive layout
const BLOOD_SPLAT := preload("res://assets/textures/blood_splat.png") # v0.7.7

const WORLD_R := 195.0
const LAKE_C := Vector3(-18, 0, -105)
const LAKE_R := 52.0
const WATER_Y := 0.15
const STAGES := ["Hatchling", "Juvenile", "Adult", "Elder"]
const STAGE_SCALE := [0.55, 0.80, 1.05, 1.25]
const GROWTH_PER_STAGE := 100.0

var rng := RandomNumberGenerator.new()
var started := false
var day := 1
var day_t := 0.32 # 0=midnight .. 0.5=noon
var toast := ""
var toast_t := 0.0
var herd_toast_cd := 0.0 # v0.6.1 trike defence cue rate-limit
var prompt := ""

# Player state (v0.5.0: species chosen on the selection screen;
# selected_species is the title-screen pick, player_species is live)
var selected_species := "para"
var player_species := "para"
var player_pos := Vector3(24, 0, 30)
var player_yaw := 2.6
var player_parts: Dictionary = {}
var player_model_cache: Dictionary = {} # species -> parts, prebuilt; select toggles visibility (freeing GLBs at runtime trips dummy-renderer material errors headless)
var player_phase := 0.0
var player_speed_now := 0.0
var player_vel := Vector3.ZERO # v0.2.4: real velocity w/ accel curves
var player_y_smooth := 0.0
var sprint_amt := 0.0 # 0..1 ramped sprint factor
var sprint_lockout := false
var player_lean := 0.0 # roll into turns, fed to gait anim
var player_pitch := 0.0 # pitch into accel/decel
var hp := 70.0 # hatchling: para hp 100 * STAGE_HP_MULT[0]
var hunger := 82.0
var thirst := 82.0
var stamina := 120.0 # para stamina_pool
var sense_warning := "" # species senses: threat heard / prey smelled
var growth := 0.0 # 0..300 across stages
var graze_amt := 0.0
var dead_t := 0.0
var bite_cd := 0.0 # legacy alias of attack_cds[0], kept for debug/state
var attack_cds := [0.0, 0.0, 0.0] # v0.5.1 per-attack cooldowns
var attack_t := 0.0 # attack-clip override timer while attacking
var attack_clip := "attack" # clip for current override (attack/jump)
var attack_lock_t := 0.0 # global 0.5s between any two attacks (no burst rotation)
var attack_motion_t := 0.0 # dash/leap/stomp-pulse timer
var attack_motion_kind := "" # dash/leap/stomp/screech visual motion
var player_stun_t := 0.0 # pinned/knocked down: input ignored
var player_slow_t := 0.0
var player_slow_mult := 1.0
var player_bleed_t := 0.0
var player_bleed_dps := 0.0
var player_bleed_stacks := 0 # v0.7.2 severity tiers 1..3
var player_resting := false # v0.7.2 rest: staunch + heal, vulnerable
var rest_t := 0.0
var rise_t := 0.0 # slow rise from rest before control returns
var blood_drops: Array = [] # pooled trail {pos,t,node}
var blood_pool: Array = []
var blood_acc := 0.0
var latch_target: Dictionary = {} # host wild dino (compy ride / raptor flank latch)
var latch_t := 0.0 # compy timed latch remaining (raptor latch is stamina-gated)
var latch_active := false # v0.6.2 player attached to latch_target's flank
var latch_kind := "" # "compy" timed ride / "raptor" stamina latch
var latch_side := 1.0 # +1 right flank, -1 left flank of host
var latch_age := 0.0
var latch_buck_t := 0.0 # host buck attempt timer
var latch_dot_t := 0.0 # bite DoT tick timer
var player_latched_by: Dictionary = {} # wild raptor latched onto the player
var shake_meter := 0.0 # host-player shake-off progress (mash sprint/attacks)
var last_sound_hook := "" # v0.5.1 sound-ready hook (no audio yet)
# v0.6.0 combat feel: hitstop, shake, damage direction, input buffer,
# pooled impact puffs. All cheap, capped, phone-safe.
var hitstop_t := 0.0
var shake_amt := 0.0
var dmg_dir_t := 0.0 # damage-direction indicator timer
var dmg_dir_angle := 0.0 # screen-relative angle to the attacker
var buffered_slot := -1 # attack pressed during recovery, fires when ready
var buffered_t := 0.0
var puffs: Array = [] # pooled {node,t,life,vel} impact puffs
var combat_hits := 0 # debug counters
var combat_heavy_hits := 0
var _key_prev := {} # edge-triggered attack keys
signal attack_sound(hook: String, pos: Vector3)
var eat_cd := 0.0 # EAT/DRINK repeat gate (hold-repeat + key polling)

# Camera
var cam: Camera3D
var cam_yaw := 2.6
var cam_pitch := 0.30 # v0.5.5: lower default — just over head height
var cam_dist := 3.0
var cam_yaw_target := 2.6 # v0.2.4: orbit targets + exp damping = inertia feel
var cam_pitch_target := 0.30
var cam_focus_smooth := Vector3.ZERO
var cam_focus_init := false
# v0.3.5 look sensitivity (Cat: orbit "super sensitive" while walking).
# Base halved: 0.0052 -> 0.0025 rad/px horizontal, 0.004 -> 0.0019
# vertical (slightly calmer than horizontal). look_sens is Cat's own
# multiplier (LOOK -/+ on title + HUD), persisted in user://settings.cfg.
const LOOK_BASE_X := 0.0025
const LOOK_BASE_Y := 0.0019
const LOOK_SENS_MIN := 0.4
const LOOK_SENS_MAX := 2.0
var look_sens := 1.0

# World
var sun: DirectionalLight3D
var env: WorldEnvironment
var sky_mat: ShaderMaterial # v0.9.0 stylized sky shader
var sky_top_col := Color(0.10, 0.38, 0.85)
var sky_horizon_col := Color(0.62, 0.80, 0.92)
var ferns: Array = [] # {pos:Vector3, amount:float, idx:int}
var fern_mms: Array = [] # v0.7.4 two edible-fern variant MultiMeshes
var wild: Array = [] # dino dicts
var meats: Array = [] # carcasses {pos, amount, species, node, t} (v0.5.0 raptor diet)
var wild_model_pool: Dictionary = {} # species -> hidden parts, reused on rebalance
var meat_pool: Array = [] # hidden carcass nodes, reused
var overlay: Control
var water_mat: ShaderMaterial # v0.4.1 depth-faded shoreline water
var water_mi: MeshInstance3D # lake mesh, for shore verification
var tree_debug: Array = [] # {x,z,bottom} trunk bases, for grounding checks
# v0.7.3/v0.7.4 Blender assets (original, built headless in Blender
# 4.5.2 Python, exported GLB; see ~/workspace/blender/README-SETUP.md)
const BLENDER_TREES := [
	preload("res://assets/blender/tree_broadleaf.glb"),
	preload("res://assets/blender/tree_emergent.glb"),
	preload("res://assets/blender/tree_buttress.glb"),
	preload("res://assets/blender/tree_conifer.glb"),
	preload("res://assets/blender/tree_palm.glb"),
	preload("res://assets/blender/tree_snag.glb"),
	preload("res://assets/blender/tree_sapling.glb"),
]
const BLENDER_ROCKS := [
	preload("res://assets/blender/rock_boulder.glb"),
	preload("res://assets/blender/rock_cluster.glb"),
	preload("res://assets/blender/rock_slab.glb"),
	preload("res://assets/blender/rock_spire.glb"),
	preload("res://assets/blender/rock_mossy.glb"),
]
const BLENDER_FERNS := [ # edible a/b (bright), wild (dark decor)
	preload("res://assets/blender/fern_edible_a.glb"),
	preload("res://assets/blender/fern_edible_b.glb"),
	preload("res://assets/blender/fern_wild.glb"),
]
const BLENDER_BUSH := preload("res://assets/blender/bush.glb")
const BLENDER_CRITTER := preload("res://assets/blender/test_critter.glb")
var blender_tree_counts: Array = [0, 0, 0, 0, 0, 0, 0]
var blender_rock_counts: Array = [0, 0, 0, 0, 0]
var wild_fern_count := 0
var bush_count := 0
var rock_debug: Array = [] # {x,z,bottom} for grounding checks
var palm_water_d: Array = [] # palm distance to shore/river (habitat check)
var conifer_radii: Array = []
var jungle_radii: Array = []
var _blender_keepalive: Array = [] # GLB instances kept alive (mesh source)
var colliders: Array = [] # {x,z,r} trunk/rock circles for slide collision
var collider_grid: Dictionary = {} # v0.7.0 spatial hash: Vector2i cell -> Array
const COLLIDER_CELL := 16.0
var fern_regrow_acc := 0.0 # v0.7.0 staggered fern regrowth
var terrain_mi: MeshInstance3D
var time_alive := 0.0

## Player species row from the stat table (v0.5.0: chosen species).
func P() -> Dictionary:
	return Species.get_species(player_species)

func is_carnivore() -> bool:
	return String(P()["diet"]) == "Carnivore"

## Player model scale: growth stage x species body size (compy stays tiny).
func player_scale() -> float:
	return STAGE_SCALE[stage_idx()] * float(P()["player_scale"])

func hp_max() -> float:
	return float(P()["hp"]) * float(Species.STAGE_HP_MULT[stage_idx()])

func hunger_cap() -> float:
	return float(P()["hunger_cap"])

func thirst_cap() -> float:
	return float(P()["thirst_cap"])

func stamina_pool() -> float:
	return float(P()["stamina_pool"])

func stage_idx() -> int:
	return clampi(int(growth / GROWTH_PER_STAGE), 0, 3)

func stage_name() -> String:
	return STAGES[stage_idx()]

func growth_frac() -> float:
	if stage_idx() >= 3:
		return 1.0
	return fmod(growth, GROWTH_PER_STAGE) / GROWTH_PER_STAGE

## Frame-rate-independent exponential damping factor.
static func damp_k(rate: float, delta: float) -> float:
	return 1.0 - exp(-rate * delta)

## Joystick shaping: deadzone + fine-control curve. Raw magnitude 0..1 ->
## speed fraction. v0.3.3 responsiveness: deadzone 0.14 -> 0.08 and a
## quicker low end (quarter tilt 0.10 -> ~0.13) so small thumb moves
## register at once; half tilt stays ~0.34, rim 1.0 (v0.2.4 feel kept).
static func shape_input_mag(m: float) -> float:
	if m < 0.08:
		return 0.0
	var t := clampf((m - 0.08) / 0.92, 0.0, 1.0)
	return 0.68 * t + 0.32 * t * t * t

func clock_text() -> String:
	var mins := int(day_t * 24.0 * 60.0) % (24 * 60)
	return "%02d:%02d" % [floori(mins / 60.0), mins % 60]

## v0.4.0 terrain (GitHub-tool evaluation in README/CREDITS): richer
## analytic landforms. height_at() stays the single source of truth —
## mesh, placement, camera and AI all sample it, so rendered ground and
## gameplay ground cannot drift apart. Deterministic value-noise fbm +
## ridged foothills + terracing, profiled lake/beach, leveed river.
static func _hash2(ix: int, iz: int) -> float:
	var v := sin(float(ix) * 127.1 + float(iz) * 311.7) * 43758.5453
	return v - floor(v)

static func _vnoise(x: float, z: float) -> float:
	var ix := int(floor(x))
	var iz := int(floor(z))
	var fx := x - float(ix)
	var fz := z - float(iz)
	var ux := fx * fx * (3.0 - 2.0 * fx)
	var uz := fz * fz * (3.0 - 2.0 * fz)
	var a := _hash2(ix, iz)
	var b := _hash2(ix + 1, iz)
	var c := _hash2(ix, iz + 1)
	var d := _hash2(ix + 1, iz + 1)
	return (a + (b - a) * ux + (c - a) * uz + (a - b - c + d) * ux * uz) * 2.0 - 1.0

static func _fbm(x: float, z: float) -> float:
	return _vnoise(x, z) * 0.55 + _vnoise(x * 2.13 + 5.2, z * 2.13 + 1.3) * 0.30 \
		+ _vnoise(x * 4.41 + 9.1, z * 4.41 + 7.7) * 0.15

static func _smooth(a: float, b: float, x: float) -> float:
	var t := clampf((x - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

func height_at(x: float, z: float) -> float:
	var d := Vector2(x, z).length()
	# Rolling valley floor: two fbm scales (broad swells + detail)
	var h := 1.15 + _fbm(x * 0.012, z * 0.012) * 2.0 + _fbm(x * 0.045 + 3.0, z * 0.045) * 0.55
	# Ridged foothills growing toward the rim, lightly terraced
	var ridge_n := 1.0 - absf(_vnoise(x * 0.008 + 11.0, z * 0.008 + 4.0))
	var rim := _smooth(95.0, 185.0, d)
	h += ridge_n * ridge_n * rim * 7.0
	var terraced: float = floorf(h / 1.6) * 1.6 + 0.8
	h = lerpf(h, terraced, rim * 0.28)
	# Spawn clearing: gentle flat so the hatchling starts safe
	var sd := Vector2(x - 24.0, z - 30.0).length()
	h = lerpf(1.35, h, _smooth(6.0, 26.0, sd))
	# Lake: profiled basin — deep centre, beach shelf crossing the
	# waterline (WATER_Y) at ~63m from centre, grass bank by ~82m
	var ld := Vector2(x - LAKE_C.x, z - LAKE_C.z).length()
	if ld < 95.0:
		var prof: float
		if ld < 38.0: prof = lerpf(-3.6, -3.2, ld / 38.0)
		elif ld < 50.0: prof = lerpf(-3.2, -1.6, (ld - 38.0) / 12.0)
		elif ld < 58.0: prof = lerpf(-1.6, -0.35, (ld - 50.0) / 8.0)
		elif ld < 63.0: prof = lerpf(-0.35, 0.18, (ld - 58.0) / 5.0)
		elif ld < 70.0: prof = lerpf(0.18, 0.55, (ld - 63.0) / 7.0)
		elif ld < 82.0: prof = lerpf(0.55, 1.0, (ld - 70.0) / 12.0)
		else: prof = lerpf(1.0, 1.3, (ld - 82.0) / 13.0)
		h = lerpf(h, prof, _smooth(95.0, 75.0, ld))
	# River channel south-east from the lake, with raised levee banks
	var river_d := absf((x - 6.0) * 0.83 - (z + 40.0) * 0.55)
	if z > -70.0 and z < 150.0:
		h = lerpf(h, -0.9, _smooth(10.0, 2.5, river_d) * 0.9)
		var levee := exp(-pow(river_d - 9.5, 2.0) / 8.0) * 0.55
		h += levee * _smooth(-70.0, -45.0, z) * _smooth(150.0, 120.0, z)
	# Valley walls rising to the mountain ring
	if d > 175.0:
		var t := (d - 175.0) / 90.0
		h += t * t * 46.0
	return h

func _ready() -> void:
	rng.seed = 20261219
	_load_settings()
	_build_environment()
	_build_terrain()
	_build_water()
	_build_vegetation()
	_build_mountains()
	_spawn_player()
	_spawn_wild()
	cam = Camera3D.new()
	cam.fov = 62.0
	cam.near = 0.05 # v0.5.5: tail-tip camera must not clip the tail
	cam.far = 900.0
	add_child(cam)
	var layer := CanvasLayer.new()
	add_child(layer)
	overlay = load("res://scripts/overlay3d.gd").new()
	overlay.game = self
	layer.add_child(overlay)
	_update_sun()
	_update_camera(0.0)

## Title-screen pick (v0.5.0): swap the preview model standing in the
## valley behind the cards, remember the choice across sessions.
func select_species(id: String) -> void:
	if started or not Species.TABLE.has(id):
		return
	selected_species = id
	_set_player_species(id)
	_place_title_preview()
	var cfg := ConfigFile.new()
	cfg.load("user://settings.cfg")
	cfg.set_value("player", "species", id)
	cfg.save("user://settings.cfg")

func _place_title_preview() -> void:
	player_pos = Vector3(0, 0, -30)
	player_pos.y = height_at(player_pos.x, player_pos.z)
	player_y_smooth = player_pos.y
	player_yaw = 2.6
	_place(player_parts, player_pos, player_yaw, player_scale())

func start_game() -> void:
	_set_player_species(selected_species)
	_rebalance_wild()
	_reset_player()
	started = true
	if is_carnivore():
		_show_toast("Day 1 — hunt compys, eat meat to grow")
	else:
		_show_toast("Day 1 — eat ferns to grow")

## Debug/verification: start (or restart) as a species immediately.
func debug_start_as(id: String) -> Dictionary:
	selected_species = id
	started = false
	start_game()
	return debug_state()

func _reset_player() -> void:
	growth = 0.0
	hp = hp_max()
	hunger = hunger_cap() * 0.82
	thirst = thirst_cap() * 0.82
	stamina = stamina_pool()
	dead_t = 0.0
	bite_cd = 0.0
	attack_cds = [0.0, 0.0, 0.0]
	attack_lock_t = 0.0
	attack_t = 0.0
	eat_cd = 0.0
	player_stun_t = 0.0
	player_slow_t = 0.0
	player_bleed_t = 0.0
	player_bleed_dps = 0.0
	player_bleed_stacks = 0
	player_resting = false
	rest_t = 0.0
	rise_t = 0.0
	latch_target = {}
	latch_t = 0.0
	latch_active = false
	latch_kind = ""
	player_latched_by = {}
	shake_meter = 0.0
	player_pos = Vector3(24, 0, 30)
	player_pos.y = height_at(player_pos.x, player_pos.z)
	player_y_smooth = player_pos.y
	player_vel = Vector3.ZERO
	sprint_amt = 0.0
	cam_focus_init = false
	_place(player_parts, player_pos, player_yaw, player_scale())
	_update_camera(0.0)

func _show_toast(s: String) -> void:
	toast = s
	toast_t = 3.2

# ---------------------------------------------------------------- environment
## v0.9.0 stylized sky (see _build_environment). Compatibility-safe:
## no half-res pass, no textures — value-noise fbm clouds projected
## on a plane, hash stars, sun from LIGHT0_DIRECTION so the disc
## tracks the DirectionalLight through dawn/noon/dusk for free.
const SKY_SHADER := """
shader_type sky;
uniform vec4 top_color : source_color = vec4(0.10, 0.38, 0.85, 1.0);
uniform vec4 horizon_color : source_color = vec4(0.62, 0.80, 0.92, 1.0);
uniform vec4 ground_color : source_color = vec4(0.16, 0.24, 0.14, 1.0);
uniform vec4 sun_color : source_color = vec4(1.0, 0.95, 0.82, 1.0);
uniform vec4 cloud_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 cloud_shadow : source_color = vec4(0.62, 0.70, 0.84, 1.0);
uniform float cloud_amount = 0.45;
uniform float stars_amount = 0.0;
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
float fbm(vec2 p) {
	return vnoise(p) * 0.50 + vnoise(p * 2.13) * 0.28
		+ vnoise(p * 4.41) * 0.15 + vnoise(p * 8.7) * 0.07;
}
void sky() {
	vec3 dir = EYEDIR;
	float h = dir.y;
	// Vivid gradient: saturated top, pale horizon band.
	vec3 col = mix(horizon_color.rgb, top_color.rgb,
		pow(clamp(h, 0.0, 1.0), 0.55));
	col = mix(col, ground_color.rgb, smoothstep(0.02, -0.18, h));
	// Sun disc + warm glow (LIGHT0 = the game sun).
	float sun_d = dot(dir, LIGHT0_DIRECTION);
	float disc = smoothstep(0.9993, 0.9997, sun_d);
	float glow = pow(clamp(sun_d, 0.0, 1.0), 90.0) * 0.55
		+ pow(clamp(sun_d, 0.0, 1.0), 8.0) * 0.16;
	col += sun_color.rgb * glow;
	// Stylized clouds: fbm on a projected plane, flat-bottomed
	// threshold, shadow sample offset toward the sun azimuth.
	if (h > 0.015) {
		vec2 cp = dir.xz / (h + 0.18) * 1.35 + vec2(TIME * 0.006, TIME * 0.002);
		float shape = fbm(cp);
		float cover = smoothstep(1.0 - cloud_amount - 0.16,
			1.0 - cloud_amount + 0.10, shape);
		float shade = fbm(cp + LIGHT0_DIRECTION.xz * 0.35);
		vec3 cloud = mix(cloud_shadow.rgb, cloud_color.rgb,
			clamp(0.35 + (shape - shade) * 2.2, 0.0, 1.0));
		cloud += sun_color.rgb * glow * 0.35; // dusk-lit cloud edges
		float horizon_fade = smoothstep(0.015, 0.16, h);
		col = mix(col, cloud, cover * horizon_fade * 0.92);
	}
	col += sun_color.rgb * disc * 1.6;
	// Night stars: hashed cells on the dome, above horizon only.
	if (stars_amount > 0.01 && h > 0.03) {
		vec3 sp = dir * 160.0;
		vec3 cell = floor(sp);
		float star = step(0.9985, hash12(cell.xy + cell.z * 17.0));
		float tw = 0.7 + 0.3 * sin(TIME * 2.0 + hash12(cell.xz) * 40.0);
		col += vec3(0.9, 0.95, 1.0) * star * tw * stars_amount
			* smoothstep(0.03, 0.25, h);
	}
	COLOR = col;
}
"""

func _build_environment() -> void:
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	# v0.7.0: 260m shadow camera wasted texels on the mountain ring;
	# 150m covers gameplay, 2 splits keep near shadows crisp on phone.
	sun.directional_shadow_max_distance = 150.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.shadow_bias = 0.06
	sun.light_energy = 1.25
	add_child(sun)
	# v0.9.0 stylized sky shader replaces ProceduralSkyMaterial:
	# vivid gradient, crisp sun disc + glow from LIGHT0, procedural
	# fbm clouds with sun-side shading, night stars. Original shader
	# following the GDQuest stylized-sky pattern (MIT code; their
	# art assets are CC-BY-NC-SA and are NOT used — clouds/stars are
	# procedural here). _update_sun drives the colour uniforms from
	# the same day/night keyframes as before.
	var sky_shader := Shader.new()
	sky_shader.code = SKY_SHADER
	sky_mat = ShaderMaterial.new()
	sky_mat.shader = sky_shader
	var sky := Sky.new()
	sky.sky_material = sky_mat
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 0.60 # v0.9.0 lower than 0.62: bands need contrast, dino shade side not black
	e.fog_enabled = true
	e.fog_light_color = Color(0.55, 0.68, 0.76)
	e.fog_density = 0.00055
	e.fog_sky_affect = 0.12 # v0.9.0: fog must not flatten stylized sky/clouds
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.adjustment_enabled = true
	# v0.3.7: brightness 0.94->1.0, contrast 1.12->1.05, saturation
	# 1.32->1.16 — the old grade crushed greens to near-black and pushed
	# sky/water into teal/cyan. Still saturated enough to read lush.
	# v0.9.0 vivid grade: saturation/contrast up from v0.3.7's
	# backed-off values — safe now because ambient is lower, sky
	# palette is cleaner blue (not teal) and toon banding holds
	# form. Judged on render lineup; phone verdict is Cat's.
	e.adjustment_brightness = 1.02
	e.adjustment_contrast = 1.08
	e.adjustment_saturation = 1.22 # iter1: 1.28 neon grass
	e.glow_enabled = false
	env = WorldEnvironment.new()
	env.environment = e
	add_child(env)

## v0.4.0: 4-layer splat terrain. Vertex COLOR carries layer weights
## (R grass, G dirt/path, B rock, A sand) computed from height+slope+
## path distance; the shader blends procedural layer colours with
## triplanar detail-texture grain so cliffs don't stretch. Approach
## follows the pure-GDScript splat-shader pattern of MIT terrain
## addons (see CREDITS.md); shader written for this project.
const TERRAIN_SHADER := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D detail_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform float water_y = 0.15;
varying vec3 wpos;
varying vec3 wnormal;
varying vec4 weights;
float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash12(i), hash12(i + vec2(1, 0)), u.x),
		mix(hash12(i + vec2(0, 1)), hash12(i + vec2(1, 1)), u.x), u.y);
}
float fbm(vec2 p) {
	return vnoise(p) * 0.55 + vnoise(p * 2.17) * 0.30 + vnoise(p * 4.53) * 0.15;
}
void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnormal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	weights = COLOR;
}
void fragment() {
	vec4 w = weights / max(dot(weights, vec4(1.0)), 0.0001);
	vec2 p = wpos.xz;
	float patch = fbm(p * 0.045);
	float fine = fbm(p * 0.55);
	vec3 grass = mix(vec3(0.05, 0.25, 0.05), vec3(0.13, 0.43, 0.09), patch); // v0.9.0 vivid (iter2: iter1 too dark)
	grass = mix(grass, vec3(0.04, 0.22, 0.06), smoothstep(0.62, 0.85, fbm(p * 0.02 + 7.0)) * 0.6);
	grass *= 0.88 + fine * 0.24;
	vec3 dirt = mix(vec3(0.30, 0.22, 0.13), vec3(0.42, 0.32, 0.19), fine);
	float strata = 0.5 + 0.5 * sin(wpos.y * 2.6 + fbm(p * 0.3) * 3.0);
	vec3 rock = mix(vec3(0.22, 0.23, 0.25), vec3(0.42, 0.43, 0.44), strata * 0.6 + fine * 0.4); // v0.9.0 blue-grey, not mud
	// v0.4.1 shoreline grading: dry sand above, a darker wet band
	// hugging the waterline, olive-brown lakebed below. Height-driven
	// so lake and river banks grade identically with no hard edge.
	vec3 dry_sand = mix(vec3(0.47, 0.41, 0.27), vec3(0.57, 0.50, 0.34), fine);
	vec3 wet_sand = mix(vec3(0.24, 0.21, 0.14), vec3(0.31, 0.27, 0.18), fine);
	float wet = 1.0 - smoothstep(water_y + 0.03, water_y + 0.38, wpos.y); // v0.4.2 narrower mud band
	vec3 sand = mix(dry_sand, wet_sand, wet);
	float bed = 1.0 - smoothstep(water_y - 1.1, water_y - 0.05, wpos.y);
	sand = mix(sand, vec3(0.24, 0.27, 0.16), bed * 0.55);
	vec3 col = grass * w.r + dirt * w.g + rock * w.b + sand * w.a;
	// Triplanar detail grain: cliff faces sample side planes, no stretch
	vec3 blend = pow(abs(wnormal), vec3(4.0));
	blend /= max(blend.x + blend.y + blend.z, 0.0001);
	float grain = texture(detail_tex, wpos.zy / 14.0).g * blend.x
		+ texture(detail_tex, wpos.xz / 14.0).g * blend.y
		+ texture(detail_tex, wpos.xy / 14.0).g * blend.z;
	col *= 0.82 + grain * 0.36;
	ALBEDO = col;
	// Wet sand sheens a little; everything else stays matte.
	ROUGHNESS = mix(0.96, 0.52, w.a * wet);
	SPECULAR = mix(0.25, 0.55, w.a * wet);
}
// v0.9.0 toon banding, gentler than skin (4 cuts, higher floor):
// ground form stays readable, hills shade in clean steps.
void light() {
	float atten = ATTENUATION;
	float x = clamp(dot(NORMAL, LIGHT) * 0.5 + 0.60, 0.0, 1.0);
	float cuts = 4.0;
	float s = x * cuts;
	float band = (floor(s) + smoothstep(0.30, 0.70, fract(s))) / cuts;
	band = mix(0.24, 1.0, clamp(band, 0.0, 1.0));
	band *= mix(0.38, 1.0, atten);
	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * band / PI;
	vec3 h = normalize(LIGHT + VIEW);
	float spec = step(0.90, pow(max(dot(NORMAL, h), 0.0), 36.0)) * atten;
	SPECULAR_LIGHT += spec * (1.0 - ROUGHNESS) * 0.35 * LIGHT_COLOR / PI;
}
"""

func _build_terrain() -> void:
	var size := 560.0
	var n := 240 # 2.33m cells, 115,200 tris, one draw call
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	for j in n + 1:
		for i in n + 1:
			var x := -size / 2.0 + size * float(i) / float(n)
			var z := -size / 2.0 + size * float(j) / float(n)
			var h := height_at(x, z)
			verts.append(Vector3(x, h, z))
			var e := 1.6
			var nx := height_at(x - e, z) - height_at(x + e, z)
			var nz := height_at(x, z - e) - height_at(x, z + e)
			var nrm := Vector3(nx, 2.0 * e, nz).normalized()
			normals.append(nrm)
			colors.append(_splat_weights(x, z, h, nrm))
			uvs.append(Vector2(x, z) / 14.0)
	for j in n:
		for i in n:
			var a := j * (n + 1) + i
			var b := a + 1
			var cc := a + n + 1
			var d := cc + 1
			idx.append_array([a, cc, b, b, cc, d])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var sh := Shader.new()
	sh.code = TERRAIN_SHADER
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("detail_tex", _detail_texture())
	m.set_shader_parameter("water_y", WATER_Y)
	mi.material_override = m
	# v0.2.3: ground must never vanish — shader is cull_disabled and the
	# AABB spans the whole valley so frustum culling can't drop it.
	mi.custom_aabb = AABB(Vector3(-size / 2.0, -12.0, -size / 2.0), Vector3(size, 90.0, size))
	terrain_mi = mi
	add_child(mi)

## Splat weights (grass, dirt, rock, sand) from height, slope, worn
## path spawn->lake shore, river banks and dry clearings.
func _splat_weights(x: float, z: float, h: float, nrm: Vector3) -> Color:
	var slope := 1.0 - nrm.y
	var rock := _smooth(0.16, 0.45, slope) + _smooth(9.0, 22.0, h) * 0.7
	var ld := Vector2(x - LAKE_C.x, z - LAKE_C.z).length()
	var river_d := absf((x - 6.0) * 0.83 - (z + 40.0) * 0.55)
	# v0.4.1: sand is now the dominant shore layer, not a tint over
	# grass. Lake: strong from the lakebed through the wet band to dry
	# sand, grading out to grass bank by h~1.3 / ld~105. River banks
	# get the same treatment by channel distance + height.
	var lake_shore := _smooth(1.05, 0.40, h) * _smooth(100.0, 80.0, ld)
	var lake_bed := _smooth(0.35, -0.9, h) * _smooth(102.0, 76.0, ld)
	# v0.4.2: narrower muddy bank (was 16/8m)
	var river_shore := _smooth(0.95, 0.25, h) * _smooth(12.0, 6.5, river_d) \
		* _smooth(-78.0, -55.0, z) * _smooth(158.0, 128.0, z)
	var sand := lake_shore * 2.2 + lake_bed * 3.4 + river_shore * 2.2
	var shore_amt := clampf(maxf(lake_shore, river_shore), 0.0, 1.0)
	# Worn dirt path: spawn clearing to the lake's south shore
	var pa := Vector2(24, 30)
	var pb := Vector2(-8, -38)
	var pt := clampf((Vector2(x, z) - pa).dot(pb - pa) / (pb - pa).length_squared(), 0.0, 1.0)
	var path_d := (pa + (pb - pa) * pt).distance_to(Vector2(x, z))
	var dirt := _smooth(4.2, 1.6, path_d) * 0.85
	dirt += _smooth(0.55, 0.85, _fbm(x * 0.03 - 1.2, z * 0.03) * 0.5 + 0.5) * 0.35 # dry clearings
	dirt += _smooth(12.0, 7.0, river_d) * _smooth(0.4, 1.0, h) * 0.4 # levee banks
	# Grass and dirt yield to the shore so the transition reads
	# grass -> dry sand -> wet sand -> water with no abrupt seam.
	dirt *= 1.0 - shore_amt * 0.75
	var grass := 1.0 - shore_amt * 0.94
	var total := grass + dirt + rock + sand
	return Color(grass / total, dirt / total, rock / total, sand / total)

## Tileable value-noise detail texture, generated in code (no external
## assets). Periodic lattice => seamless repeat. Values hover around
## 1.0 so it multiplies vertex colour as grain, not a pattern.
func _detail_texture() -> ImageTexture:
	var n := 256
	var img := Image.create(n, n, false, Image.FORMAT_RGB8)
	var lattices := [8, 16, 32, 64] # cells across tile, coarse -> fine
	var amps := [0.45, 0.28, 0.17, 0.10]
	var grids: Array = []
	var grng := RandomNumberGenerator.new()
	grng.seed = 77123
	for cells in lattices:
		var g := PackedFloat32Array()
		g.resize(cells * cells)
		for i in cells * cells:
			g[i] = grng.randf()
		grids.append(g)
	for y in n:
		for x in n:
			var v := 0.0
			for o in lattices.size():
				var cells: int = lattices[o]
				var fx: float = float(x) / float(n) * float(cells)
				var fy: float = float(y) / float(n) * float(cells)
				var ix := int(floor(fx)) % cells
				var iy := int(floor(fy)) % cells
				var tx: float = fx - floor(fx)
				var ty: float = fy - floor(fy)
				tx = tx * tx * (3.0 - 2.0 * tx)
				ty = ty * ty * (3.0 - 2.0 * ty)
				var g: PackedFloat32Array = grids[o]
				var v00 := g[iy * cells + ix]
				var v10 := g[iy * cells + (ix + 1) % cells]
				var v01 := g[((iy + 1) % cells) * cells + ix]
				var v11 := g[((iy + 1) % cells) * cells + (ix + 1) % cells]
				v += lerpf(lerpf(v00, v10, tx), lerpf(v01, v11, tx), ty) * amps[o]
			var mul := 0.74 + v * 0.52 # ~0.74..1.26 grain
			img.set_pixel(x, y, Color(mul * 0.97, mul, mul * 0.92))
	return ImageTexture.create_from_image(img)

## v0.4.1 shoreline water (Cat screenshot: lake read as a flat pale
## disc with a hard straight edge). Root cause: a uniform-alpha
## cylinder of radius LAKE_R+6=58m whose rim sat INSIDE the real
## waterline (~63m), floating over the beach shelf. Now: custom
## polar-grid lake + river ribbon meshes extending well past the
## waterline, with per-vertex baked depth (COLOR.r encodes
## depth_m = water_y - height_at(x,z), the analytic truth) driving a
## depth-fade shader — transparent over wet sand, pale turquoise in
## the shallows (lakebed shows through), deep blue-green at centre,
## animated foam at the waterline, ripple normals + fresnel sky
## reflection. GL Compatibility safe: no depth texture, no screen
## reads; depth is baked from height_at, so it cannot drift from
## gameplay wade/drink depths.
const WATER_SHADER := """
shader_type spatial;
render_mode blend_mix, cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec4 shallow_color : source_color = vec4(0.16, 0.46, 0.48, 1.0);
uniform vec4 deep_color : source_color = vec4(0.012, 0.17, 0.30, 0.93);
uniform vec4 sky_color : source_color = vec4(0.30, 0.52, 0.72, 1.0);
varying vec3 wpos;
varying float depth_m;
float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash12(i), hash12(i + vec2(1, 0)), u.x),
		mix(hash12(i + vec2(0, 1)), hash12(i + vec2(1, 1)), u.x), u.y);
}
float fbm(vec2 p) {
	return vnoise(p) * 0.55 + vnoise(p * 2.17) * 0.30 + vnoise(p * 4.53) * 0.15;
}
void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	depth_m = COLOR.r * 4.5 - 0.5;
	// Gentle swell away from shore; shoreline itself stays put so the
	// foam line hugs the waterline instead of breathing over the sand.
	float swell = smoothstep(0.25, 1.6, depth_m);
	VERTEX.y += swell * 0.035 * sin(TIME * 1.15 + wpos.x * 0.16 + wpos.z * 0.11);
}
void fragment() {
	vec2 p = wpos.xz;
	float d = max(depth_m, 0.0);
	// Depth gradient: exponential so the first metre does most of the
	// work — shallows stay clear enough to read the sandy bed.
	float depth_t = 1.0 - exp(-d * 1.15); // v0.4.2 river centre reaches deep colour
	vec3 col = mix(shallow_color.rgb, deep_color.rgb, depth_t);
	// Moving ripple normals (two scrolling wave sets) so the surface
	// catches light instead of reading as flat plastic.
	float w1 = sin(p.x * 1.25 + p.y * 0.65 + TIME * 1.1 + fbm(p * 0.30 + TIME * 0.04) * 6.5);
	float w2 = cos(p.y * 1.45 - p.x * 0.85 - TIME * 0.85 + fbm(p * 0.24 - TIME * 0.03) * 6.5);
	NORMAL_MAP = vec3(0.5 + w1 * 0.026, 0.5 + w2 * 0.026, 1.0); // v0.4.2 soft, no stripe bands
	NORMAL_MAP_DEPTH = 1.0;
	// Fresnel sky reflection, capped so grazing angles deepen toward
	// sky blue instead of washing out to the old pale disc.
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	col = mix(col, sky_color.rgb, 0.10 + fres * 0.34);
	// Soft shoreline alpha: fully transparent where terrain is at or
	// above the waterline, building through the shallows.
	float edge = smoothstep(0.0, 0.42, depth_m);
	float alpha = mix(0.10, deep_color.a, pow(depth_t, 0.62)) * edge;
	// Animated foam at the waterline: noise-scrolled lace in the
	// 0..0.30m depth band, pulsing gently with the swell.
	float band = (1.0 - smoothstep(0.03, 0.30, d)) * smoothstep(-0.02, 0.05, depth_m);
	float lace = fbm(p * 1.35 + vec2(TIME * 0.10, -TIME * 0.07));
	float pulse = 0.16 * sin(TIME * 1.35 - d * 16.0);
	float foam = band * smoothstep(0.50, 0.78, lace + pulse);
	col = mix(col, vec3(0.84, 0.90, 0.90), foam * 0.45);
	alpha = max(alpha, foam * 0.35 * edge);
	ALBEDO = col;
	ALPHA = alpha;
	ROUGHNESS = 0.16 + 0.16 * fbm(p * 0.8 + TIME * 0.06);
	SPECULAR = 0.42; // v0.4.2 less sun-glint striping at dusk
	METALLIC = 0.0;
}
"""

## Encode baked water depth into vertex colour: depth_m in [-0.5, 4.0].
static func _depth_color(water_y: float, h: float) -> Color:
	var depth := water_y - h
	return Color(clampf((depth + 0.5) / 4.5, 0.0, 1.0), 0.0, 0.0, 1.0)

func _water_mesh_instance(verts: PackedVector3Array, colors: PackedColorArray,
		idx: PackedInt32Array) -> MeshInstance3D:
	var normals := PackedVector3Array()
	var tangents := PackedFloat32Array()
	var uvs := PackedVector2Array()
	for v in verts:
		normals.append(Vector3.UP)
		tangents.append_array([1.0, 0.0, 0.0, 1.0])
		uvs.append(Vector2(v.x, v.z) * 0.05)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TANGENT] = tangents
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = water_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-220, -2, -220), Vector3(440, 6, 440))
	add_child(mi)
	return mi

func _build_water() -> void:
	var sh := Shader.new()
	sh.code = WATER_SHADER
	water_mat = ShaderMaterial.new()
	water_mat.shader = sh
	# Lake: polar grid, rings denser across the beach shelf (50-70m)
	# where depth changes fastest, extending to 86m — well past the
	# ~63m waterline — so the alpha fade, not the mesh rim, ends the
	# water. 96 segments x 17 rings ≈ 3.1k tris, one draw call.
	var radii := [0.0, 9.0, 18.0, 27.0, 36.0, 43.0, 48.0, 52.0, 55.0,
		58.0, 60.5, 63.0, 65.5, 68.0, 72.0, 78.0, 86.0]
	var segs := 96
	var verts := PackedVector3Array()
	var colors := PackedColorArray()
	var idx := PackedInt32Array()
	for ri in radii.size():
		var r: float = radii[ri]
		for si in segs:
			var a := TAU * float(si) / float(segs)
			var x := LAKE_C.x + cos(a) * r
			var z := LAKE_C.z + sin(a) * r
			verts.append(Vector3(x, WATER_Y, z))
			colors.append(_depth_color(WATER_Y, height_at(x, z)))
	for ri in radii.size() - 1:
		for si in segs:
			var a0 := ri * segs + si
			var b0 := ri * segs + (si + 1) % segs
			var c0 := (ri + 1) * segs + si
			var d0 := (ri + 1) * segs + (si + 1) % segs
			idx.append_array([a0, c0, b0, b0, c0, d0])
	water_mi = _water_mesh_instance(verts, colors, idx)
	# River: ribbon following the analytic channel centreline
	# (river_d = |(x-6)*0.83 - (z+40)*0.55| = 0), 19m wide with
	# cross-segments so both banks get the same depth fade + foam.
	# ~52 length steps x 8 across ≈ 0.8k tris, one draw call.
	var dir := Vector2(0.553, 0.834) # along channel, south-east
	var side := Vector2(0.834, -0.553) # across channel
	var base := Vector2(6.0, -40.0)
	var offsets := [-9.5, -7.0, -4.5, -2.2, 0.0, 2.2, 4.5, 7.0, 9.5]
	var rverts := PackedVector3Array()
	var rcolors := PackedColorArray()
	var ridx := PackedInt32Array()
	var steps := 54
	for k in steps + 1:
		var t := lerpf(-14.0, 222.0, float(k) / float(steps))
		var c := base + dir * t
		for off in offsets:
			var p := c + side * float(off)
			rverts.append(Vector3(p.x, WATER_Y, p.y))
			rcolors.append(_depth_color(WATER_Y, height_at(p.x, p.y)))
	for k in steps:
		for oi in offsets.size() - 1:
			var a0 := k * offsets.size() + oi
			var b0 := a0 + 1
			var c0 := a0 + offsets.size()
			var d0 := c0 + 1
			ridx.append_array([a0, c0, b0, b0, c0, d0])
	_water_mesh_instance(rverts, rcolors, ridx)
	# Mist sheets over the lake and valley floor
	var mist_mat := StandardMaterial3D.new()
	mist_mat.albedo_color = Color(0.70, 0.80, 0.84, 0.028)
	mist_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mist_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mist_mat.no_depth_test = false
	for i in 4:
		var mist := MeshInstance3D.new()
		var p := PlaneMesh.new()
		p.size = Vector2(rng.randf_range(50, 90), rng.randf_range(20, 38))
		mist.mesh = p
		mist.material_override = mist_mat
		var a := rng.randf() * TAU
		var r := rng.randf_range(0, 42)
		mist.position = Vector3(LAKE_C.x + cos(a) * r, rng.randf_range(1.0, 1.9), LAKE_C.z + sin(a) * r)
		mist.rotation.y = rng.randf() * TAU
		mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mist)

func _scatter_pos(min_r: float, max_r: float, avoid_lake: float) -> Vector3:
	for attempt in 40:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * (max_r - min_r) + min_r
		var x := cos(a) * r
		var z := sin(a) * r
		if Vector2(x - LAKE_C.x, z - LAKE_C.z).length() < LAKE_R + avoid_lake:
			continue
		var h := height_at(x, z)
		if h < 0.35:
			continue
		return Vector3(x, h, z)
	return Vector3(0, height_at(0, 60), 60)

func _multimesh(mesh: Mesh, material: Material, transforms: Array, colors: Array = [], vis_end: float = 0.0, shadow_on: bool = true) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	if colors.size() == transforms.size():
		mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = transforms.size()
	for i in transforms.size():
		mm.set_instance_transform(i, transforms[i])
		if colors.size() == transforms.size():
			mm.set_instance_color(i, colors[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = material
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow_on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if vis_end > 0.0: # v0.7.0 distance cull w/ fade margin (no pop)
		mmi.visibility_range_end = vis_end
		mmi.visibility_range_end_margin = 18.0
		mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	add_child(mmi)
	return mmi

## v0.7.3: extract the (single) mesh from an imported GLB scene for
## MultiMesh instancing. Instance kept alive in _blender_keepalive —
## freeing GLB instances at runtime caused dummy-renderer errors.
func _glb_mesh(scene: PackedScene) -> Mesh:
	var inst: Node = scene.instantiate()
	_blender_keepalive.append(inst)
	var stack: Array = [inst]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D:
			return (n as MeshInstance3D).mesh
		for ch in n.get_children():
			stack.append(ch)
	return null

func _pick_tree_variant(p: Vector3) -> int:
	# v0.7.4 habitat distribution: palms near lake/river, conifers
	# toward the foothills rim, snags sparse, saplings scattered,
	# jungle trio everywhere else. Indices match BLENDER_TREES.
	var lake_d := Vector2(p.x - LAKE_C.x, p.z - LAKE_C.z).length() - LAKE_R
	var river_d := absf((p.x - 6.0) * 0.83 - (p.z + 40.0) * 0.55)
	var r := Vector2(p.x, p.z).length()
	if rng.randf() < 0.04:
		return 5 # dead snag, sparse
	var near_water := lake_d < 34.0 or (river_d < 20.0 and p.z > -70.0 and p.z < 150.0)
	if near_water and rng.randf() < 0.70:
		return 4 # palm
	if rng.randf() < clampf((r - 150.0) / 60.0, 0.0, 0.60):
		return 3 # conifer, foothills
	if rng.randf() < 0.09:
		return 6 # sapling
	var roll := rng.randf()
	if roll < 0.42:
		return 0 # broadleaf
	if roll < 0.71:
		return 1 # emergent
	return 2 # buttress

func _build_vegetation() -> void:
	# v0.7.4 (Cat: "Blender trees/rocks full set"): ALL valley trees,
	# rocks, ferns and bushes are Blender GLB variants via MultiMesh.
	# Vertex colours carry the palette; instance colours are a subtle
	# near-white tint variation. Grass tufts stay procedural (5-seg
	# cones, cheapest cover; a GLB tuft would cost more tris/draws).
	var blender_mat := StandardMaterial3D.new()
	blender_mat.vertex_color_use_as_albedo = true
	blender_mat.albedo_color = Color(1, 1, 1)
	blender_mat.roughness = 0.92
	# v0.9.0: built-in toon diffuse = clean banded light on all
	# Blender MultiMesh env (trees/rocks/ferns/bushes), zero shader
	# risk to instancing/instance colours.
	blender_mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	blender_mat.specular_mode = BaseMaterial3D.SPECULAR_TOON
	blender_mat.cull_mode = BaseMaterial3D.CULL_DISABLED # ribbon fronds
	# --- Trees: all 300 Blender variants, habitat-distributed ---
	var tree_t: Array = [[], [], [], [], [], [], []]
	var tree_c: Array = [[], [], [], [], [], [], []]
	var collider_r := [0.5, 0.5, 0.55, 0.45, 0.4, 0.4, 0.22]
	for i in 300:
		var p := _scatter_pos(8, 205, 4)
		var variant := _pick_tree_variant(p)
		var bs := rng.randf_range(0.8, 1.4)
		if variant == 6:
			bs = rng.randf_range(0.9, 1.7) # sapling authored ~3m
		elif variant == 4:
			bs = rng.randf_range(0.85, 1.3)
		tree_t[variant].append(Transform3D(
			Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(bs, bs, bs)),
			Vector3(p.x, p.y - 0.3, p.z))) # sunk 0.3m, never floats
		var tint := rng.randf_range(0.82, 1.05)
		tree_c[variant].append(Color(tint, tint * rng.randf_range(0.94, 1.04), tint * 0.92))
		blender_tree_counts[variant] += 1
		tree_debug.append({"x": p.x, "z": p.z, "bottom": p.y - 0.3})
		colliders.append({"x": p.x, "z": p.z, "r": collider_r[variant] * bs})
		if variant == 4:
			var lake_d := Vector2(p.x - LAKE_C.x, p.z - LAKE_C.z).length() - LAKE_R
			var river_d := absf((p.x - 6.0) * 0.83 - (p.z + 40.0) * 0.55)
			palm_water_d.append(minf(lake_d, river_d))
		elif variant == 3:
			conifer_radii.append(Vector2(p.x, p.z).length())
		elif variant <= 2:
			jungle_radii.append(Vector2(p.x, p.z).length())
	for variant in 7:
		var mesh := _glb_mesh(BLENDER_TREES[variant])
		if mesh != null and not (tree_t[variant] as Array).is_empty():
			_multimesh(mesh, blender_mat, tree_t[variant], tree_c[variant],
				0.0, variant != 6) # sapling shadow off (perf)
	# --- Edible ferns (food): 2 bright Blender variants, 100 each ---
	# Bright yellow-green + arching fronds = readable as food; the
	# dark teal wild fern below is decor only, never edible.
	fern_mms = []
	for variant in 2:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = _glb_mesh(BLENDER_FERNS[variant])
		mm.instance_count = 100
		fern_mms.append(mm)
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = blender_mat
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = 135.0
		mmi.visibility_range_end_margin = 18.0
		mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		add_child(mmi)
	var fern_slots := [0, 0]
	for i in 200:
		var p := _scatter_pos(6, 190, 2)
		var variant := i % 2
		ferns.append({"pos": p, "amount": 1.0, "idx": fern_slots[variant],
			"mm": variant, "scale": rng.randf_range(0.85, 1.55),
			"yaw": rng.randf() * TAU})
		fern_slots[variant] += 1
		_fern_transform(i)
		var tint := rng.randf_range(0.88, 1.05)
		(fern_mms[variant] as MultiMesh).set_instance_color(
			int(ferns[i]["idx"]), Color(tint, tint, tint * 0.94))
	# --- Decor: wild ferns + bushes (not food, no colliders) ---
	var decor_sets := [[BLENDER_FERNS[2], 110, 0.75, 1.35, 150.0],
		[BLENDER_BUSH, 65, 0.8, 1.8, 160.0]]
	for set_i in decor_sets.size():
		var cfg: Array = decor_sets[set_i]
		var t: Array = []
		var c: Array = []
		for i in int(cfg[1]):
			var p := _scatter_pos(6, 195, 2)
			var s := rng.randf_range(float(cfg[2]), float(cfg[3]))
			t.append(Transform3D(
				Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s)),
				Vector3(p.x, p.y - 0.05, p.z)))
			var tint := rng.randf_range(0.8, 1.05)
			c.append(Color(tint, tint, tint * 0.95))
		_multimesh(_glb_mesh(cfg[0]), blender_mat, t, c, float(cfg[4]), false)
		if set_i == 0:
			wild_fern_count = t.size()
		else:
			bush_count = t.size()
	# --- Grass tufts (procedural, kept for perf) ---
	var tuft_mesh := CylinderMesh.new()
	tuft_mesh.top_radius = 0.02
	tuft_mesh.bottom_radius = 0.34
	tuft_mesh.height = 0.85
	tuft_mesh.radial_segments = 5
	var tuft_mat := StandardMaterial3D.new()
	tuft_mat.albedo_color = Color(1, 1, 1)
	tuft_mat.vertex_color_use_as_albedo = true
	tuft_mat.roughness = 0.95
	tuft_mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON # v0.9.0
	var tuft_t: Array = []
	var tuft_c: Array = []
	for i in 2600: # v0.3.7 denser cover; v0.4.2 deeper/desaturated, varied
		var p := _scatter_pos(4, 200, 0)
		# Keep tufts off the worn path and river banks (neon cones on dirt)
		for attempt in 6:
			var pa := Vector2(24, 30)
			var pb := Vector2(-8, -38)
			var pt := clampf((Vector2(p.x, p.z) - pa).dot(pb - pa) / (pb - pa).length_squared(), 0.0, 1.0)
			var path_d := (pa + (pb - pa) * pt).distance_to(Vector2(p.x, p.z))
			var river_d := absf((p.x - 6.0) * 0.83 - (p.z + 40.0) * 0.55)
			if path_d > 4.5 and river_d > 11.0:
				break
			p = _scatter_pos(4, 200, 0)
		var s := rng.randf_range(0.6, 1.6)
		var sy := s * rng.randf_range(0.55, 1.05)
		tuft_t.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(
			Vector3(s * rng.randf_range(0.8, 1.25), sy, s * rng.randf_range(0.8, 1.25))),
			p + Vector3(0, 0.4 * sy, 0)))
		var g := rng.randf()
		tuft_c.append(Color(0.04 + g * 0.07, 0.20 + g * 0.13, 0.04 + g * 0.04)) # v0.9.0 vivid
	var tufts := _multimesh(tuft_mesh, tuft_mat, tuft_t, tuft_c, 95.0, false)
	tufts.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# --- Rocks: 5 Blender variants replacing procedural spheres ---
	var rock_t: Array = [[], [], [], [], []]
	var rock_c: Array = [[], [], [], [], []]
	var rock_collider_r := [0.85, 0.95, 1.0, 0.55, 0.85]
	for i in 90:
		var p := _scatter_pos(10, 205, -6)
		var s := rng.randf_range(0.5, 2.6)
		var roll := rng.randf()
		var variant := 0
		if roll >= 0.34 and roll < 0.56:
			variant = 1 # cluster
		elif roll >= 0.56 and roll < 0.74:
			variant = 2 # slab
		elif roll >= 0.74 and roll < 0.84:
			variant = 3 # spire
		elif roll >= 0.84:
			variant = 4 # mossy
		rock_t[variant].append(Transform3D(
			Basis(Vector3.UP, rng.randf() * TAU)
				.rotated(Vector3.RIGHT, rng.randf_range(-0.08, 0.08))
				.scaled(Vector3(s, s * rng.randf_range(0.8, 1.15), s)),
			Vector3(p.x, p.y - 0.12 * s, p.z)))
		var tint := rng.randf_range(0.8, 1.08)
		rock_c[variant].append(Color(tint, tint * 0.99, tint * 0.96))
		blender_rock_counts[variant] += 1
		rock_debug.append({"x": p.x, "z": p.z, "bottom": p.y - 0.12 * s})
		if s > 0.9:
			colliders.append({"x": p.x, "z": p.z, "r": rock_collider_r[variant] * s})
	for variant in 5:
		var mesh := _glb_mesh(BLENDER_ROCKS[variant])
		if mesh != null and not (rock_t[variant] as Array).is_empty():
			_multimesh(mesh, blender_mat, rock_t[variant], rock_c[variant],
				240.0, variant != 2 and variant != 4) # slab/mossy shadow off
	_build_collider_grid() # v0.7.0 spatial hash for _collide

func _fern_transform(i: int) -> void:
	var f: Dictionary = ferns[i]
	var s: float = f["scale"] * (0.25 + 0.75 * float(f["amount"]))
	# v0.7.4: Blender fern, origin at base; shrink as it is eaten.
	(fern_mms[int(f["mm"])] as MultiMesh).set_instance_transform(
		int(f["idx"]), Transform3D(
			Basis(Vector3.UP, float(f["yaw"])).scaled(Vector3(s, s, s)),
			f["pos"] + Vector3(0, -0.03, 0)))

func _build_mountains() -> void:
	var mtn_mat := StandardMaterial3D.new()
	mtn_mat.albedo_color = Color(0.13, 0.34, 0.27) # v0.9.0 vivid teal-green
	mtn_mat.roughness = 1.0
	mtn_mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	var snow_mat := StandardMaterial3D.new()
	snow_mat.albedo_color = Color(0.92, 0.96, 1.0)
	snow_mat.roughness = 0.7
	snow_mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	for i in 30:
		var a := TAU * float(i) / 30.0 + rng.randf_range(-0.06, 0.06)
		var r := rng.randf_range(300, 400)
		var h := rng.randf_range(70, 150)
		var cone := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 2.0
		cm.bottom_radius = rng.randf_range(70, 115)
		cm.height = h
		cm.radial_segments = 9
		cone.mesh = cm
		cone.material_override = mtn_mat
		cone.position = Vector3(cos(a) * r, h * 0.32, sin(a) * r)
		cone.rotation.y = rng.randf() * TAU
		cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(cone)
		if h > 112.0:
			var cap := MeshInstance3D.new()
			var capm := CylinderMesh.new()
			capm.top_radius = 1.5
			capm.bottom_radius = cm.bottom_radius * 0.24
			capm.height = h * 0.24
			capm.radial_segments = 9
			cap.mesh = capm
			cap.material_override = snow_mat
			cap.position = cone.position + Vector3(0, h * 0.5 - h * 0.12 + h * 0.18, 0)
			cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(cap)

# ---------------------------------------------------------------- creatures
func _spawn_player() -> void:
	# Prebuild all four player models; selection toggles visibility.
	for id in Species.ORDER:
		var parts := DinoModel.build(id)
		(parts["root"] as Node3D).visible = id == selected_species
		add_child(parts["root"])
		player_model_cache[id] = parts
	player_species = selected_species
	player_parts = player_model_cache[player_species]
	_reset_player_stats_only()
	_place_title_preview()

func _reset_player_stats_only() -> void:
	growth = 0.0
	hp = hp_max()
	hunger = hunger_cap() * 0.82
	thirst = thirst_cap() * 0.82
	stamina = stamina_pool()

## Swap the player model to a species (selection preview / start).
func _set_player_species(id: String) -> void:
	player_species = id
	if player_model_cache.has(id):
		for key in player_model_cache:
			(player_model_cache[key]["root"] as Node3D).visible = key == id
		player_parts = player_model_cache[id]
	else:
		player_parts = DinoModel.build(id)
		add_child(player_parts["root"])
		player_model_cache[id] = player_parts
	_reset_player_stats_only()

func _place(parts: Dictionary, pos: Vector3, yaw: float, scl: float) -> void:
	var root: Node3D = parts["root"]
	root.position = pos
	root.rotation.y = yaw
	root.scale = Vector3.ONE * scl * float(parts.get("base_scale", 1.0))

## Wild composition per player species (v0.5.0): total stays 32 and
## the player's own kind is always present (herd/flock/pack mates);
## predator pressure rises when the player is tanky or tiny.
func wild_counts_for(id: String) -> Dictionary:
	# v0.8.0: 34 wild incl. 2 carno + omni flock.
	match id:
		"trike": return {"trike": 9, "compy": 11, "raptor": 6, "carno": 2, "omni": 6}
		"compy": return {"trike": 10, "compy": 10, "raptor": 6, "carno": 2, "omni": 6}
		"raptor": return {"trike": 10, "compy": 12, "raptor": 3, "carno": 2, "omni": 7}
		"carno": return {"trike": 10, "compy": 12, "raptor": 3, "carno": 2, "omni": 7}
		"omni": return {"trike": 10, "compy": 11, "raptor": 4, "carno": 2, "omni": 7}
		_: return {"trike": 10, "compy": 11, "raptor": 4, "carno": 2, "omni": 7}

func _spawn_wild() -> void:
	_spawn_wild_counts(wild_counts_for(player_species))

func _rebalance_wild() -> void:
	# Pool models instead of freeing: freeing GLB roots at runtime trips
	# dummy-renderer material errors headless (and churns on device).
	for d in wild:
		var parts: Dictionary = d["parts"]
		(parts["root"] as Node3D).visible = false
		if not wild_model_pool.has(d["species"]):
			wild_model_pool[d["species"]] = []
		wild_model_pool[d["species"]].append(parts)
	wild.clear()
	_spawn_wild_counts(wild_counts_for(player_species))

func _spawn_wild_counts(counts: Dictionary) -> void:
	# Triceratops in two herds, compys scattered, raptors far out.
	var trikes := int(counts["trike"])
	for herd in 2:
		var centre := _scatter_pos(50, 130, 18)
		for i in int(trikes / 2.0) if herd == 0 else trikes - int(trikes / 2.0):
			_add_wild("trike", centre + Vector3(rng.randf_range(-16, 16), 0, rng.randf_range(-16, 16)), rng.randf_range(0.75, 1.12))
	for i in int(counts["compy"]):
		_add_wild("compy", _scatter_pos(25, 170, 8), rng.randf_range(0.8, 1.15))
	for i in int(counts["raptor"]):
		_add_wild("raptor", _scatter_pos(90, 180, 20), rng.randf_range(0.9, 1.08))
	for i in int(counts.get("omni", 0)):
		_add_wild("omni", _scatter_pos(30, 160, 8), rng.randf_range(0.8, 1.1))
	for i in int(counts.get("carno", 0)):
		_add_wild("carno", _scatter_pos(110, 190, 25), rng.randf_range(0.85, 1.05))

func _add_wild(species: String, pos: Vector3, scl: float) -> void:
	var st: Dictionary = Species.get_species(species)
	scl *= float(st["size_scale"])
	pos.y = height_at(pos.x, pos.z)
	var parts: Dictionary
	if wild_model_pool.has(species) and not (wild_model_pool[species] as Array).is_empty():
		parts = (wild_model_pool[species] as Array).pop_back()
		(parts["root"] as Node3D).visible = true
	else:
		parts = DinoModel.build(species, true)
		add_child(parts["root"])
	var d := {
		"species": species, "parts": parts, "pos": pos, "yaw": rng.randf() * TAU,
		"scale": scl, "state": "graze", "state_t": rng.randf_range(1, 4),
		"target": pos, "phase": rng.randf() * TAU, "speed_now": 0.0,
		"hp": float(st["hp"]), "stamina": float(st["stamina_pool"]),
		"hunger": float(st["hunger_cap"]) * rng.randf_range(0.65, 0.95),
		"thirst": float(st["thirst_cap"]) * rng.randf_range(0.65, 0.95),
		"hunt_t": 0.0, "bite_cd": 0.0, "atk_cd": 0.0, "flee_t": 0.0,
		"atk1_cd": 0.0, "atk2_cd": 0.0, "stun_t": 0.0, "slow_t": 0.0,
		"slow_mult": 1.0, "bleed_t": 0.0, "bleed_dps": 0.0, "bleed_stacks": 0,
		"bleed_trail_t": 0.0, "resting": false,
		"latch_t": 0.0, "latch_dps": 0.0, "startle_t": 0.0,
		"graze": 0.0, "prey": null, "vel": Vector3.ZERO,
		"anim_override": "", "anim_override_t": 0.0,
		# v0.6.1 trike defence: anchor leash, facing override, paw timer
		"defend_anchor": Vector3.INF, "face_yaw": -999.0,
		"paw_t": rng.randf_range(1.0, 3.0),
		# v0.6.2 raptor flank latch (attacker side + host side)
		"latch_host": {}, "latch_on_player": false, "latch_side": 1.0,
		"latch_age": 0.0, "latch_buck_t": 0.0, "latch_dot_t": 0.0,
		"latch_cd": 0.0, "latched_by": 0, "buck_shake_t": 0.0,
	}
	wild.append(d)
	_place(parts, pos, d["yaw"], scl)

## v0.3.4 camera framing per orientation. Landscape already gains
## horizontal FOV from aspect; a wider vertical FOV (68 vs 62) + 10%
## further camera keeps the player + threats readable in the short
## frame. Portrait framing is exactly v0.3.3. Pure function of size so
## headless layout checks can assert it for any viewport.
static func camera_params(vp: Vector2) -> Dictionary:
	var landscape := vp.x > vp.y * 1.05
	return {"landscape": landscape, "aspect": vp.x / maxf(vp.y, 1.0),
		"base_fov": 68.0 if landscape else 62.0,
		"dist_mult": 1.10 if landscape else 1.0,
		"title_dist": 52.0 if landscape else 46.0,
		"title_pitch": 0.30 if landscape else 0.34}

func _camera_params() -> Dictionary:
	return camera_params(get_viewport().get_visible_rect().size)

## Persisted settings (user://settings.cfg): LOOK sensitivity (v0.3.5)
## and last-picked species (v0.5.0).
func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://settings.cfg") == OK:
		look_sens = clampf(float(cfg.get_value("controls", "look_sensitivity", 1.0)),
			LOOK_SENS_MIN, LOOK_SENS_MAX)
		var sp := String(cfg.get_value("player", "species", "para"))
		if Species.TABLE.has(sp):
			selected_species = sp

func adjust_look_sens(steps: int) -> void:
	look_sens = clampf(snappedf(look_sens + 0.1 * float(steps), 0.1),
		LOOK_SENS_MIN, LOOK_SENS_MAX)
	var cfg := ConfigFile.new()
	cfg.load("user://settings.cfg") # keep any other settings
	cfg.set_value("controls", "look_sensitivity", look_sens)
	cfg.save("user://settings.cfg")
	_show_toast("Look sensitivity %.1fx" % look_sens)

func orbit_camera(delta_px: Vector2) -> void:
	# FPS-style look (v0.3.1, Cat: left/right look inverted): drag right
	# => view turns right => cam_yaw DECREASES. Camera forward is
	# (-sin yaw, -cos yaw); d(forward)/d(yaw) = -camera_right, so a
	# smaller yaw rotates the view toward camera-right. (The old += sign
	# orbited the camera body right around the player, which turns the
	# VIEW left.) Vertical pitch sign unchanged.
	# v0.3.5 (Cat: "super sensitive" while walking): base sensitivity
	# roughly halved (0.0052 -> 0.0025 rad/px; vertical 0.004 -> 0.0019),
	# scaled by Cat's persisted LOOK multiplier and normalised by the
	# viewport short edge so the same physical thumb travel turns the
	# same angle on any screen (stretch is disabled, viewport = CSS px;
	# 412 = reference phone short edge, factor clamped for desktop).
	# Per-event delta is capped so a touch spike can't whip the camera.
	var vp := get_viewport().get_visible_rect().size
	var dpi_scale := clampf(412.0 / maxf(minf(vp.x, vp.y), 1.0), 0.75, 1.25)
	var d := Vector2(clampf(delta_px.x, -60.0, 60.0), clampf(delta_px.y, -60.0, 60.0))
	cam_yaw_target -= d.x * LOOK_BASE_X * look_sens * dpi_scale
	cam_pitch_target = clampf(cam_pitch_target + d.y * LOOK_BASE_Y * look_sens * dpi_scale, 0.18, 1.15)

## Joystick/keyboard input -> world movement yaw. Model faces -Z at yaw 0,
## so facing dir = (-sin yaw, -cos yaw). Camera sits at focus +
## (sin cam_yaw, cos cam_yaw) * dist, so camera forward (up-screen) is
## (-sin cam_yaw, -cos cam_yaw) and camera right is (cos cam_yaw, -sin cam_yaw).
## Input up (0,-1) must give yaw == cam_yaw; input right (1,0) must give
## cam_yaw - PI/2. Hence the minus sign. v0.2.0 used
## cam_yaw + atan2(x, -y) + PI, inverting both axes.
func input_move_yaw(input: Vector2) -> float:
	return cam_yaw - atan2(input.x, -input.y)

func eat_label() -> String:
	if _near_water(player_pos):
		return "DRINK"
	if is_carnivore():
		return "MEAT" if _nearest_meat_dist() < 4.6 else "HUNT"
	if player_species == "omni" and _nearest_meat_dist() < 4.6:
		return "MEAT"
	return "EAT"

func _near_water(pos: Vector3) -> bool:
	var ld := Vector2(pos.x - LAKE_C.x, pos.z - LAKE_C.z).length()
	return ld < LAKE_R + 9.0 and height_at(pos.x, pos.z) < 1.1

func _in_deep_water(pos: Vector3) -> bool:
	return height_at(pos.x, pos.z) < -0.7

## --- Attack kits (v0.5.1) -------------------------------------------
## Every species: slot 0 = default BITE, slots 1-2 = unique attacks,
## all numbers from species.gd "attacks". Dedicated buttons (overlay),
## keyboard Space/F = bite, Q = unique1, R = unique2 (1/2/3 also work).
## Stamina + per-attack cooldowns prevent rotation spam; uniques are
## situational (space/AoE/escape/DoT), not strictly better than bite.

func attack_def(slot: int) -> Dictionary:
	return Species.attack(player_species, slot)

func bite_cooldown() -> float:
	return float(attack_def(0)["cooldown"])

func attack_cd_frac(slot: int) -> float:
	return clampf(float(attack_cds[slot]) / float(attack_def(slot)["cooldown"]), 0.0, 1.0)

func bite_cd_frac() -> float:
	return attack_cd_frac(0)

func attack_affordable(slot: int) -> bool:
	return stamina >= float(attack_def(slot)["stamina"])

func _sound_hook(hook: String, pos: Vector3) -> void:
	# Sound-ready hook: no audio yet, future pass connects here.
	last_sound_hook = hook
	attack_sound.emit(hook, pos)

## --- v0.6.0 combat feel helpers ---
func _spawn_puff(pos: Vector3, col: Color, scl: float = 1.0) -> void:
	var node: MeshInstance3D = null
	for pf in puffs:
		if float(pf["t"]) <= 0.0:
			node = pf["node"]
			pf["t"] = 0.38
			pf["life"] = 0.38
			break
	if node == null:
		if puffs.size() >= 14:
			return # pool cap: perf guard
		node = MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.5
		sm.height = 1.0
		sm.radial_segments = 8
		sm.rings = 4
		node.mesh = sm
		var mat := StandardMaterial3D.new()
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		node.material_override = mat
		add_child(node)
		puffs.append({"node": node, "t": 0.38, "life": 0.38})
	node.visible = true
	node.position = pos + Vector3(0, 0.5, 0)
	node.scale = Vector3.ONE * 0.5 * scl
	(node.material_override as StandardMaterial3D).albedo_color = col

func _update_puffs(delta: float) -> void:
	for pf in puffs:
		if float(pf["t"]) <= 0.0:
			continue
		pf["t"] = float(pf["t"]) - delta
		var node := pf["node"] as MeshInstance3D
		var k := clampf(1.0 - float(pf["t"]) / float(pf["life"]), 0.0, 1.0)
		node.scale = Vector3.ONE * lerpf(0.5, 1.7, k)
		node.position.y += delta * 0.9
		var m := node.material_override as StandardMaterial3D
		var c := m.albedo_color
		c.a = 0.42 * (1.0 - k)
		m.albedo_color = c
		if float(pf["t"]) <= 0.0:
			node.visible = false

## Landed-hit feedback: flash victim, puff, and on heavy hits a
## micro hitstop + subtle camera shake (scaled, capped).
func _combat_feedback(victim_parts: Dictionary, pos: Vector3, dmg: float) -> void:
	combat_hits += 1
	if not victim_parts.is_empty():
		victim_parts["flash_t"] = 0.13
		DinoModel.set_flash(victim_parts, true)
	_spawn_puff(pos, Color(0.92, 0.82, 0.62, 0.42), clampf(0.7 + dmg * 0.05, 0.7, 1.8))
	if dmg >= 12.0:
		combat_heavy_hits += 1
		hitstop_t = maxf(hitstop_t, 0.045)
		shake_amt = minf(shake_amt + 0.10, 0.22)

## Player takes damage: hp, flash, shake, direction indicator, puff.
func _damage_player(amount: float, from_pos: Vector3) -> void:
	if amount <= 0.0 or dead_t > 0.0:
		return
	if player_resting:
		_wake_from_rest("Attacked — you scramble up!")
	hp = maxf(0.0, hp - amount)
	if not player_parts.is_empty():
		player_parts["flash_t"] = 0.16
		DinoModel.set_flash(player_parts, true)
	shake_amt = minf(shake_amt + clampf(amount * 0.012, 0.05, 0.26), 0.30)
	var to := Vector2(from_pos.x - player_pos.x, from_pos.z - player_pos.z)
	if to.length() > 0.05:
		# Screen-relative: 0 = ahead (camera forward), + = to the right.
		var fwd := Vector2(-sin(cam_yaw), -cos(cam_yaw))
		var right := Vector2(cos(cam_yaw), -sin(cam_yaw))
		dmg_dir_angle = atan2(to.normalized().dot(right), to.normalized().dot(fwd))
		dmg_dir_t = 0.9
	_spawn_puff(player_pos, Color(0.95, 0.55, 0.40, 0.42), 1.1)


## --- v0.7.2 blood system (Cat) -------------------------------------
## Attacks roll bleed chance (species.gd BLEED; raptor +chance/+dps
## bonus, armour cuts chance). Wounds stack to severity tier 3: dps
## grows, prey limps slower, blood trail drops mark the path and
## raptors scent-track bleeding prey. Rest staunches + heals.
func _bleed_slot(attacker_species: String, atk: Dictionary) -> int:
	for i in 3:
		if String(Species.attack(attacker_species, i)["id"]) == String(atk["id"]):
			return i
	return 0

func _bleed_chance(attacker_species: String, atk: Dictionary, target_species: String) -> float:
	var prof := Species.bleed_profile(attacker_species, _bleed_slot(attacker_species, atk))
	var armour := float(Species.get_species(target_species)["armour"])
	return clampf(float(prof[0]) * (1.0 - armour * 0.7), 0.0, 0.97)

## Roll + apply bleed to a wild dino. force = dedicated bleed attack /
## latch / debug. Returns true if a wound opened/stacked.
func _apply_bleed_wild(d: Dictionary, atk: Dictionary, attacker_species: String,
		dmg_mult: float = 1.0, force: bool = false) -> bool:
	if attacker_species == "" or float(d["hp"]) <= 0.0:
		return false
	var prof := Species.bleed_profile(attacker_species, _bleed_slot(attacker_species, atk))
	if float(prof[1]) <= 0.0:
		return false
	if not force and rng.randf() >= _bleed_chance(attacker_species, atk, d["species"]):
		return false
	var stacks := mini(3, int(d.get("bleed_stacks", 0)) + 1)
	d["bleed_stacks"] = stacks
	var dps := float(prof[1]) * dmg_mult * (0.7 + 0.3 * float(stacks))
	d["bleed_dps"] = maxf(float(d["bleed_dps"]), dps) if stacks > 1 else dps
	d["bleed_t"] = maxf(float(d["bleed_t"]), float(prof[2]))
	d["slow_t"] = maxf(float(d["slow_t"]), float(prof[2]) * 0.6)
	d["slow_mult"] = minf(float(d["slow_mult"]), 1.0 - 0.07 * float(stacks))
	_spawn_puff(d["pos"], Color(0.72, 0.12, 0.10, 0.50), 0.8 + 0.25 * float(stacks))
	_spawn_blood_drop(d["pos"], stacks)
	return true

func _apply_bleed_player(atk: Dictionary, attacker_species: String, force: bool = false) -> bool:
	if attacker_species == "" or dead_t > 0.0:
		return false
	var prof := Species.bleed_profile(attacker_species, _bleed_slot(attacker_species, atk))
	if float(prof[1]) <= 0.0:
		return false
	if not force and rng.randf() >= _bleed_chance(attacker_species, atk, player_species):
		return false
	player_bleed_stacks = mini(3, player_bleed_stacks + 1)
	var dps := float(prof[1]) * (0.7 + 0.3 * float(player_bleed_stacks))
	player_bleed_dps = maxf(player_bleed_dps, dps) if player_bleed_stacks > 1 else dps
	player_bleed_t = maxf(player_bleed_t, float(prof[2]))
	player_slow_t = maxf(player_slow_t, float(prof[2]) * 0.6)
	player_slow_mult = minf(player_slow_mult, 1.0 - 0.07 * float(player_bleed_stacks))
	_spawn_puff(player_pos, Color(0.72, 0.12, 0.10, 0.50), 0.9)
	_spawn_blood_drop(player_pos, player_bleed_stacks)
	_show_toast("You're bleeding! Rest (REST button) to stop it")
	return true

## Blood-trail drop: pooled alpha-splat quad (Blender-baked irregular
## splat texture, deep red), 0.12-0.20m across — v0.7.6 sphere drops
## still read as brown stepping-stones in Cat's screenshot. 25s fade.
func _spawn_blood_drop(pos: Vector3, severity: int = 1) -> void:
	var node: MeshInstance3D = null
	if not blood_pool.is_empty():
		node = blood_pool.pop_back()
	elif blood_drops.size() < 70:
		node = MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(1.0, 1.0)
		qm.orientation = QuadMesh.FACE_Y
		node.mesh = qm
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = BLOOD_SPLAT
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = 0.25
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		node.material_override = mat
		add_child(node)
	else:
		var old: Dictionary = blood_drops.pop_front()
		node = old["node"]
	var scl := 0.11 + 0.03 * float(severity) # splat 0.14-0.20m across
	node.visible = true
	node.rotation.y = rng.randf() * TAU
	node.scale = Vector3(scl * rng.randf_range(0.8, 1.15), 1.0,
		scl * rng.randf_range(0.7, 1.0))
	node.position = Vector3(pos.x + rng.randf_range(-0.3, 0.3),
		height_at(pos.x, pos.z) + 0.03, pos.z + rng.randf_range(-0.3, 0.3))
	blood_drops.append({"pos": node.position, "t": 25.0, "node": node})

func _update_blood_drops(delta: float) -> void:
	for b in blood_drops.duplicate():
		b["t"] = float(b["t"]) - delta
		if float(b["t"]) <= 0.0:
			(b["node"] as Node3D).visible = false
			blood_pool.append(b["node"])
			blood_drops.erase(b)

## --- v0.7.2 rest system (Cat) ---------------------------------------
## REST button / T: lie down — bleed staunches stack by stack, HP
## heals, stamina refills fast. Vulnerable: no attacks, slow rise,
## damage interrupts. Cover (trees/rocks) or herd nearby = faster.
func rest_cover_mult() -> float:
	for c in colliders:
		if Vector2(player_pos.x - float(c["x"]), player_pos.z - float(c["z"])).length() < 13.0:
			return float(Species.REST["cover_mult"])
	for d in wild:
		if d["species"] == player_species and Vector2(d["pos"].x - player_pos.x, d["pos"].z - player_pos.z).length() < 26.0:
			return float(Species.REST["cover_mult"])
	return 1.0

func toggle_rest() -> bool:
	if player_resting:
		_wake_from_rest("You get up")
		return true
	if not started or dead_t > 0.0 or latch_active or player_stun_t > 0.0 \
			or not player_latched_by.is_empty() or rise_t > 0.0:
		return false
	player_resting = true
	rest_t = 0.0
	player_vel = Vector3.ZERO
	_show_toast("Resting… bleed staunches, HP heals (REST/T to rise)")
	return true

func _wake_from_rest(msg: String = "") -> void:
	if not player_resting:
		return
	player_resting = false
	rise_t = float(Species.REST["rise_time"]) # slow to rise: vulnerable
	if msg != "":
		_show_toast(msg)

func _update_rest(delta: float) -> void:
	rise_t = maxf(0.0, rise_t - delta)
	if not player_resting:
		return
	rest_t += delta
	var cover := rest_cover_mult()
	# Staunch: one severity stack per staunch_per_stack seconds.
	if player_bleed_stacks > 0 and rest_t >= float(Species.REST["staunch_per_stack"]) / cover:
		rest_t = 0.0
		player_bleed_stacks -= 1
		if player_bleed_stacks <= 0:
			player_bleed_t = 0.0
			player_bleed_dps = 0.0
			_show_toast("Bleeding stopped. Resting heals you")
		else:
			player_bleed_dps *= 0.65
	# Heal + stamina (hunger/thirst keep draining in _update_stats).
	hp = minf(hp_max(), hp + hp_max() * float(Species.REST["heal_frac"]) * cover * delta)
	stamina = minf(stamina_pool(), stamina + float(P()["stamina_regen_idle"]) \
		* float(Species.REST["stamina_mult"]) * delta)
	# Predator close: warn (sense_warning also covers raptors).
	if player_species not in ["raptor", "carno"]:
		for d in wild:
			if d["species"] in ["raptor", "carno"] and Vector2(d["pos"].x - player_pos.x, d["pos"].z - player_pos.z).length() < 26.0:
				prompt = "Resting — predator close! REST/T to rise"
				break

## Apply an attack's status effect to a wild dino.
func _apply_effect_wild(d: Dictionary, atk: Dictionary, dmg_mult: float = 1.0, attacker_species: String = "") -> void:
	var eff := String(atk["effect"])
	var dur := float(atk["effect_dur"])
	var power := float(atk["effect_power"])
	var mass := float(Species.get_species(d["species"])["mass"])
	match eff:
		"slow":
			d["slow_t"] = maxf(float(d["slow_t"]), dur)
			d["slow_mult"] = minf(float(d["slow_mult"]), power)
		"stun", "knockdown":
			# Big dinos shrug off full stun: slowed instead (fairness).
			if mass < 500.0:
				d["stun_t"] = maxf(float(d["stun_t"]), dur)
			else:
				d["slow_t"] = maxf(float(d["slow_t"]), dur)
				d["slow_mult"] = minf(float(d["slow_mult"]), 0.45)
		"bleed":
			# Dedicated bleed attack: always opens/stacks a wound.
			_apply_bleed_wild(d, atk, attacker_species, dmg_mult, true)
		"latch":
			d["latch_t"] = maxf(float(d["latch_t"]), dur)
			d["latch_dps"] = maxf(float(d["latch_dps"]), power * dmg_mult)
		"startle":
			d["startle_t"] = maxf(float(d["startle_t"]), dur)
	# Every other attack rolls its bleed chance (raptor bonus inside).
	if eff != "bleed" and attacker_species != "":
		_apply_bleed_wild(d, atk, attacker_species, dmg_mult)

## Damage + knockback + effect on one wild dino from a player attack.
## Returns true if it died (carcass + respawn handled).
func _hit_wild(d: Dictionary, atk: Dictionary, dmg_mult: float) -> bool:
	var tst: Dictionary = Species.get_species(d["species"])
	var dmg := float(atk["damage"]) * dmg_mult
	var dealt := Species.damage_taken(d["species"], dmg)
	d["hp"] = float(d["hp"]) - dealt
	_combat_feedback(d["parts"], d["pos"], dealt)
	var away := Vector3(d["pos"].x - player_pos.x, 0, d["pos"].z - player_pos.z)
	away = away.normalized() if away.length() > 0.01 else Vector3(-sin(player_yaw), 0, -cos(player_yaw))
	# Knockback: table m/s, mass-scaled so a trike barely budges and a
	# compy flies (capped). Kick/stomp are the big space-makers.
	var mass_k := clampf(sqrt(float(P()["mass"]) / float(tst["mass"])), 0.25, 3.0)
	d["vel"] = away * clampf(float(atk["knockback"]) * mass_k, 0.0, 16.0)
	_apply_effect_wild(d, atk, dmg_mult, player_species)
	if float(d["hp"]) <= 0.0:
		_show_toast("You killed the %s!" % tst["name"])
		if latch_target == d and latch_active:
			_detach_player_latch("host_dead")
		_kill_wild(d)
		return true
	if d["species"] in ["raptor", "compy", "omni"] and String(atk["effect"]) != "latch":
		d["flee_t"] = maxf(float(d["flee_t"]), 2.5)
	return false

## Nearest wild dino in an attack's range/arc from the player.
func _attack_target(atk: Dictionary) -> Dictionary:
	var facing := Vector2(-sin(player_yaw), -cos(player_yaw))
	var reach := float(atk["range"]) + float(P()["radius"])
	var best: Dictionary = {}
	var best_d := reach
	for d in wild:
		var to := Vector2(d["pos"].x - player_pos.x, d["pos"].z - player_pos.z)
		var dist := to.length()
		if dist < best_d and (dist < 1.6 or facing.dot(to.normalized()) > float(atk["arc_dot"])):
			best_d = dist
			best = d
	return best

## Fire attack slot 0/1/2. Works while steering/orbiting/sprinting.
func try_attack(slot: int) -> bool:
	if player_resting or rise_t > 0.0:
		_wake_from_rest("You rise to fight") # can't attack lying down
		return false
	if latch_active:
		_detach_player_latch("jump") # any attack button = JUMP OFF
		return true
	if not player_latched_by.is_empty():
		_player_shake(1.0) # attack mash shakes a latched raptor
	if not started or dead_t > 0.0 or player_stun_t > 0.0:
		return false
	slot = clampi(slot, 0, 2)
	var atk := attack_def(slot)
	if float(attack_cds[slot]) > 0.0 or attack_lock_t > 0.0:
		# v0.6.0 input buffer: a press landing just before recovery ends
		# queues and fires the moment the kit is ready (no eaten inputs).
		if float(attack_cds[slot]) <= 0.20 and attack_lock_t <= 0.20:
			buffered_slot = slot
			buffered_t = 0.25
		return false # cooldown/lockout: spam refused, cd does not reset
	if stamina < float(atk["stamina"]):
		_show_toast("Too tired for %s!" % String(atk["label"]))
		return false
	attack_cds[slot] = float(atk["cooldown"])
	attack_lock_t = 0.5
	bite_cd = float(attack_cds[0])
	stamina = maxf(0.0, stamina - float(atk["stamina"]))
	attack_t = 0.55
	attack_clip = String(atk["anim"])
	_sound_hook(String(atk["sound"]), player_pos)
	var dmg_mult := float(Species.STAGE_DAMAGE_MULT[stage_idx()])
	var facing3 := Vector3(-sin(player_yaw), 0, -cos(player_yaw))
	var kind := String(atk["kind"])
	if kind == "startle":
		# Compy SCREECH: predators hesitate/flee, flock scatters.
		attack_motion_kind = "screech"
		attack_motion_t = 0.45
		var hit_any := false
		for d in wild:
			var dist := Vector2(d["pos"].x - player_pos.x, d["pos"].z - player_pos.z).length()
			if dist > float(atk["range"]):
				continue
			if d["species"] in ["raptor", "carno"]:
				_apply_effect_wild(d, atk)
				d["flee_t"] = maxf(float(d["flee_t"]), 1.6)
				d["hunt_t"] = minf(float(d["hunt_t"]), -3.0)
				hit_any = true
			elif d["species"] == "compy":
				d["flee_t"] = maxf(float(d["flee_t"]), 1.2) # flock scatter
		_show_toast("SCREECH!" + (" The raptor hesitates!" if hit_any else ""))
		return true
	if kind == "aoe":
		# Trike STOMP: shockwave around you, falloff with distance.
		attack_motion_kind = "stomp"
		attack_motion_t = 0.5
		var hits := 0
		for d in wild.duplicate():
			var dist := Vector2(d["pos"].x - player_pos.x, d["pos"].z - player_pos.z).length()
			if dist <= float(atk["range"]) + float(Species.get_species(d["species"])["radius"]):
				var fall := clampf(1.15 - dist / float(atk["range"]) * 0.55, 0.45, 1.0)
				_hit_wild(d, atk, dmg_mult * fall)
				hits += 1
		_show_toast("STOMP!" if hits == 0 else "STOMP hit %d!" % hits)
		return true
	# Single-target: bite / kick / charge / gore / pounce / slash.
	# v0.6.0 soft facing assist: if nothing is in the strict arc, snap
	# yaw partway toward the nearest dino in a wider cone so attacks
	# connect the way the player meant them.
	if _attack_target(atk).is_empty() and float(atk["arc_dot"]) > -0.9:
		var facing := Vector2(-sin(player_yaw), -cos(player_yaw))
		var snap: Dictionary = {}
		var snap_d := float(atk["range"]) + float(P()["radius"]) + 2.5
		for d in wild:
			var to := Vector2(d["pos"].x - player_pos.x, d["pos"].z - player_pos.z)
			var dist := to.length()
			if dist > 0.05 and dist < snap_d \
					and facing.dot(to.normalized()) > float(atk["arc_dot"]) - 0.45:
				snap_d = dist
				snap = d
		if not snap.is_empty():
			var want_yaw := atan2(-(snap["pos"].x - player_pos.x),
				-(snap["pos"].z - player_pos.z))
			player_yaw += clampf(wrapf(want_yaw - player_yaw, -PI, PI), -0.65, 0.65)
	var best := _attack_target(atk)
	# Dash/leap motion toward target (or facing on a whiff): charge and
	# pounces close distance even when they miss, so they double as
	# escape/mobility tools. Compy pounce latches on a hit.
	if float(atk["dash"]) > 0.0:
		var dir := facing3
		if not best.is_empty():
			var to := Vector3(best["pos"].x - player_pos.x, 0, best["pos"].z - player_pos.z)
			if to.length() > 0.01:
				dir = to.normalized()
				player_yaw = atan2(-dir.x, -dir.z)
		player_vel = dir * float(atk["dash"])
		attack_motion_kind = "leap" if String(atk["id"]) == "pounce" else "dash"
		attack_motion_t = 0.42
	if best.is_empty():
		return true # whiff: clip + cooldown + stamina still apply
	var tst: Dictionary = Species.get_species(best["species"])
	var is_compy_latch := String(atk["effect"]) == "latch"
	var is_raptor_latch := player_species == "raptor" and String(atk["id"]) == "pounce" \
		and _is_larger_host(String(best["species"]))
	if is_compy_latch:
		latch_t = float(atk["effect_dur"])
	elif String(atk["id"]) == "charge":
		player_stun_t = 0.0 # charge breaks a raptor's grip/pin
		_show_toast("CHARGE hit the %s!" % tst["name"])
	elif not is_raptor_latch:
		_show_toast("Your %s hit the %s!" % [String(atk["label"]).to_lower(), tst["name"]])
	var died := _hit_wild(best, atk, dmg_mult)
	if not died and is_compy_latch:
		_attach_player_latch(best, "compy")
	elif not died and is_raptor_latch:
		_attach_player_latch(best, "raptor")
	return true


## --- v0.6.2 raptor pounce-latch (Cat) -------------------------------
## Pounce landing on a LARGER dino (Para/Trike) attaches the raptor to
## its flank: position locked to the side, bite DoT ticks, stamina
## drains. Ends by jump-off, host bucking it off, or stamina empty.
## Compy-sized prey is pinned as before. GitHub grapple/state-machine
## addons evaluated (CREDITS.md); attachment is a small original state
## machine over the data-driven dino dictionaries.
func _latch_params() -> Dictionary:
	return Species.attack("raptor", 1)

func _is_larger_host(species: String) -> bool:
	return species in ["para", "trike", "carno"]

func player_latched() -> bool:
	return latch_active

func _flank_offset(host_species: String, host_scale: float, side: float) -> Vector3:
	var hst: Dictionary = Species.get_species(host_species)
	return Vector3(side * (float(hst["radius"]) * host_scale + 0.62), 0, 0)

## World flank position: host pos + right*side offset + slight forward.
func _flank_pos(host_pos: Vector3, host_yaw: float, host_species: String,
		host_scale: float, side: float, bob: float = 0.0) -> Vector3:
	var right := Vector3(cos(host_yaw), 0, -sin(host_yaw))
	var fwd := Vector3(-sin(host_yaw), 0, -cos(host_yaw))
	var off := _flank_offset(host_species, host_scale, side)
	var p := host_pos + right * off.x + fwd * 0.15
	p += right * side * sin(time_alive * 13.0) * 0.05 * bob
	p.y = host_pos.y + clampf(float(Species.get_species(host_species)["head_height"]) * host_scale * 0.42, 0.35, 1.25) \
		+ sin(time_alive * 11.0) * 0.05 * bob
	return p

func _side_from(attacker_pos: Vector3, host_pos: Vector3, host_yaw: float) -> float:
	var right := Vector3(cos(host_yaw), 0, -sin(host_yaw))
	return 1.0 if right.dot(attacker_pos - host_pos) >= 0.0 else -1.0

func _attach_player_latch(host: Dictionary, kind: String) -> void:
	latch_target = host
	latch_active = true
	latch_kind = kind
	latch_age = 0.0
	latch_dot_t = 0.45
	latch_buck_t = float(_latch_params()["latch_buck_interval"])
	latch_side = _side_from(player_pos, host["pos"], float(host["yaw"]))
	host["latched_by"] = int(host.get("latched_by", 0)) + 1
	if kind == "raptor":
		_apply_bleed_wild(host, Species.attack("raptor", 1), "raptor", 1.0, true)
	attack_t = maxf(attack_t, 0.55)
	attack_clip = "attack"
	_spawn_puff(host["pos"], Color(0.92, 0.82, 0.62, 0.42), 1.2)
	_show_toast("Latched onto the %s! POUNCE = JUMP OFF" % Species.get_species(host["species"])["name"])

func _detach_player_latch(reason: String) -> void:
	if not latch_active:
		return
	var host := latch_target
	var side := latch_side
	latch_active = false
	latch_kind = ""
	latch_target = {}
	latch_t = 0.0
	latch_active = false
	latch_kind = ""
	player_latched_by = {}
	shake_meter = 0.0
	if not host.is_empty():
		host["latched_by"] = maxi(0, int(host.get("latched_by", 1)) - 1)
		var right := Vector3(cos(float(host["yaw"])), 0, -sin(float(host["yaw"])))
		var fwd := Vector3(-sin(float(host["yaw"])), 0, -cos(float(host["yaw"])))
		match reason:
			"jump":
				player_vel = right * side * 7.0 + fwd * 2.0 + (host["vel"] as Vector3) * 0.5
				attack_motion_kind = "leap"
				attack_motion_t = 0.42
				_show_toast("You leap clear!")
			"buck":
				player_vel = right * side * 9.5 - fwd * 2.0
				player_stun_t = maxf(player_stun_t, 0.55)
				shake_amt = minf(shake_amt + 0.18, 0.30)
				_damage_player(Species.damage_taken(player_species, 4.0), host["pos"])
				_show_toast("Bucked off!")
			"exhausted":
				player_vel = right * side * 3.5
				player_stun_t = maxf(player_stun_t, 1.0)
				sprint_lockout = true
				_show_toast("Stamina gone — you fall off, exhausted!")
			"host_dead":
				player_vel = right * side * 4.0
				_show_toast("Your host goes down!")

## Host buck attempt against the latched player. force=true for tests.
func _latch_buck_attempt(force: bool = false) -> bool:
	if not latch_active or latch_target.is_empty():
		return false
	var host := latch_target
	host["buck_shake_t"] = 0.55
	host["anim_override"] = "attack"
	host["anim_override_t"] = 0.55
	_spawn_puff(host["pos"], Color(0.85, 0.75, 0.55, 0.42), 1.4)
	stamina = maxf(0.0, stamina - float(_latch_params()["latch_buck_drain"]))
	var hst: Dictionary = Species.get_species(host["species"])
	var chance := float(_latch_params()["latch_buck_chance"]) \
		+ float(_latch_params()["latch_buck_rise"]) * latch_age \
		+ float(hst.get("buck_bonus", 0.0))
	if force or rng.randf() < clampf(chance, 0.0, 0.65):
		_detach_player_latch("buck")
		return true
	_show_toast("The %s bucks — hold on!" % hst["name"])
	return false

func _pin_player_to_host() -> void:
	if not latch_active or latch_target.is_empty():
		return
	var host := latch_target
	player_pos = _flank_pos(host["pos"], float(host["yaw"]), host["species"],
		float(host["scale"]), latch_side, 1.0)
	player_y_smooth = player_pos.y
	player_vel = host["vel"]
	player_speed_now = (host["vel"] as Vector3).length()
	var to_host := Vector3(host["pos"].x - player_pos.x, 0, host["pos"].z - player_pos.z)
	if to_host.length() > 0.01:
		player_yaw = atan2(-to_host.x, -to_host.z) # facing into the body

func _update_player_latch(delta: float) -> void:
	if not latch_active:
		return
	if latch_target.is_empty() or float(latch_target.get("hp", 0.0)) <= 0.0:
		_detach_player_latch("host_dead")
		return
	latch_age += delta
	if latch_kind == "compy":
		latch_t = maxf(0.0, latch_t - delta)
		if latch_t <= 0.0:
			_detach_player_latch("jump")
			return
	else:
		# Raptor latch: stamina is the clock (Cat).
		stamina = maxf(0.0, stamina - float(_latch_params()["latch_drain"]) * delta)
		latch_dot_t -= delta
		if latch_dot_t <= 0.0:
			latch_dot_t = 0.5
			attack_t = maxf(attack_t, 0.40)
			attack_clip = "attack"
			var host := latch_target
			var dealt := Species.damage_taken(host["species"],
				float(_latch_params()["latch_dps"]) * 0.5
				* float(Species.STAGE_DAMAGE_MULT[stage_idx()]))
			host["hp"] = float(host["hp"]) - dealt
			_combat_feedback(host["parts"], host["pos"], dealt)
			if float(host["hp"]) <= 0.0:
				_detach_player_latch("host_dead")
				_kill_wild(host)
				return
		latch_buck_t -= delta
		if latch_buck_t <= 0.0:
			latch_buck_t = float(_latch_params()["latch_buck_interval"])
			if _latch_buck_attempt():
				return
		if stamina <= 0.0:
			_detach_player_latch("exhausted")
			return
	_pin_player_to_host()

## Wild raptor attaches to a larger host (wild dict) or the player.
func _attach_wild_latch(d: Dictionary, host: Dictionary, on_player: bool) -> void:
	d["latch_age"] = 0.0
	d["latch_dot_t"] = 0.45
	d["latch_buck_t"] = float(_latch_params()["latch_buck_interval"])
	d["state"] = "latched"
	if on_player:
		d["latch_on_player"] = true
		d["latch_host"] = {}
		d["latch_side"] = _side_from(d["pos"], player_pos, player_yaw)
		player_latched_by = d
		shake_meter = 0.0
		_show_toast("A raptor latched onto your side! Shake: mash SPRINT / attacks!")
	else:
		d["latch_on_player"] = false
		d["latch_host"] = host
		d["latch_side"] = _side_from(d["pos"], host["pos"], float(host["yaw"]))
		host["latched_by"] = int(host.get("latched_by", 0)) + 1
		if Vector2(host["pos"].x - player_pos.x, host["pos"].z - player_pos.z).length() < 60.0:
			_show_toast("A raptor latched onto the %s!" % Species.get_species(host["species"])["name"])
	d["anim_override"] = "attack"
	d["anim_override_t"] = 0.55
	_spawn_puff(d["pos"], Color(0.92, 0.82, 0.62, 0.42), 1.2)

func _detach_wild_latch(d: Dictionary, reason: String) -> void:
	var on_player := bool(d.get("latch_on_player", false))
	var host: Dictionary = d.get("latch_host", {})
	var side := float(d.get("latch_side", 1.0))
	var host_pos: Vector3 = player_pos if on_player else (host["pos"] if not host.is_empty() else d["pos"])
	var host_yaw := player_yaw if on_player else (float(host["yaw"]) if not host.is_empty() else float(d["yaw"]))
	if on_player:
		player_latched_by = {}
		shake_meter = 0.0
	elif not host.is_empty():
		host["latched_by"] = maxi(0, int(host.get("latched_by", 1)) - 1)
	d["latch_on_player"] = false
	d["latch_host"] = {}
	d["latch_cd"] = float(_latch_params()["latch_cd_after"]) if on_player else 12.0
	var right := Vector3(cos(host_yaw), 0, -sin(host_yaw))
	match reason:
		"buck", "shake":
			d["vel"] = right * side * 9.5
			d["stun_t"] = maxf(float(d["stun_t"]), 0.55)
			d["flee_t"] = maxf(float(d["flee_t"]), 3.0)
			d["hunt_t"] = -8.0
			if on_player:
				_show_toast("You shook the raptor off!")
		"exhausted":
			d["vel"] = right * side * 3.5
			d["stun_t"] = maxf(float(d["stun_t"]), 1.0)
			d["flee_t"] = maxf(float(d["flee_t"]), 4.0)
			d["hunt_t"] = -8.0
			if on_player:
				_show_toast("The raptor's stamina gives out — it falls off!")
	d["pos"] = host_pos + right * side * 2.2
	d["pos"].y = height_at(d["pos"].x, d["pos"].z)
	_place(d["parts"], d["pos"], float(d["yaw"]), float(d["scale"]))

## Host-player shake progress: attack mash + sprint hold.
func _player_shake(amount: float) -> void:
	if player_latched_by.is_empty():
		return
	shake_meter += amount
	var need := float(P().get("shake_need", 3.0))
	if shake_meter >= need:
		_detach_wild_latch(player_latched_by, "shake")

## Tick a latched wild raptor. Returns true if handled (skip AI).
func _update_wild_latch(d: Dictionary, delta: float) -> bool:
	var on_player := bool(d.get("latch_on_player", false))
	var host: Dictionary = d.get("latch_host", {})
	if not on_player and host.is_empty():
		return false
	if float(d["hp"]) <= 0.0 or float(d["flee_t"]) > 0.0:
		_detach_wild_latch(d, "buck")
		return true
	if on_player and (dead_t > 0.0 or not started):
		_detach_wild_latch(d, "buck")
		return true
	if not on_player and float(host.get("hp", 0.0)) <= 0.0:
		_detach_wild_latch(d, "exhausted")
		return true
	d["latch_age"] = float(d["latch_age"]) + delta
	d["stamina"] = maxf(0.0, float(d["stamina"]) - float(_latch_params()["latch_drain"]) * delta)
	var host_pos: Vector3 = player_pos if on_player else host["pos"]
	var host_yaw := player_yaw if on_player else float(host["yaw"])
	var host_species := player_species if on_player else String(host["species"])
	var host_scale := player_scale() if on_player else float(host["scale"])
	# Bite DoT ticks.
	d["latch_dot_t"] = float(d["latch_dot_t"]) - delta
	if float(d["latch_dot_t"]) <= 0.0:
		d["latch_dot_t"] = 0.5
		d["anim_override"] = "attack"
		d["anim_override_t"] = 0.45
		var dealt := Species.damage_taken(host_species, float(_latch_params()["latch_dps"]) * 0.5)
		if on_player:
			_damage_player(dealt, d["pos"])
		else:
			host["hp"] = float(host["hp"]) - dealt
			_combat_feedback(host["parts"], host["pos"], dealt)
	# Host bucks: rising chance; player host also shakes actively.
	d["latch_buck_t"] = float(d["latch_buck_t"]) - delta
	if float(d["latch_buck_t"]) <= 0.0:
		d["latch_buck_t"] = float(_latch_params()["latch_buck_interval"])
		if on_player:
			shake_meter += 0.55 # auto-buck progress even if passive
			shake_amt = minf(shake_amt + 0.10, 0.28)
			if shake_meter >= float(P().get("shake_need", 3.0)):
				_detach_wild_latch(d, "shake")
				return true
			_show_toast("Shake! Mash SPRINT / attacks!")
		else:
			host["buck_shake_t"] = 0.55
			host["anim_override"] = "attack"
			host["anim_override_t"] = 0.55
			d["stamina"] = maxf(0.0, float(d["stamina"]) - float(_latch_params()["latch_buck_drain"]))
			var hst: Dictionary = Species.get_species(host_species)
			var chance := float(_latch_params()["latch_buck_chance"]) \
				+ float(_latch_params()["latch_buck_rise"]) * float(d["latch_age"]) \
				+ float(hst.get("buck_bonus", 0.0))
			if rng.randf() < clampf(chance, 0.0, 0.65):
				_detach_wild_latch(d, "buck")
				return true
	if float(d["stamina"]) <= 0.0:
		_detach_wild_latch(d, "exhausted")
		return true
	# Pin to flank, facing into the body.
	d["pos"] = _flank_pos(host_pos, host_yaw, host_species, host_scale, float(d["latch_side"]), 1.0)
	d["vel"] = player_vel if on_player else host["vel"]
	d["speed_now"] = (d["vel"] as Vector3).length()
	var to_host := Vector3(host_pos.x - d["pos"].x, 0, host_pos.z - d["pos"].z)
	if to_host.length() > 0.01:
		d["yaw"] = atan2(-to_host.x, -to_host.z)
	d["state"] = "latched"
	_place(d["parts"], d["pos"], float(d["yaw"]), float(d["scale"]))
	if d["parts"].get("anim") != null:
		DinoModel.update_anim(d["parts"], float(d["speed_now"]), delta,
			Vector2(player_pos.x - d["pos"].x, player_pos.z - d["pos"].z).length(), "attack")
	return true

## Legacy entry point (keyboard Space/F, old debug calls): default bite.
func try_bite() -> bool:
	return try_attack(0)

## A wild dino dies: meat carcass where it fell, individual respawns
## far away at full stats so the ecosystem total holds (v0.5.0).
func _kill_wild(d: Dictionary) -> void:
	_spawn_meat(d["pos"], String(d["species"]))
	var st: Dictionary = Species.get_species(d["species"])
	var p := _scatter_pos(120, 185, 10)
	d["pos"] = p
	d["target"] = p
	d["hp"] = float(st["hp"])
	d["hunger"] = float(st["hunger_cap"]) * 0.8
	d["thirst"] = float(st["thirst_cap"]) * 0.8
	d["stamina"] = float(st["stamina_pool"])
	d["vel"] = Vector3.ZERO
	d["flee_t"] = 0.0
	d["stun_t"] = 0.0
	d["slow_t"] = 0.0
	d["bleed_t"] = 0.0
	d["bleed_dps"] = 0.0
	d["bleed_stacks"] = 0
	d["resting"] = false
	d["latch_t"] = 0.0
	d["startle_t"] = 0.0
	d["hunt_t"] = 0.0
	if bool(d.get("latch_on_player", false)):
		player_latched_by = {}
		shake_meter = 0.0
	if not (d.get("latch_host", {}) as Dictionary).is_empty():
		var lh: Dictionary = d["latch_host"]
		lh["latched_by"] = maxi(0, int(lh.get("latched_by", 1)) - 1)
	d["latch_host"] = {}
	d["latch_on_player"] = false
	d["latched_by"] = 0
	d["latch_cd"] = 0.0
	d["state"] = "graze"
	_place(d["parts"], p, float(d["yaw"]), float(d["scale"]))

const MEAT_AMOUNT := {"compy": 38.0, "para": 75.0, "trike": 115.0, "raptor": 55.0, "carno": 95.0, "omni": 45.0}

func _spawn_meat(pos: Vector3, species: String) -> void:
	if not meat_pool.is_empty():
		var pooled: MeshInstance3D = meat_pool.pop_back()
		var p_amount := float(MEAT_AMOUNT.get(species, 40.0))
		var p_scl := clampf(p_amount / 38.0, 0.8, 2.2)
		pooled.visible = true
		pooled.scale = Vector3(1.5, 0.55, 1.1) * p_scl
		pooled.position = Vector3(pos.x, height_at(pos.x, pos.z) + 0.22 * p_scl, pos.z)
		meats.append({"pos": pooled.position, "amount": p_amount, "species": species,
			"node": pooled, "t": 150.0, "scl": p_scl})
		return
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 1.0
	sm.radial_segments = 12
	sm.rings = 6
	mi.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.42, 0.13, 0.11)
	mat.roughness = 0.65
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var amount := float(MEAT_AMOUNT.get(species, 40.0))
	var scl := clampf(amount / 38.0, 0.8, 2.2)
	mi.scale = Vector3(1.5, 0.55, 1.1) * scl
	mi.position = Vector3(pos.x, height_at(pos.x, pos.z) + 0.22 * scl, pos.z)
	add_child(mi)
	meats.append({"pos": mi.position, "amount": amount, "species": species,
		"node": mi, "t": 150.0, "scl": scl})

func _nearest_meat() -> Dictionary:
	var best: Dictionary = {}
	var best_d := 1e9
	for m in meats:
		var d := Vector2(m["pos"].x - player_pos.x, m["pos"].z - player_pos.z).length()
		if d < best_d:
			best_d = d
			best = m
	return best

func _nearest_meat_dist() -> float:
	var m := _nearest_meat()
	if m.is_empty():
		return 1e9
	return Vector2(m["pos"].x - player_pos.x, m["pos"].z - player_pos.z).length()

func try_eat_drink() -> void:
	if player_resting:
		_wake_from_rest("You get up")
		return
	if not started or dead_t > 0.0 or eat_cd > 0.0:
		return
	eat_cd = 0.35
	if _near_water(player_pos):
		thirst = thirst_cap()
		graze_amt = 1.0
		_show_toast("Drinking…")
		return
	if player_species == "omni" and _nearest_meat_dist() < 4.6:
		_eat_meat(_nearest_meat()) # omnivore: meat when it's there
		return
	if is_carnivore():
		# Carnivore diet: meat from kills only, never ferns.
		var meat := _nearest_meat()
		if meat.is_empty() or _nearest_meat_dist() >= 4.6:
			_show_toast("No meat — hunt! BITE a compy")
			return
		_eat_meat(meat)
		return
	var best: Dictionary = {}
	var best_d := 4.6
	for f in ferns:
		if float(f["amount"]) < 0.35:
			continue
		var d := Vector2(f["pos"].x - player_pos.x, f["pos"].z - player_pos.z).length()
		if d < best_d:
			best_d = d
			best = f
	if best.is_empty():
		_show_toast("No ferns in reach")
		return
	_eat_fern(best)

func _gain_growth(amount: float) -> void:
	var before := stage_idx()
	growth = minf(300.0, growth + amount)
	if stage_idx() > before:
		_show_toast("You grew into a %s!" % stage_name())
		hp = minf(hp_max(), hp + 25.0)

func _eat_meat(meat: Dictionary) -> void:
	var bite := minf(float(meat["amount"]), float(P()["meat_nutrition"]))
	meat["amount"] = float(meat["amount"]) - bite
	hunger = minf(hunger_cap(), hunger + bite)
	graze_amt = 1.0
	_gain_growth(24.0 * float(P()["growth_rate"]))
	if float(meat["amount"]) <= 0.5:
		(meat["node"] as Node3D).visible = false
		meat_pool.append(meat["node"])
		meats.erase(meat)
		_show_toast("Carcass picked clean")
	else:
		var k := clampf(float(meat["amount"]) / 38.0, 0.5, 2.2)
		(meat["node"] as Node3D).scale = Vector3(1.5, 0.55, 1.1) * k
		_show_toast("Feeding…")

func _eat_fern(f: Dictionary) -> void:
	f["amount"] = maxf(0.0, float(f["amount"]) - 0.55)
	_fern_transform(int(f["idx"]))
	hunger = minf(hunger_cap(), hunger + float(P()["fern_nutrition"]))
	graze_amt = 1.0
	_gain_growth(22.0 * float(P()["growth_rate"]))

func debug_force_eat() -> void:
	# Verification helper: eat through the real diet path (fern or meat).
	if is_carnivore():
		if meats.is_empty():
			_spawn_meat(player_pos + Vector3(1.5, 0, 0), "compy")
		_eat_meat(_nearest_meat())
		return
	var best: Dictionary = {}
	var best_d := 1e9
	for f in ferns:
		var d := Vector2(f["pos"].x - player_pos.x, f["pos"].z - player_pos.z).length()
		if d < best_d:
			best_d = d
			best = f
	if not best.is_empty():
		best["amount"] = 1.0
		_eat_fern(best)

func debug_state() -> Dictionary:
	var counts := {}
	for d in wild:
		counts[d["species"]] = int(counts.get(d["species"], 0)) + 1
	return {
		"started": started, "player_pos": player_pos, "hp": hp, "hunger": hunger,
		"thirst": thirst, "growth": growth, "stage": stage_name(),
		"wild_total": wild.size(), "counts": counts, "ferns": ferns.size(),
		"day": day, "day_t": day_t, "version": "0.9.0",
		"player_species": player_species, "selected_species": selected_species,
		"diet": P()["diet"], "meats": meats.size(),
		"hp_max": hp_max(), "hunger_cap": hunger_cap(), "thirst_cap": thirst_cap(),
		"stamina": stamina, "stamina_pool": stamina_pool(),
		"bite_cd": bite_cd, "attack_cds": attack_cds.duplicate(),
		"attack_kit": P()["attacks"].map(func(a): return a["label"]),
		"attack_t": attack_t, "last_sound_hook": last_sound_hook,
		"look_sens": look_sens,
		"sprint_held": overlay.sprint_held if overlay != null else false,
		"joy_vec": overlay.joy_vec if overlay != null else Vector2.ZERO,
	}

## Verification v0.6.0: blend weights, hitstop/flash/shake/buffer hooks.
func debug_combat_checks() -> Dictionary:
	var r := {}
	# Blend weights across the speed range: sum to 1, idle->walk->run.
	var w0 := DinoModel.blend_weights(0.0)
	var w2 := DinoModel.blend_weights(2.0)
	var w6 := DinoModel.blend_weights(6.0)
	r["blend_idle_at_rest"] = float(w0["idle"])
	r["blend_walk_mid"] = float(w2["walk"])
	r["blend_run_fast"] = float(w6["run"])
	r["blend_sums_ok"] = true
	for w in [w0, w2, w6]:
		if absf(float(w["idle"]) + float(w["walk"]) + float(w["run"]) - 1.0) > 0.001:
			r["blend_sums_ok"] = false
	# Heavy feedback sets hitstop + shake + flash on the victim.
	hitstop_t = 0.0
	shake_amt = 0.0
	var victim: Dictionary = wild[0]["parts"] if not wild.is_empty() else {}
	_combat_feedback(victim, player_pos, 20.0)
	r["hitstop_set"] = hitstop_t > 0.0
	r["shake_set"] = shake_amt > 0.0
	r["flash_set"] = float(victim.get("flash_t", 0.0)) > 0.0
	r["puffs_active"] = puffs.size() > 0
	hitstop_t = 0.0
	shake_amt = 0.0
	# Player damage sets direction indicator + flash.
	var hp_before := hp
	_damage_player(5.0, player_pos + Vector3(5, 0, 0))
	r["dmg_dir_set"] = dmg_dir_t > 0.0
	r["player_hp_dropped"] = hp < hp_before
	hp = hp_before
	dmg_dir_t = 0.0
	# Input buffer: press during late lockout queues, then fires.
	attack_cds = [0.0, 0.0, 0.0]
	attack_lock_t = 0.10
	buffered_slot = -1
	var refused := not try_attack(0)
	r["buffer_queued"] = refused and buffered_slot == 0
	attack_lock_t = 0.0
	_update_player(0.016)
	r["buffer_fired"] = buffered_slot == -1 and float(attack_cds[0]) > 0.0
	attack_cds = [0.0, 0.0, 0.0]
	attack_lock_t = 0.0
	attack_t = 0.0
	r["sane"] = bool(r["blend_sums_ok"]) and float(w0["idle"]) > 0.95 \
		and float(w2["walk"]) > 0.5 and float(w6["run"]) > 0.9 \
		and bool(r["hitstop_set"]) and bool(r["shake_set"]) \
		and bool(r["flash_set"]) and bool(r["dmg_dir_set"]) \
		and bool(r["buffer_queued"]) and bool(r["buffer_fired"])
	return r


## Verification v0.6.2: raptor pounce-latch. Player latch onto trike
## (attach/offset/drain/DoT/jump-off), buck-off, stamina-out, compy
## pin (no latch), wild raptor latched on player + shake-off.
func debug_latch_checks() -> Dictionary:
	var r := {}
	var sane := true
	var params := _latch_params()
	r["params"] = {"drain": params["latch_drain"], "dps": params["latch_dps"],
		"buck_interval": params["latch_buck_interval"]}
	# --- Player raptor latches a trike ---
	debug_start_as("raptor")
	growth = 200.0 # adult
	var trike: Dictionary = {}
	var compy: Dictionary = {}
	for d in wild:
		if d["species"] == "trike" and trike.is_empty():
			trike = d
		if d["species"] == "compy" and compy.is_empty():
			compy = d
	var facing := Vector3(-sin(player_yaw), 0, -cos(player_yaw))
	trike["pos"] = player_pos + facing * 4.0
	trike["pos"].y = height_at(trike["pos"].x, trike["pos"].z)
	trike["yaw"] = player_yaw
	trike["hp"] = float(Species.get_species("trike")["hp"])
	attack_cds = [0.0, 0.0, 0.0]
	attack_lock_t = 0.0
	stamina = stamina_pool()
	var fired := try_attack(1)
	r["pounce_fired"] = fired
	r["latched"] = latch_active and latch_target == trike and latch_kind == "raptor"
	_pin_player_to_host()
	var flank_d := Vector2(player_pos.x - trike["pos"].x, player_pos.z - trike["pos"].z).length()
	r["flank_dist"] = flank_d
	r["flank_ok"] = flank_d > 0.8 and flank_d < 2.6 and player_pos.y > float(trike["pos"].y)
	# Drain + DoT over 1s of latch ticks (buck timer pushed out).
	latch_buck_t = 99.0
	var stam0 := stamina
	var hp0 := float(trike["hp"])
	_update_player_latch(0.5)
	_update_player_latch(0.5)
	r["stam_drained_1s"] = stam0 - stamina
	r["drain_ok"] = absf((stam0 - stamina) - float(params["latch_drain"])) < 0.6
	r["dot_dealt_1s"] = hp0 - float(trike["hp"])
	r["dot_ok"] = (hp0 - float(trike["hp"])) > 1.5 # armour-reduced trike DoT
	# Jump off via attack button.
	var jumped := try_attack(1)
	r["jump_off"] = jumped and not latch_active
	# --- Buck off ---
	trike["pos"] = player_pos + Vector3(-sin(player_yaw), 0, -cos(player_yaw)) * 4.0
	_attach_player_latch(trike, "raptor")
	stamina = stamina_pool()
	var bucked := _latch_buck_attempt(true)
	r["buck_off"] = bucked and not latch_active and player_stun_t > 0.0
	player_stun_t = 0.0
	# --- Stamina out ---
	_attach_player_latch(trike, "raptor")
	stamina = 2.0
	latch_buck_t = 99.0
	_update_player_latch(0.5)
	r["exhausted_off"] = not latch_active and sprint_lockout and player_stun_t > 0.0
	player_stun_t = 0.0
	sprint_lockout = false
	# --- Compy prey: pin, no latch ---
	compy["pos"] = player_pos + Vector3(-sin(player_yaw), 0, -cos(player_yaw)) * 3.0
	compy["pos"].y = height_at(compy["pos"].x, compy["pos"].z)
	compy["hp"] = float(Species.get_species("compy")["hp"])
	attack_cds = [0.0, 0.0, 0.0]
	attack_lock_t = 0.0
	stamina = stamina_pool()
	try_attack(1)
	r["compy_no_latch"] = not latch_active
	# --- Wild raptor latched on Para player + shake-off ---
	debug_start_as("para")
	growth = 200.0
	var raptor: Dictionary = {}
	for d in wild:
		if d["species"] == "raptor":
			raptor = d
			break
	raptor["pos"] = player_pos + Vector3(2.0, 0, 0)
	raptor["stamina"] = float(Species.get_species("raptor")["stamina_pool"])
	_attach_wild_latch(raptor, {}, true)
	r["wild_latched_on_player"] = not player_latched_by.is_empty()
	var php0 := hp
	raptor["latch_buck_t"] = 99.0
	_update_wild_latch(raptor, 0.5)
	_update_wild_latch(raptor, 0.5)
	r["player_dot_taken"] = php0 - hp
	r["player_dot_ok"] = hp < php0
	r["wild_flank_ok"] = Vector2(raptor["pos"].x - player_pos.x,
		raptor["pos"].z - player_pos.z).length() < 2.6
	# Mash attacks to shake off (need 3.0 as para).
	attack_cds = [0.0, 0.0, 0.0]
	attack_lock_t = 0.0
	stamina = stamina_pool()
	try_attack(0)
	attack_cds = [0.0, 0.0, 0.0]
	attack_lock_t = 0.0
	try_attack(0)
	attack_cds = [0.0, 0.0, 0.0]
	attack_lock_t = 0.0
	try_attack(0)
	r["shake_off"] = player_latched_by.is_empty() and float(raptor["latch_cd"]) > 0.0
	# Balance: one full latch cannot solo a trike; para hatchling at risk.
	var max_latch_s := (float(Species.get_species("raptor")["stamina_pool"]) - float(params["stamina"])) / float(params["latch_drain"])
	var trike_total := Species.damage_taken("trike", float(params["damage"])) + Species.damage_taken("trike", float(params["latch_dps"]) * max_latch_s)
	var para_hatch_total := Species.damage_taken("para", float(params["damage"])) + Species.damage_taken("para", float(params["latch_dps"]) * max_latch_s)
	r["balance"] = {"max_latch_s": max_latch_s, "trike_total_one_latch": trike_total,
		"trike_hp": float(Species.get_species("trike")["hp"]),
		"para_hatchling_total": para_hatch_total,
		"para_hatchling_hp": float(Species.get_species("para")["hp"]) * 0.70}
	sane = sane and bool(r["latched"]) and bool(r["flank_ok"]) and bool(r["drain_ok"]) \
		and bool(r["dot_ok"]) and bool(r["jump_off"]) and bool(r["buck_off"]) \
		and bool(r["exhausted_off"]) and bool(r["compy_no_latch"]) \
		and bool(r["wild_latched_on_player"]) and bool(r["player_dot_ok"]) \
		and bool(r["wild_flank_ok"]) and bool(r["shake_off"]) \
		and trike_total < float(Species.get_species("trike")["hp"]) * 0.25 \
		and para_hatch_total > float(Species.get_species("para")["hp"]) * 0.70 * 0.55
	r["sane"] = sane
	debug_start_as("para")
	return r

## Verification v0.6.1: raptor speed + trike herd defence.
## Pure mode thresholds + live AI: trike stands/faces/advances vs a
## wild raptor and vs a raptor player, herd mate joins a trike
## player, wounded/overwhelmed trikes flee. Restores Para after.
func debug_defence_checks() -> Dictionary:
	var r := {}
	var sane := true
	# Speed table assertions (Cat: trike must not outrun raptor).
	r["raptor_cruise"] = float(Species.get_species("raptor")["top_speed"])
	r["raptor_sprint"] = Species.sprint_top("raptor")
	r["trike_sprint"] = Species.sprint_top("trike")
	r["para_adult_sprint"] = Species.sprint_top("para")
	r["cruise_beats_trike_sprint"] = float(r["raptor_cruise"]) > float(r["trike_sprint"])
	r["chase_trike_30m"] = _chase_sim("raptor", "trike", 1.0, 30.0)
	r["chase_hatchling_18m"] = _chase_sim("raptor", "para", float(Species.STAGE_SPEED_MULT[0]), 18.0)
	r["chase_adult_25m"] = _chase_sim("raptor", "para", 1.0, 25.0)
	r["chase_compy_14m"] = _chase_sim("raptor", "compy", 1.0, 14.0, 0.94)
	sane = sane and bool(r["cruise_beats_trike_sprint"]) \
		and bool(r["chase_trike_30m"]["caught"]) \
		and bool(r["chase_hatchling_18m"]["caught"]) \
		and not bool(r["chase_adult_25m"]["caught"]) \
		and bool(r["chase_compy_14m"]["caught"])
	# Pure mode thresholds on a probe trike.
	var probe := {"hp": 260.0, "scale": 1.0}
	r["mode_far"] = _trike_defence_mode(probe, 40.0, 1, 3)
	r["mode_defend_25m"] = _trike_defence_mode(probe, 25.0, 1, 3)
	r["mode_hostile_12m"] = _trike_defence_mode(probe, 12.0, 1, 3)
	r["mode_young_defends"] = _trike_defence_mode({"hp": 260.0, "scale": 0.7}, 12.0, 1, 3)
	r["mode_wounded_flees"] = _trike_defence_mode({"hp": 50.0, "scale": 1.0}, 12.0, 1, 3)
	r["mode_overwhelmed_flees"] = _trike_defence_mode(probe, 12.0, 4, 2)
	r["mode_pack_vs_herd_stands"] = _trike_defence_mode(probe, 12.0, 4, 6)
	sane = sane and r["mode_far"] == "none" and r["mode_defend_25m"] == "defend" \
		and r["mode_hostile_12m"] == "hostile" and r["mode_young_defends"] == "defend" \
		and r["mode_wounded_flees"] == "flee" and r["mode_overwhelmed_flees"] == "flee" \
		and r["mode_pack_vs_herd_stands"] == "hostile"
	# Live AI scenario helper: park everything far away, then place
	# the actors. Player species set per scenario.
	var park := func() -> void:
		var i := 0
		for d in wild:
			d["pos"] = Vector3(-150.0 + float(i % 8) * 6.0, 0, 150.0 - float(i) / 8.0 * 6.0)
			d["pos"].y = height_at(d["pos"].x, d["pos"].z)
			d["vel"] = Vector3.ZERO
			d["state"] = "graze"
			d["flee_t"] = 0.0
			d["defend_anchor"] = Vector3.INF
			d["face_yaw"] = -999.0
			d["hp"] = float(Species.get_species(d["species"])["hp"])
			i += 1
	var first_of := func(sp: String) -> Dictionary:
		for d in wild:
			if d["species"] == sp:
				return d
		return {}
	var facing_dot := func(d: Dictionary, at: Vector3) -> float:
		var f := Vector2(-sin(float(d["yaw"])), -cos(float(d["yaw"])))
		var to := Vector2(at.x - d["pos"].x, at.z - d["pos"].z).normalized()
		return f.dot(to)
	# A) Wild trike vs wild raptor 12m: hostile, faces it, no flee.
	debug_start_as("para")
	park.call()
	player_pos = Vector3(0, height_at(0, 45), 45) # within toast range, outside raptor aggro
	var trike_a: Dictionary = first_of.call("trike")
	var raptor_a: Dictionary = first_of.call("raptor")
	trike_a["pos"] = Vector3(0, height_at(0, 0), 0)
	trike_a["scale"] = 1.05
	trike_a["yaw"] = 0.0 # facing -Z; raptor placed at +X: must turn
	raptor_a["pos"] = Vector3(12, height_at(12, 0), 0)
	raptor_a["hunger"] = float(Species.get_species("raptor")["hunger_cap"])
	herd_toast_cd = 0.0
	toast = ""
	var dist0 := Vector2(raptor_a["pos"].x - trike_a["pos"].x,
		raptor_a["pos"].z - trike_a["pos"].z).length()
	_update_wild(1.0 / 30.0)
	r["herd_toast"] = toast # capture before stomp/gore toasts overwrite
	for step in 44:
		_update_wild(1.0 / 30.0)
	r["wild_trike_state"] = trike_a["state"]
	r["wild_trike_facing_dot"] = facing_dot.call(trike_a, raptor_a["pos"])
	r["wild_trike_closed_in"] = Vector2(raptor_a["pos"].x - trike_a["pos"].x,
		raptor_a["pos"].z - trike_a["pos"].z).length() < dist0
	sane = sane and String(trike_a["state"]) in ["defend", "hostile"] \
		and float(r["wild_trike_facing_dot"]) > 0.6 \
		and bool(r["wild_trike_closed_in"]) \
		and String(r["herd_toast"]).contains("herd turns to face")
	# B) Wounded trike (20% HP) flees the same raptor.
	park.call()
	trike_a = first_of.call("trike")
	raptor_a = first_of.call("raptor")
	trike_a["pos"] = Vector3(0, height_at(0, 0), 0)
	trike_a["hp"] = float(Species.get_species("trike")["hp"]) * 0.20
	raptor_a["pos"] = Vector3(12, height_at(12, 0), 0)
	_update_wild(1.0 / 30.0)
	r["wounded_trike_state"] = trike_a["state"]
	sane = sane and String(trike_a["state"]) == "flee"
	# C) Raptor player: trike stands hostile and faces the player.
	debug_start_as("raptor")
	park.call()
	player_pos = Vector3(12, height_at(12, 0), 0)
	trike_a = first_of.call("trike")
	trike_a["pos"] = Vector3(0, height_at(0, 0), 0)
	trike_a["scale"] = 1.05
	trike_a["yaw"] = 0.0
	for step in 30:
		_update_wild(1.0 / 30.0)
	r["vs_raptor_player_state"] = trike_a["state"]
	r["vs_raptor_player_facing"] = facing_dot.call(trike_a, player_pos)
	sane = sane and String(trike_a["state"]) in ["defend", "hostile"] \
		and float(r["vs_raptor_player_facing"]) > 0.6
	# D) Trike player: herd mate joins defence vs raptor near player.
	debug_start_as("trike")
	park.call()
	player_pos = Vector3(0, height_at(0, 0), 0)
	var mate: Dictionary = first_of.call("trike")
	mate["pos"] = Vector3(-14, height_at(-14, 6), 6)
	mate["scale"] = 1.05
	raptor_a = first_of.call("raptor")
	raptor_a["pos"] = Vector3(14, height_at(14, 0), 0)
	raptor_a["hunger"] = float(Species.get_species("raptor")["hunger_cap"])
	for step in 30:
		_update_wild(1.0 / 30.0)
	r["herd_mate_state"] = mate["state"]
	sane = sane and String(mate["state"]) in ["defend", "hostile"]
	r["sane"] = sane
	debug_start_as("para")
	_rebalance_wild()
	return r

## Verification: control directions + tree grounding, as numbers.
func debug_checks() -> Dictionary:
	var fwd := Vector3(-sin(cam_yaw), 0, -cos(cam_yaw))
	var right := Vector3(cos(cam_yaw), 0, -sin(cam_yaw))
	var dirs := {}
	for dir_name in ["up", "down", "left", "right"]:
		var inp: Vector2 = {"up": Vector2(0, -1), "down": Vector2(0, 1),
			"left": Vector2(-1, 0), "right": Vector2(1, 0)}[dir_name]
		var y := input_move_yaw(inp)
		var dir := Vector3(-sin(y), 0, -cos(y))
		dirs[dir_name] = {"dot_fwd": dir.dot(fwd), "dot_right": dir.dot(right)}
	# Orbit (FPS-style look): drag right must DECREASE cam_yaw (view turns right).
	# v0.3.5: 40px at sens 1.0, reference short edge -> -40*0.0025 = -0.100
	# (was -0.208 at the old 0.0052). Pin sens so a persisted user value
	# can't skew the assertion; restore after.
	var sens_before := look_sens
	look_sens = 1.0
	var size_before := get_tree().root.size
	get_tree().root.size = Vector2i(915, 412) # short edge 412 => dpi_scale 1.0
	var yaw_before := cam_yaw_target
	orbit_camera(Vector2(40, 0))
	var orbit_delta := cam_yaw_target - yaw_before
	cam_yaw_target = yaw_before
	get_tree().root.size = size_before
	look_sens = sens_before
	# Tree grounding: trunk bottom vs analytic terrain height at same XZ.
	# Expect about -0.35 (sunk); anything > 0 is floating.
	var worst := -1e9
	var floating := 0
	for t in tree_debug:
		var gap: float = float(t["bottom"]) - height_at(float(t["x"]), float(t["z"]))
		worst = maxf(worst, gap)
		if gap > 0.01:
			floating += 1
	var spawn_h := height_at(24.0, 30.0)
	return {"controls": dirs, "orbit_drag_right_yaw_delta": orbit_delta,
		"look_sens": look_sens, "look_base_x": LOOK_BASE_X, "look_base_y": LOOK_BASE_Y,
		"terrain_aabb": str(terrain_mi.custom_aabb) if terrain_mi != null else "none",
		"terrain_cull_disabled": terrain_mi != null and terrain_mi.material_override is ShaderMaterial,
		"spawn_pos": Vector3(24, spawn_h, 30), "spawn_height": spawn_h,
		"spawn_above_water_m": spawn_h - WATER_Y,
		"player_y": player_pos.y, "player_ground_h": height_at(player_pos.x, player_pos.z),
		"cam_y": cam.position.y if cam != null else -999.0,
		"cam_ground_h": height_at(cam.position.x, cam.position.z) if cam != null else -999.0,
		"hp": hp,
		"trees_checked": tree_debug.size(), "trees_floating": floating,
		"worst_trunk_gap_m": worst, "fog_density": env.environment.fog_density,
		"ambient_energy": env.environment.ambient_light_energy,
		"cam_dist": cam_dist, "stage_scale": player_scale()}

## Verification: v0.5.5 tail-tip camera — distance/height per
## species x stage vs body metrics, floor intact, orbit sign kept.
func debug_camera_checks() -> Dictionary:
	var save_species := player_species
	var save_growth := growth
	var per := {}
	var sane := true
	for sp in Species.ORDER:
		player_species = sp
		per[sp] = {}
		for stage in 4:
			growth = float(stage) * GROWTH_PER_STAGE + 1.0
			var m := camera_metrics()
			per[sp][STAGES[stage]] = m
			# Anchored just past the tail tip, not metres behind it.
			sane = sane and float(m["dist"]) > float(m["tail_offset"])
			sane = sane and float(m["dist"]) < float(m["tail_offset"]) + 1.15
			# A little over head height at default pitch.
			sane = sane and float(m["height_ratio"]) > 1.05
			sane = sane and float(m["height_ratio"]) < 1.50
	# Species ordering at Adult: compy closest/lowest, trike furthest.
	var adult := func(sp: String) -> Dictionary: return per[sp]["Adult"]
	sane = sane and float(adult.call("compy")["dist"]) < float(adult.call("raptor")["dist"])
	sane = sane and float(adult.call("raptor")["dist"]) < float(adult.call("para")["dist"])
	sane = sane and float(adult.call("para")["dist"]) <= float(adult.call("trike")["dist"]) + 0.35
	sane = sane and float(adult.call("compy")["cam_height_default_pitch"]) < float(adult.call("trike")["cam_height_default_pitch"])
	player_species = save_species
	growth = save_growth
	_update_camera(0.0)
	var floor_ok := cam.position.y >= height_at(cam.position.x, cam.position.z) + 0.35
	return {"per_species_stage": per, "floor_ok": floor_ok,
		"cam_near": cam.near, "default_pitch": 0.30,
		"sane": sane and floor_ok and cam.near <= 0.06}

## Verification: v0.4.0 terrain — mesh vertices match height_at,
## splat weights sane, shoreline crossing, slope budget, spawn safe.
func debug_terrain_checks() -> Dictionary:
	var mesh: ArrayMesh = terrain_mi.mesh
	var arrays := mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var cols: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var max_err := 0.0
	var weight_err := 0.0
	var layer_totals := Vector4.ZERO
	var step := 997 # prime stride sample across the whole grid
	var i := 0
	while i < verts.size():
		var v := verts[i]
		max_err = maxf(max_err, absf(v.y - height_at(v.x, v.z)))
		var c := cols[i]
		weight_err = maxf(weight_err, absf(c.r + c.g + c.b + c.a - 1.0))
		layer_totals += Vector4(c.r, c.g, c.b, c.a)
		i += step
	var samples := float(verts.size()) / float(step) + 1.0
	# Shoreline: height crossing WATER_Y heading south from lake centre
	var shore_ld := -1.0
	var prev_h := height_at(LAKE_C.x, LAKE_C.z)
	for k in range(1, 120):
		var hh := height_at(LAKE_C.x, LAKE_C.z + float(k))
		if prev_h < WATER_Y and hh >= WATER_Y:
			shore_ld = float(k)
			break
		prev_h = hh
	# Slope budget in playable area (gradient magnitude, sampled)
	var max_grad := 0.0
	var steep := 0
	var total := 0
	for gx in range(-165, 166, 5):
		for gz in range(-165, 166, 5):
			if Vector2(gx, gz).length() > 168.0:
				continue
			var g := Vector2(height_at(gx + 1.5, gz) - height_at(gx - 1.5, gz),
				height_at(gx, gz + 1.5) - height_at(gx, gz - 1.5)).length() / 3.0
			max_grad = maxf(max_grad, g)
			if g > 0.85:
				steep += 1
			total += 1
	return {"verts": verts.size(), "tris": (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3.0,
		"mesh_vs_height_at_max_err_m": max_err,
		"splat_weight_sum_max_err": weight_err,
		"layer_avg_grass_dirt_rock_sand": layer_totals / samples,
		"shore_crossing_ld_m": shore_ld, "water_y": WATER_Y,
		"lake_centre_h": height_at(LAKE_C.x, LAKE_C.z),
		"spawn_h": height_at(24.0, 30.0),
		"max_grad_playable": max_grad,
		"steep_frac_playable": float(steep) / float(maxi(total, 1)),
		"shader_material": terrain_mi.material_override is ShaderMaterial}

## Verification: v0.4.1 shoreline — baked water depth matches
## height_at, alpha model fades at the waterline, sand dominates the
## shore band and yields to grass inland, river banks likewise.
func debug_shore_checks() -> Dictionary:
	# Baked depth on the lake mesh vs analytic truth
	var arrays: Array = (water_mi.mesh as ArrayMesh).surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var cols: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var depth_err := 0.0
	for i in verts.size():
		var baked := cols[i].r * 4.5 - 0.5
		var truth := clampf(WATER_Y - height_at(verts[i].x, verts[i].z), -0.5, 4.0)
		depth_err = maxf(depth_err, absf(baked - truth))
	# South-shore transect: depth, modelled alpha (mirrors shader),
	# splat sand/grass weights at each radius
	var transect := {}
	var alpha_at := {}
	for ld in [45.0, 55.0, 60.0, 63.0, 66.0, 72.0, 82.0, 95.0]:
		var x: float = LAKE_C.x
		var z: float = LAKE_C.z + float(ld)
		var h := height_at(x, z)
		var depth := WATER_Y - h
		var depth_t := 1.0 - exp(-maxf(depth, 0.0) * 0.80)
		var edge := _smooth(0.0, 0.42, depth)
		var alpha := lerpf(0.10, 0.93, pow(depth_t, 0.62)) * edge
		var w := _splat_weights(x, z, h, Vector3.UP)
		transect[str(int(ld))] = {"h": h, "depth": depth, "alpha": alpha,
			"sand": w.a, "grass": w.r}
		alpha_at[int(ld)] = alpha
	# River bank transect across the channel at z~45 (centre x from
	# the channel equation), offsets in metres
	var river := {}
	for off in [0.0, 4.5, 7.0, 9.5, 14.0]:
		var cx := 6.0 + 0.55 / 0.83 * (45.0 + 40.0)
		var x: float = cx + 0.834 * float(off)
		var z: float = 45.0 - 0.553 * float(off)
		var h := height_at(x, z)
		var w := _splat_weights(x, z, h, Vector3.UP)
		river[str(off)] = {"h": h, "depth": WATER_Y - h, "sand": w.a, "grass": w.r}
	var sane := depth_err < 0.02
	sane = sane and float(alpha_at[45]) > 0.80 # deep water near-opaque
	sane = sane and float(alpha_at[63]) < 0.35 # waterline nearly clear
	sane = sane and float(alpha_at[66]) < 0.05 # past shore: invisible
	sane = sane and float(transect["63"]["sand"]) > 0.55 # wet band is sand
	sane = sane and float(transect["95"]["grass"]) > float(transect["95"]["sand"])
	sane = sane and float(river["7.0"]["sand"]) > 0.35 # river bank sand
	return {"water_verts": verts.size(),
		"water_tris": (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3.0,
		"baked_depth_max_err_m": depth_err,
		"lake_transect_south": transect, "river_transect": river,
		"water_shader": water_mat != null and water_mat.shader != null,
		"sane": sane}

## Verification: sky/grade values across day phases (v0.3.7).
## Samples dawn/morning/noon/dusk/night, asserts sane ranges, restores.
func debug_grade_checks() -> Dictionary:
	var saved_t := day_t
	var phases := {}
	var sane := true
	for pair in [["dawn", 0.27], ["morning", 0.412], ["noon", 0.5],
			["dusk", 0.73], ["night", 0.0]]:
		day_t = float(pair[1])
		_update_sun()
		var e := env.environment
		phases[pair[0]] = {
			"day_t": day_t,
			"sky_top": sky_top_col, "sky_horizon": sky_horizon_col,
			"stars": sky_mat.get_shader_parameter("stars_amount"),
			"fog_color": e.fog_light_color, "fog_density": e.fog_density,
			"ambient": e.ambient_light_energy, "sun_energy": sun.light_energy,
			"water": water_mat.get_shader_parameter("deep_color"),
		}
	# Morning/noon must read bright blue, not murk: blue-dominant sky,
	# lifted ambient, thin fog. Night stays dark; dawn/dusk warm horizon.
	var m: Dictionary = phases["morning"]
	var n: Dictionary = phases["noon"]
	var nt: Dictionary = phases["night"]
	var dk: Dictionary = phases["dusk"]
	sane = sane and (m["sky_top"] as Color).b > 0.6 and (m["sky_top"] as Color).g > 0.3
	sane = sane and float(m["ambient"]) >= 0.58 and float(n["ambient"]) >= 0.58 # v0.9.0 ambient 0.60 max
	sane = sane and float(m["fog_density"]) <= 0.0008
	sane = sane and (m["fog_color"] as Color).b >= (m["fog_color"] as Color).g
	sane = sane and (nt["sky_top"] as Color).b < 0.25 and float(nt["ambient"]) < 0.4
	sane = sane and (dk["sky_horizon"] as Color).r > (dk["sky_horizon"] as Color).b
	# v0.4.2 dusk: warm but not murk — horizon blue retained, fog and
	# water keep blue-green identity (Cat 18:24 river-as-dirt-road shot).
	sane = sane and (dk["sky_horizon"] as Color).b > 0.30
	sane = sane and (dk["fog_color"] as Color).b >= (dk["fog_color"] as Color).r
	sane = sane and (dk["water"] as Color).b > (dk["water"] as Color).r * 2.0
	sane = sane and (dk["water"] as Color).g > (dk["water"] as Color).r
	sane = sane and (n["water"] as Color).a >= 0.8
	day_t = saved_t
	_update_sun()
	# v0.9.0: vivid grade + stylized sky + toon wiring asserts.
	sane = sane and env.environment.adjustment_saturation >= 1.20
	sane = sane and env.environment.adjustment_contrast >= 1.06
	sane = sane and sky_mat != null and sky_mat.shader != null
	sane = sane and float(nt["stars"]) > 0.5 and float(n["stars"]) < 0.05
	sane = sane and (n["sky_top"] as Color).b > 0.8 # vivid noon blue
	return {"phases": phases, "sane": sane,
		"sky_shader": sky_mat != null and sky_mat.shader != null,
		"cloud_amount": sky_mat.get_shader_parameter("cloud_amount"),
		"saturation": env.environment.adjustment_saturation,
		"brightness": env.environment.adjustment_brightness,
		"contrast": env.environment.adjustment_contrast}

## Verification: Quaternius model/animation wiring (v0.3.0).
func debug_dino_checks() -> Dictionary:
	var by_species := {}
	var animated := 0
	var all_parts: Array = [player_parts]
	for d in wild:
		all_parts.append(d["parts"])
	for parts in all_parts:
		var sp: String = parts["species"]
		if not by_species.has(sp):
			by_species[sp] = {"count": 0, "clips": (parts["clips"] as Dictionary).keys(),
				"base_scale": parts["base_scale"], "procedural": parts["procedural"],
				"part_count": int(parts.get("part_count", 0)),
				"compy_v2": bool(parts.get("compy_v2", false))}
		by_species[sp]["count"] = int(by_species[sp]["count"]) + 1
		if parts.get("anim") != null:
			animated += 1
	# Force state transitions on the player model and read back clip state.
	var transitions := {}
	for pair in [[0.0, "", "idle"], [2.0, "", "walk"], [8.0, "", "run"],
			[0.0, "attack", "attack"], [0.0, "death", "death"]]:
		DinoModel.update_anim(player_parts, float(pair[0]), 0.016, 0.0, String(pair[1]))
		if player_parts.get("anim") != null:
			transitions[pair[2]] = {"current": player_parts["current"],
				"playing": (player_parts["anim"] as AnimationPlayer).current_animation,
				"speed_scale": (player_parts["anim"] as AnimationPlayer).speed_scale}
		else:
			transitions[pair[2]] = {"current": "procedural", "playing": "", "speed_scale": 1.0}
	DinoModel.update_anim(player_parts, 0.0, 0.016, 0.0) # back to idle
	# Raptor attack override wiring
	var raptor_ok := false
	for d in wild:
		if d["species"] == "raptor":
			d["anim_override"] = "attack"
			d["anim_override_t"] = 0.85
			DinoModel.update_anim(d["parts"], 0.0, 0.016, 0.0, String(d["anim_override"]))
			raptor_ok = String(d["parts"]["current"]) == "attack"
			d["anim_override"] = ""
			d["anim_override_t"] = 0.0
			break
	return {"by_species": by_species, "animated_models": animated,
		"total_models": all_parts.size(), "transitions": transitions,
		"raptor_attack_ok": raptor_ok}


## Verification: species table distinctness + balance chase sims (v0.3.2).
## Chase sim integrates the real table numbers (accel, sprint top, stamina
## pool/drain, then cruise) in 1D: predator starts `gap` metres behind.
func _chase_sim(pred: String, prey: String, prey_scale: float, gap: float,
		prey_zigzag: float = 1.0, night: bool = false) -> Dictionary:
	var ps: Dictionary = Species.get_species(pred)
	var qs: Dictionary = Species.get_species(prey)
	var dt := 1.0 / 60.0
	var pv := 0.0
	var qv := 0.0
	var p_stam := float(ps["stamina_pool"])
	var q_stam := float(qs["stamina_pool"])
	var t := 0.0
	var min_gap := gap
	while t < 25.0:
		if t > 12.0:
			break # raptor hunt give-up window (9-15s by hunger); mid value
		var p_top := Species.sprint_top(pred) * (1.06 if night else 1.0) if p_stam > 0.0 else float(ps["top_speed"])
		var q_top := (Species.sprint_top(prey, prey_scale) if q_stam > 0.0 else float(qs["top_speed"]) * prey_scale) * prey_zigzag
		pv = move_toward(pv, p_top, float(ps["accel"]) * dt)
		qv = move_toward(qv, q_top, float(qs["accel"]) * dt)
		if pv > float(ps["top_speed"]):
			p_stam = maxf(0.0, p_stam - float(ps["stamina_drain"]) * dt)
		if qv > float(qs["top_speed"]) * prey_scale:
			q_stam = maxf(0.0, q_stam - float(qs["stamina_drain"]) * dt)
		gap += (qv - pv) * dt
		min_gap = minf(min_gap, gap)
		t += dt
		if gap < 2.6:
			return {"caught": true, "time_s": t, "min_gap_m": min_gap}
		if gap > 90.0:
			break
	return {"caught": false, "time_s": t, "min_gap_m": min_gap, "final_gap_m": gap}

func debug_species_checks() -> Dictionary:
	var t := Species.TABLE
	var compy_catches := 0
	var compy_trials := 0
	for gap in [14.0, 20.0, 26.0, 32.0, 40.0]:
		for zz in [0.88, 0.94, 1.0]:
			compy_trials += 1
			if bool(_chase_sim("raptor", "compy", 1.0, gap, zz)["caught"]):
				compy_catches += 1
	var gore_dmg := Species.damage_taken("raptor", float(t["trike"]["damage"]))
	var bite_para := Species.damage_taken("para", float(t["raptor"]["damage"]))
	var bite_trike := Species.damage_taken("trike", float(t["raptor"]["damage"]))
	# Wild individuals actually carry table stats?
	var wild_ok := true
	for d in wild:
		var st: Dictionary = Species.get_species(d["species"])
		if float(d["hp"]) > float(st["hp"]) + 0.01 or float(d["hunger"]) > float(st["hunger_cap"]) + 0.01:
			wild_ok = false
	return {
		"table": t,
		"sprint_tops": {"para_adult": Species.sprint_top("para"),
			"para_hatchling": Species.sprint_top("para", float(Species.STAGE_SPEED_MULT[0])),
			"trike": Species.sprint_top("trike"), "compy": Species.sprint_top("compy"),
			"raptor": Species.sprint_top("raptor"), "raptor_night": Species.sprint_top("raptor") * 1.06},
		"distinct": {
			# v0.6.1 (Cat): raptor is fastest outright — cruise 7.8
			# alone beats a trike's 7.3 sprint; sprint 12.1 beats
			# adult para 11.8, but burst stamina is ~3.9s so a
			# grown para escapes on endurance (chase sims below).
			"raptor_fastest_vs_young": Species.sprint_top("raptor") > Species.sprint_top("para")
				and float(t["raptor"]["top_speed"]) > Species.sprint_top("trike")
				and Species.sprint_top("raptor") > Species.sprint_top("compy")
				and Species.sprint_top("compy") > Species.sprint_top("trike"),
			"trike_tankiest": float(t["trike"]["hp"]) > float(t["para"]["hp"])
				and float(t["trike"]["armour"]) > float(t["raptor"]["armour"]),
			"compy_quickest": float(t["compy"]["accel"]) > float(t["raptor"]["accel"])
				and float(t["compy"]["turn_low"]) > float(t["para"]["turn_low"]),
			"drains_all_differ": float(t["para"]["thirst_drain"]) != float(t["trike"]["thirst_drain"])
				and float(t["compy"]["hunger_drain"]) != float(t["raptor"]["hunger_drain"])
				and float(t["raptor"]["hunger_drain"]) > float(t["para"]["hunger_drain"]),
			"raptor_low_endurance": float(t["raptor"]["stamina_pool"]) / float(t["raptor"]["stamina_drain"])
				< float(t["para"]["stamina_pool"]) / float(t["para"]["stamina_drain"]),
		},
		"chase_raptor_vs_hatchling_30m": _chase_sim("raptor", "para", float(Species.STAGE_SPEED_MULT[0]), 30.0),
		"chase_raptor_vs_hatchling_18m": _chase_sim("raptor", "para", float(Species.STAGE_SPEED_MULT[0]), 18.0),
		"chase_raptor_vs_adult_25m": _chase_sim("raptor", "para", 1.0, 25.0),
		"chase_raptor_vs_adult_25m_night": _chase_sim("raptor", "para", 1.0, 25.0, 1.0, true),
		"chase_raptor_vs_trike_18m": _chase_sim("raptor", "trike", 1.0, 18.0),
		"chase_raptor_vs_trike_30m": _chase_sim("raptor", "trike", 1.0, 30.0),
		"raptor_burst_s": float(t["raptor"]["stamina_pool"]) / float(t["raptor"]["stamina_drain"]),
		"compy_catch_rate": "%d/%d" % [compy_catches, compy_trials],
		"trike_gore_vs_raptor": {"dmg_per_gore": gore_dmg,
			"gores_to_drive_off": ceilf(float(t["raptor"]["hp"]) * (1.0 - float(t["raptor"]["flee_threshold"])) / gore_dmg),
			"gores_to_kill": ceilf(float(t["raptor"]["hp"]) / gore_dmg)},
		"raptor_bite": {"vs_para": bite_para, "vs_trike": bite_trike,
			"bites_to_kill_hatchling": ceilf(hp_max() / bite_para)},
		"wild_stats_from_table": wild_ok,
		"player": {"hp_max": hp_max(), "hunger_cap": hunger_cap(),
			"thirst_cap": thirst_cap(), "stamina_pool": stamina_pool()},
	}

## Verification: playable species + selection (v0.5.0). Starts as each
## species through the real start path, asserts stats/model/diet,
## eat path per diet, AI relations, wild composition; balance sims;
## restores Para started at spawn for the rest of the suite.
func debug_playable_checks() -> Dictionary:
	var out := {}
	var sane := true
	for id in Species.ORDER:
		var st: Dictionary = Species.get_species(id)
		debug_start_as(id)
		var counts := {}
		for d in wild:
			counts[d["species"]] = int(counts.get(d["species"], 0)) + 1
		# Diet eat path: herbivores eat a fern, raptor eats meat and
		# refuses ferns (fern amount untouched by a raptor eat attempt).
		hunger = hunger_cap() * 0.4
		var hunger0 := hunger
		var growth0 := growth
		var fern_amt0 := -1.0
		if is_carnivore():
			var f0: Dictionary = ferns[0]
			f0["amount"] = 1.0
			fern_amt0 = 1.0
			player_pos = f0["pos"] + Vector3(1.0, 0, 0)
			eat_cd = 0.0
			try_eat_drink() # at a fern: must NOT eat it
			sane = sane and float(f0["amount"]) == fern_amt0
			player_pos = Vector3(24, height_at(24, 30), 30)
		debug_force_eat()
		var ate := hunger > hunger0 and growth > growth0
		# Attack: bite cooldown from kit table, clip/cooldown engage.
		attack_cds = [0.0, 0.0, 0.0]
		attack_lock_t = 0.0
		stamina = stamina_pool()
		var bit := try_bite()
		var cd_ok := absf(float(attack_cds[0]) - float(st["attacks"][0]["cooldown"])) < 0.001
		out[id] = {
			"player_species": player_species, "model_species": player_parts["species"],
			"procedural": player_parts["procedural"], "diet": st["diet"],
			"difficulty": st["difficulty"], "attack": st["attack_name"],
			"kit": st["attacks"].map(func(a): return a["label"]),
			"hp_max": hp_max(), "hunger_cap": hunger_cap(),
			"thirst_cap": thirst_cap(), "stamina_pool": stamina_pool(),
			"player_scale": player_scale(), "wild_total": wild.size(),
			"counts": counts, "ate_diet_food": ate, "bite_ok": bit and cd_ok,
			"eat_label": eat_label(),
		}
		sane = sane and player_species == id and String(player_parts["species"]) == id
		sane = sane and wild.size() == 34 and ate and bit and cd_ok
		sane = sane and absf(hp_max() - float(st["hp"]) * float(Species.STAGE_HP_MULT[0])) < 0.01
	# AI relations per player species.
	var rel := {}
	debug_start_as("para")
	rel["raptor_hunts_para"] = _raptor_would_hunt_player(0.5)
	rel["compy_flees_para_adult"] = false
	growth = 200.0
	rel["compy_flees_para_adult"] = _prey_flees_player("compy", 8.0)
	debug_start_as("trike")
	rel["raptor_avoids_trike"] = not _raptor_would_hunt_player(0.5)
	rel["raptor_desperate_vs_young_trike"] = _raptor_would_hunt_player(0.95)
	rel["compy_flees_trike"] = _prey_flees_player("compy", 8.0)
	debug_start_as("compy")
	rel["raptor_hunts_compy"] = _raptor_would_hunt_player(0.5)
	debug_start_as("raptor")
	rel["raptor_never_hunts_raptor"] = not _raptor_would_hunt_player(0.95)
	rel["prey_flees_raptor"] = _prey_flees_player("compy", 20.0)
	rel["trike_defends_vs_raptor"] = not _prey_flees_player("trike", 20.0)
	debug_start_as("carno")
	rel["prey_flees_carno"] = _prey_flees_player("omni", 20.0)
	rel["trike_defends_vs_carno"] = not _prey_flees_player("trike", 20.0)
	debug_start_as("omni")
	rel["raptor_hunts_omni"] = _raptor_would_hunt_player(0.5)
	out["relations"] = rel
	for k in rel:
		sane = sane and bool(rel[k])
	# Balance sanity from the real table (1D chase sim).
	var t := Species.TABLE
	out["balance"] = {
		"raptor_player_catches_compy_14m": _chase_sim("raptor", "compy", 1.0, 14.0, 0.94),
		"compy_player_escapes_30m_zigzag": _chase_sim("raptor", "compy", 1.0, 30.0, 0.88),
		"trike_hatchling_bites_to_kill": ceilf(float(t["trike"]["hp"]) * float(Species.STAGE_HP_MULT[0])
			/ Species.damage_taken("trike", float(t["raptor"]["damage"]))),
		"trike_gores_to_kill_raptor": ceilf(float(t["raptor"]["hp"])
			/ Species.damage_taken("raptor", float(t["trike"]["damage"]))),
		"para_hatchling_18m": _chase_sim("raptor", "para", float(Species.STAGE_SPEED_MULT[0]), 18.0),
		"para_adult_25m": _chase_sim("raptor", "para", 1.0, 25.0),
	}
	sane = sane and bool(out["balance"]["raptor_player_catches_compy_14m"]["caught"])
	sane = sane and not bool(out["balance"]["compy_player_escapes_30m_zigzag"]["caught"])
	sane = sane and float(out["balance"]["trike_hatchling_bites_to_kill"]) >= 20.0
	out["sane"] = sane
	# Restore the canonical Para run for downstream checks.
	debug_start_as("para")
	return out

## Verification: attack kits (v0.5.1). For each species, start through
## the real path, place a target in front, fire all 3 attacks through
## try_attack, assert cooldown/stamina/damage/effect/motion/sound hook.
## Plus balance sims from table numbers. Restores Para after.
func debug_attack_checks() -> Dictionary:
	var out := {}
	var sane := true
	var fails: Array = []
	for id in Species.ORDER:
		debug_start_as(id)
		var kit: Array = Species.attacks(id)
		var facing := Vector3(-sin(player_yaw), 0, -cos(player_yaw))
		# Target: a raptor for para/trike/compy (threat), a compy for
		# the raptor player (prey). Screech needs a raptor in range.
		var target: Dictionary = {}
		for d in wild:
			if d["species"] == ("compy" if id == "raptor" else "raptor"):
				target = d
				break
		var slots := {}
		for slot in 3:
			var atk: Dictionary = kit[slot]
			attack_cds = [0.0, 0.0, 0.0]
			attack_lock_t = 0.0
			stamina = stamina_pool()
			player_vel = Vector3.ZERO
			player_stun_t = 0.0
			latch_target = {}
			latch_t = 0.0
			latch_active = false
			latch_kind = ""
			# Reset target in front, full HP, no effects.
			target["pos"] = player_pos + facing * 3.0
			target["pos"].y = height_at(target["pos"].x, target["pos"].z)
			target["hp"] = float(Species.get_species(target["species"])["hp"])
			target["vel"] = Vector3.ZERO
			for k in ["stun_t", "slow_t", "bleed_t", "latch_t", "startle_t", "flee_t"]:
				target[k] = 0.0
			target["slow_mult"] = 1.0
			var hp0 := float(target["hp"])
			var stam0 := stamina
			var fired := try_attack(slot)
			var dmg_done := hp0 - float(target["hp"])
			slots[str(slot)] = {
				"label": atk["label"], "fired": fired,
				"cd": float(attack_cds[slot]), "cd_table": float(atk["cooldown"]),
				"stamina_spent": stam0 - stamina,
				"damage_done": dmg_done,
				"target_vel": (target["vel"] as Vector3).length(),
				"player_vel": player_vel.length(),
				"stun_t": float(target["stun_t"]), "slow_t": float(target["slow_t"]),
				"bleed_t": float(target["bleed_t"]), "latch_t": float(target["latch_t"]),
				"startle_t": float(target["startle_t"]),
				"sound": last_sound_hook,
			}
			var sane_before := sane
			sane = sane and fired
			sane = sane and absf(float(attack_cds[slot]) - float(atk["cooldown"])) < 0.001
			sane = sane and absf((stam0 - stamina) - float(atk["stamina"])) < 0.01
			sane = sane and last_sound_hook == String(atk["sound"])
			if String(atk["kind"]) == "startle":
				sane = sane and float(target["startle_t"]) > 0.0
			elif float(atk["damage"]) > 0.0:
				sane = sane and dmg_done > 0.0
			match String(atk["effect"]):
				"slow": sane = sane and float(target["slow_t"]) > 0.0
				"bleed": sane = sane and float(target["bleed_t"]) > 0.0
				"latch": sane = sane and float(target["latch_t"]) > 0.0 and latch_t > 0.0
				"stun", "knockdown":
					sane = sane and (float(target["stun_t"]) > 0.0 or float(target["slow_t"]) > 0.0)
			if float(atk["dash"]) > 0.0:
				# Dash sets velocity to exactly the dash speed (trike gore
				# dash = 5.0), so assert reaching it, not exceeding it.
				sane = sane and player_vel.length() >= float(atk["dash"]) - 0.01
			if sane_before and not sane:
				fails.append("%s slot %d" % [id, slot])
		# Spam + stamina gates: on cooldown refused; broke refused.
		attack_cds = [float(kit[0]["cooldown"]), 0.0, 0.0]
		attack_lock_t = 0.0
		var spam_refused := not try_attack(0)
		attack_cds = [0.0, 0.0, 0.0]
		attack_lock_t = 0.5
		spam_refused = spam_refused and not try_attack(1) # global lockout
		attack_lock_t = 0.0
		stamina = 0.0
		var broke_refused := not try_attack(1)
		sane = sane and spam_refused and broke_refused
		out[id] = {"kit": kit.map(func(a): return a["label"]), "slots": slots,
			"spam_refused": spam_refused, "broke_refused": broke_refused,
			"rotation_stamina": float(kit[0]["stamina"]) + float(kit[1]["stamina"]) + float(kit[2]["stamina"]),
			"stamina_pool": stamina_pool()}
	# Balance sims (adult numbers, armour applied, bleed totalled).
	var rk: Array = Species.attacks("raptor")
	var compy_hp := float(Species.get_species("compy")["hp"])
	# Raptor optimal rotation vs compy: pounce, bite, slash(+bleed), bite...
	var t := 0.0
	var dealt := 0.0
	var cds := [0.0, 0.0, 0.0]
	var lock := 0.0
	var bleed_left := 0.0
	var dt := 0.05
	while dealt < compy_hp and t < 30.0:
		for slot in [1, 2, 0]:
			if cds[slot] <= 0.0 and lock <= 0.0:
				dealt += Species.damage_taken("compy", float(rk[slot]["damage"]))
				cds[slot] = float(rk[slot]["cooldown"])
				lock = 0.5
				if String(rk[slot]["effect"]) == "bleed":
					bleed_left = float(rk[slot]["effect_dur"]) * float(rk[slot]["effect_power"])
				break
		if bleed_left > 0.0:
			var tick := minf(bleed_left, float(rk[2]["effect_power"]) * dt)
			dealt += tick
			bleed_left -= tick
		lock = maxf(0.0, lock - dt)
		for i in 3:
			cds[i] = maxf(0.0, cds[i] - dt)
		t += dt
	var tk: Array = Species.attacks("trike")
	var gore_dmg := Species.damage_taken("raptor", float(tk[1]["damage"])) \
		+ float(tk[1]["effect_power"]) * float(tk[1]["effect_dur"])
	var stomp_dmg := Species.damage_taken("raptor", float(tk[2]["damage"]))
	var ck: Array = Species.attacks("compy")
	var pk: Array = Species.attacks("para")
	out["balance"] = {
		"raptor_kill_compy_rotation_s": t,
		"trike_gore_total_vs_raptor": gore_dmg,
		"trike_stomp_vs_raptor": stomp_dmg,
		"trike_kit_vs_raptor_total": gore_dmg + stomp_dmg
			+ Species.damage_taken("raptor", float(tk[0]["damage"])),
		"raptor_hp": float(Species.get_species("raptor")["hp"]),
		"compy_escape_gap_m": float(ck[1]["dash"]) * 0.42
			+ Species.sprint_top("compy") * float(ck[2]["effect_dur"]),
		"para_kick_knockback_vs_raptor": clampf(float(pk[1]["knockback"])
			* clampf(sqrt(2500.0 / 70.0), 0.25, 3.0), 0.0, 16.0),
	}
	sane = sane and t > 0.8 and t < 12.0 # kill takes a rotation, not one button
	sane = sane and float(out["balance"]["trike_kit_vs_raptor_total"]) \
		> float(out["balance"]["raptor_hp"]) * 0.5 # defence hurts, doesn't delete
	sane = sane and float(out["balance"]["compy_escape_gap_m"]) > 12.0
	out["sane"] = sane
	out["fails"] = fails
	debug_start_as("para")
	return out

## Verification: true multi-touch + responsiveness (v0.3.3). Synthetic
## touch events are injected through overlay._input — the exact handlers
## real fingers use. Asserts joystick+orbit+SPRINT+EAT+BITE concurrency,
## per-finger release independence, bite cooldown, and input-to-velocity
## latency <= 1 frame. Restores all state it touches.
func _synth_touch(index: int, pos: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = pos
	e.pressed = pressed
	overlay._input(e)

func _synth_drag(index: int, pos: Vector2, relative: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = index
	e.position = pos
	e.relative = relative
	overlay._input(e)

func debug_multitouch_checks() -> Dictionary:
	# Run the sim at landscape phone size (headless window is 64x64 and
	# stretch is disabled, so viewport = window size).
	var old_size := get_tree().root.size
	get_tree().root.size = Vector2i(915, 412)
	var vp: Vector2 = overlay.get_viewport_rect().size
	overlay._layout(vp)
	# Save everything the sim touches.
	var save := {"pos": player_pos, "vel": player_vel, "yaw": player_yaw,
		"cam_yaw_t": cam_yaw_target, "cam_pitch_t": cam_pitch_target,
		"hunger": hunger, "thirst": thirst, "growth": growth, "toast": toast,
		"sprint_amt": sprint_amt, "stamina": stamina}
	var wild_save: Array = []
	for d in wild:
		wild_save.append([d["hp"], d["vel"], d["flee_t"]])
	bite_cd = 0.0
	attack_cds = [0.0, 0.0, 0.0]
	attack_t = 0.0
	eat_cd = 0.0
	stamina = stamina_pool()
	var sens_save := look_sens
	look_sens = 1.0 # pin: orbit delta assertions assume default sensitivity
	var r := {}
	# 1) Left thumb: joystick, drag to full up.
	var joy_home := Vector2(90, vp.y - 140)
	_synth_touch(1, joy_home, true)
	_synth_drag(1, joy_home + Vector2(0, -70), Vector2(0, -70))
	r["joy_full_up"] = overlay.joy_vec
	# 2) Latency: one _update_player frame must already produce velocity
	#    and sprint response (input applied same frame, no lag frame).
	player_vel = Vector3.ZERO
	sprint_amt = 0.0
	_synth_touch(2, overlay.btn_sprint.get_center(), true) # SPRINT finger
	r["sprint_held_with_joy"] = overlay.sprint_held and overlay.joy_active
	_update_player(1.0 / 60.0)
	r["speed_after_1_frame"] = player_speed_now
	r["sprint_amt_after_1_frame"] = sprint_amt
	# 3) Right thumb orbit WHILE steering + sprinting.
	var orbit_home := Vector2(vp.x * 0.62, vp.y * 0.42)
	_synth_touch(3, orbit_home, true)
	var yaw0 := cam_yaw_target
	_synth_drag(3, orbit_home + Vector2(40, 0), Vector2(40, 0))
	r["orbit_delta_while_joy_sprint"] = cam_yaw_target - yaw0
	r["all_three_concurrent"] = overlay.joy_active and overlay.sprint_held and overlay.orbit_id == 3
	# 4) EAT tap while all three held; releasing EAT disturbs nothing.
	_synth_touch(4, overlay.btn_eat.get_center(), true)
	r["eat_held_concurrent"] = overlay.eat_held and overlay.joy_active and overlay.sprint_held
	_synth_touch(4, overlay.btn_eat.get_center(), false)
	r["after_eat_release"] = {"joy": overlay.joy_active, "sprint": overlay.sprint_held,
		"orbit": overlay.orbit_id == 3, "eat": overlay.eat_held}
	# 5) BITE while steering/orbiting/sprinting: attack + cooldown engage;
	#    a second press during cooldown is refused (cd does not reset).
	_synth_touch(5, overlay.btn_bite.get_center(), true)
	r["bite_attack_t"] = attack_t
	r["bite_cd"] = bite_cd
	r["bite_concurrent"] = overlay.bite_held and overlay.joy_active and overlay.sprint_held and overlay.orbit_id == 3
	_synth_touch(5, overlay.btn_bite.get_center(), false)
	var cd_before: float = bite_cd
	_synth_touch(6, overlay.btn_bite.get_center(), true)
	r["bite_spam_refused"] = bite_cd <= cd_before + 0.001
	_synth_touch(6, overlay.btn_bite.get_center(), false)
	# 5b) Unique attack buttons while steering/orbiting/sprinting:
	# both fire, cooldowns engage, held state concurrent.
	_synth_touch(8, overlay.btn_atk1.get_center(), true)
	r["atk1_concurrent"] = overlay.attack_held[1] and overlay.joy_active and overlay.sprint_held and overlay.orbit_id == 3
	r["atk1_cd"] = float(attack_cds[1])
	_synth_touch(9, overlay.btn_atk2.get_center(), true)
	r["atk2_concurrent"] = overlay.attack_held[2] and overlay.attack_held[1] and overlay.joy_active
	r["atk2_cd"] = float(attack_cds[2])
	_synth_touch(8, overlay.btn_atk1.get_center(), false)
	_synth_touch(9, overlay.btn_atk2.get_center(), false)
	r["atk_release_independence"] = not overlay.attack_held[1] and not overlay.attack_held[2] \
		and overlay.joy_active and overlay.sprint_held and overlay.orbit_id == 3
	# 6) Release independence: SPRINT off -> joy+orbit live; orbit still
	#    drags; joy off -> orbit live; orbit off -> all clear.
	_synth_touch(2, overlay.btn_sprint.get_center(), false)
	r["after_sprint_release"] = {"sprint": overlay.sprint_held, "joy": overlay.joy_active,
		"orbit": overlay.orbit_id == 3}
	yaw0 = cam_yaw_target
	_synth_drag(3, orbit_home + Vector2(80, 0), Vector2(40, 0))
	r["orbit_still_drags"] = absf((cam_yaw_target - yaw0) + 0.100) < 0.001 # v0.3.5: 40px*0.0025
	_synth_touch(1, joy_home + Vector2(0, -70), false)
	r["after_joy_release"] = {"joy": overlay.joy_active, "joy_vec": overlay.joy_vec,
		"orbit": overlay.orbit_id == 3}
	_synth_touch(3, orbit_home + Vector2(80, 0), false)
	r["all_released"] = overlay.touches.is_empty() and not overlay.sprint_held and not overlay.eat_held
	# 7) Button finger sliding off never becomes orbit; joystick-zone
	#    second finger while joy taken is ignored, not a second joystick.
	_synth_touch(7, overlay.btn_sprint.get_center(), true)
	_synth_drag(7, Vector2(vp.x * 0.5, vp.y * 0.4), Vector2(-120, -300))
	r["sprint_slide_keeps_role"] = overlay.sprint_held and overlay.orbit_id == -1
	_synth_touch(7, Vector2(vp.x * 0.5, vp.y * 0.4), false)
	r["touch_count_end"] = overlay.touches.size()
	# Restore.
	player_pos = save["pos"]
	player_vel = save["vel"]
	player_yaw = save["yaw"]
	cam_yaw_target = save["cam_yaw_t"]
	cam_pitch_target = save["cam_pitch_t"]
	hunger = save["hunger"]
	thirst = save["thirst"]
	growth = save["growth"]
	toast = save["toast"]
	sprint_amt = save["sprint_amt"]
	stamina = save["stamina"]
	bite_cd = 0.0
	attack_cds = [0.0, 0.0, 0.0]
	attack_t = 0.0
	eat_cd = 0.0
	look_sens = sens_save
	for i in wild.size():
		wild[i]["hp"] = wild_save[i][0]
		wild[i]["vel"] = wild_save[i][1]
		wild[i]["flee_t"] = wild_save[i][2]
	_place(player_parts, player_pos, player_yaw, player_scale())
	r["sim_viewport"] = vp
	get_tree().root.size = old_size
	return r


## Verification: decisive touch zones (v0.7.1). Cat: the left joystick
## side sometimes worked the camera. Root cause was the old fallthrough
## (joystick only if x<48% AND y>35%; second left finger while joystick
## taken also fell through to orbit). Asserts: left zone (incl. high
## left) = joystick only with zero orbit delta, second left finger
## ignored, right zone = orbit only, second right finger ignored,
## cross-boundary drags keep their role, HUD surfaces eat touches,
## buttons beat zones, stale touch-index re-press replaces its role.
func debug_touch_zone_checks() -> Dictionary:
	var old_size := get_tree().root.size
	get_tree().root.size = Vector2i(915, 412)
	var vp: Vector2 = overlay.get_viewport_rect().size
	overlay._layout(vp)
	var save := {"yaw_t": cam_yaw_target, "pitch_t": cam_pitch_target,
		"toast": toast, "stamina": stamina}
	var wild_hp: Array = []
	for d in wild:
		wild_hp.append(d["hp"])
	var sens_save := look_sens
	look_sens = 1.0
	attack_cds = [0.0, 0.0, 0.0]
	attack_t = 0.0
	stamina = stamina_pool()
	var r := {}
	var split: float = overlay.L["zone_split_x"]
	r["zone_split_x"] = split
	# 1) HIGH left (the old leak: y above 35%): joystick, never orbit.
	#    Drag across the boundary into the right zone: role locked,
	#    camera must not move at all.
	var yaw0 := cam_yaw_target
	var hi_left := Vector2(split - 30.0, vp.y * 0.15)
	_synth_touch(11, hi_left, true)
	r["high_left_role"] = String(overlay.touches[11]["role"])
	_synth_drag(11, Vector2(split + 140.0, vp.y * 0.15), Vector2(170, 0))
	r["high_left_joy_active"] = overlay.joy_active and overlay.joy_id == 11
	r["high_left_orbit_delta"] = cam_yaw_target - yaw0
	r["cross_boundary_keeps_joy"] = overlay.orbit_id == -1 and overlay.joy_vec.x > 0.5
	_synth_touch(11, Vector2(split + 140.0, vp.y * 0.15), false)
	# 2) Second LEFT finger while joystick taken: ignored, never orbit.
	_synth_touch(12, Vector2(90, vp.y - 120), true)
	_synth_touch(13, Vector2(200, vp.y * 0.65), true) # clear of HUD bars
	r["second_left_role"] = String(overlay.touches[13]["role"])
	yaw0 = cam_yaw_target
	_synth_drag(13, Vector2(320, vp.y * 0.65), Vector2(120, 0))
	r["second_left_orbit_delta"] = cam_yaw_target - yaw0
	r["second_left_joy_intact"] = overlay.joy_active and overlay.joy_id == 12 and overlay.orbit_id == -1
	_synth_touch(13, Vector2(320, vp.y * 0.65), false)
	_synth_touch(12, Vector2(90, vp.y - 120), false)
	# 3) RIGHT zone: orbit only, never joystick; drag across the
	#    boundary into the left zone keeps orbiting. Second right
	#    finger while orbiting: ignored, never joystick.
	var right_home := Vector2(vp.x * 0.66, vp.y * 0.30)
	_synth_touch(14, right_home, true)
	r["right_role"] = String(overlay.touches[14]["role"])
	yaw0 = cam_yaw_target
	_synth_drag(14, Vector2(split - 120.0, vp.y * 0.30), Vector2(-300, 0))
	r["right_orbit_delta"] = cam_yaw_target - yaw0
	r["cross_boundary_keeps_orbit"] = overlay.orbit_id == 14 and not overlay.joy_active
	_synth_touch(15, Vector2(vp.x * 0.70, vp.y * 0.55), true)
	r["second_right_role"] = String(overlay.touches[15]["role"])
	_synth_drag(15, Vector2(vp.x * 0.70, vp.y * 0.35), Vector2(0, -80))
	r["second_right_no_joy"] = not overlay.joy_active and overlay.orbit_id == 14
	_synth_touch(15, Vector2(vp.x * 0.70, vp.y * 0.35), false)
	_synth_touch(14, Vector2(split - 120.0, vp.y * 0.30), false)
	# 4) Concurrent left joystick + right orbit (headline case intact).
	_synth_touch(16, Vector2(90, vp.y - 120), true)
	_synth_touch(17, right_home, true)
	yaw0 = cam_yaw_target
	_synth_drag(16, Vector2(90, vp.y - 190), Vector2(0, -70))
	_synth_drag(17, right_home + Vector2(40, 0), Vector2(40, 0))
	r["concurrent_joy_orbit"] = overlay.joy_active and overlay.orbit_id == 17 \
		and overlay.joy_vec.y < -0.5 and absf((cam_yaw_target - yaw0) + 0.100) < 0.001
	_synth_touch(16, Vector2(90, vp.y - 190), false)
	_synth_touch(17, right_home + Vector2(40, 0), false)
	# 5) HUD surfaces eat touches: bars, minimap, LOOK pill body,
	#    version pill — none becomes joystick or orbit.
	var hud_points := {"bars": Vector2(80, 30),
		"minimap": overlay.L["mm_center"],
		"look_pill": (overlay.L["look_control"] as Rect2).get_center(),
		"version_pill": (overlay.L["version_pill"] as Rect2).get_center()}
	var hud_ok := true
	var hud_roles := {}
	var hid := 20
	for key in hud_points:
		yaw0 = cam_yaw_target
		_synth_touch(hid, hud_points[key], true)
		hud_roles[key] = String(overlay.touches[hid]["role"])
		_synth_drag(hid, hud_points[key] + Vector2(60, 0), Vector2(60, 0))
		hud_ok = hud_ok and hud_roles[key] == "ignored" and not overlay.joy_active \
			and overlay.orbit_id == -1 and cam_yaw_target == yaw0
		_synth_touch(hid, hud_points[key] + Vector2(60, 0), false)
		hid += 1
	r["hud_roles"] = hud_roles
	r["hud_eats_touches"] = hud_ok
	# 6) Buttons beat zones: BITE (right zone) is bite, not orbit.
	_synth_touch(30, overlay.btn_bite.get_center(), true)
	r["button_priority_role"] = String(overlay.touches[30]["role"])
	r["button_priority_no_orbit"] = overlay.orbit_id == -1 and not overlay.joy_active
	_synth_touch(30, overlay.btn_bite.get_center(), false)
	# 7) Stale index: orbit finger whose release was missed re-presses
	#    on the left — must become joystick, not inherit orbit.
	_synth_touch(31, right_home, true)
	r["stale_first_role"] = String(overlay.touches[31]["role"])
	_synth_touch(31, Vector2(90, vp.y - 120), true) # no release between
	r["stale_repress_role"] = String(overlay.touches[31]["role"])
	yaw0 = cam_yaw_target
	_synth_drag(31, Vector2(90, vp.y - 190), Vector2(0, -70))
	r["stale_repress_no_orbit"] = overlay.joy_active and overlay.orbit_id == -1 \
		and cam_yaw_target == yaw0
	_synth_touch(31, Vector2(90, vp.y - 190), false)
	r["all_released"] = overlay.touches.is_empty()
	r["sane"] = r["high_left_role"] == "joy" and r["high_left_joy_active"] \
		and r["high_left_orbit_delta"] == 0.0 and r["cross_boundary_keeps_joy"] \
		and r["second_left_role"] == "ignored" and r["second_left_orbit_delta"] == 0.0 \
		and r["second_left_joy_intact"] and r["right_role"] == "orbit" \
		and r["right_orbit_delta"] != 0.0 and r["cross_boundary_keeps_orbit"] \
		and r["second_right_role"] == "ignored" and r["second_right_no_joy"] \
		and r["concurrent_joy_orbit"] and r["hud_eats_touches"] \
		and r["button_priority_role"] == "bite" and r["button_priority_no_orbit"] \
		and r["stale_first_role"] == "orbit" and r["stale_repress_role"] == "joy" \
		and r["stale_repress_no_orbit"] and r["all_released"]
	# Restore.
	cam_yaw_target = save["yaw_t"]
	cam_pitch_target = save["pitch_t"]
	toast = save["toast"]
	stamina = save["stamina"]
	look_sens = sens_save
	attack_cds = [0.0, 0.0, 0.0]
	attack_t = 0.0
	for i in wild.size():
		wild[i]["hp"] = wild_hp[i]
	r["sim_viewport"] = vp
	get_tree().root.size = old_size
	return r

## Verification: responsive layout geometry (v0.3.4). Asserts rects from
## overlay.compute_layout() at phone landscape/portrait + desktop sizes:
## everything on-screen, buttons clear of minimap/bars/version/joystick,
## title cards clear of PLAY, rotate hint portrait-only. Headless asserts
## GEOMETRY, not pixels — look/feel remain Cat's phone verdict.
func debug_layout_checks() -> Dictionary:
	# Headless window is 64x64; stretch is disabled (viewport = window),
	# so set a real landscape phone size to assert live camera framing.
	var old_size := get_tree().root.size
	get_tree().root.size = Vector2i(915, 412)
	_update_camera(0.0)
	var sizes := {"915x412": Vector2(915, 412), "844x390": Vector2(844, 390),
		"915x360": Vector2(915, 360), "412x915": Vector2(412, 915),
		"1280x720": Vector2(1280, 720)}
	var out := {}
	for key in sizes:
		var vp: Vector2 = sizes[key]
		var lay: Dictionary = Overlay.compute_layout(vp)
		var screen := Rect2(Vector2.ZERO, vp)
		var mm_r: float = lay["mm_radius"]
		var mm_rect := Rect2(lay["mm_center"] - Vector2(mm_r, mm_r), Vector2(mm_r, mm_r) * 2.0)
		var joy_r: float = lay["joy_hint_radius"]
		var joy_rect := Rect2(lay["joy_hint_center"] - Vector2(joy_r, joy_r), Vector2(joy_r, joy_r) * 2.0)
		var btns: Array = [lay["btn_bite"], lay["btn_atk1"], lay["btn_atk2"],
			lay["btn_sprint"], lay["btn_eat"], lay["btn_rest"]]
		var inside := true
		var clear := true
		for b in btns:
			inside = inside and screen.encloses(b)
			clear = clear and not b.intersects(mm_rect) and not b.intersects(joy_rect) \
				and not b.intersects(lay["version_pill"])
			for bar in lay["bars"]:
				inside = inside and screen.encloses(bar)
				clear = clear and not b.intersects(bar)
		# v0.5.2 cluster: circles must not crowd each other (>=12px clear
		# gap between edges) and must meet the bigger minimum thumb sizes
		# on phones (incl. 915x360 browser-chrome height).
		var br: float = lay["bite_radius"]
		var sr: float = lay["btn_radius"]
		var ar: float = lay["atk_radius"]
		# Pairwise edge gaps across all 5 cluster buttons (v0.5.1).
		var centres: Array = [lay["btn_bite_center"], lay["btn_atk1_center"],
			lay["btn_atk2_center"], lay["btn_sprint_center"], lay["btn_eat_center"],
			lay["btn_rest_center"]]
		var radii: Array = [br, ar, ar, sr, sr, float(lay["rest_radius"])]
		var gap_min := 1e9
		for i in 6:
			for j in range(i + 1, 6):
				gap_min = minf(gap_min, (centres[i] as Vector2).distance_to(centres[j])
					- float(radii[i]) - float(radii[j]))
		var phone := vp.x <= 1000.0 and vp.y <= 1000.0
		var min_sizes_ok := (not phone) or (br * 2.0 >= 112.0 and ar * 2.0 >= 86.0 and sr * 2.0 >= 80.0 \
			and float(lay["joy_base_radius"]) * 2.0 >= 145.0 and mm_r >= 52.0 \
			and (lay["bars"][0] as Rect2).size.y >= 20.0)
		var toast_clear := true
		for bar in lay["bars"]:
			toast_clear = toast_clear and not (lay["toast_rect"] as Rect2).intersects(bar)
		toast_clear = toast_clear and not (lay["toast_rect"] as Rect2).intersects(mm_rect)
		var cards_ok := true
		var cards: Array = lay["cards"]
		for i in cards.size():
			cards_ok = cards_ok and screen.encloses(cards[i]) \
				and not cards[i].intersects(lay["btn_play"])
			for j in range(i + 1, cards.size()):
				cards_ok = cards_ok and not cards[i].intersects(cards[j])
		out[key] = {
			"landscape": lay["landscape"], "ui_scale": lay["ui"],
			"buttons_inside": inside, "buttons_clear": clear,
			"minimap_inside": screen.encloses(mm_rect),
			"joystick_hint_inside": screen.encloses(joy_rect),
			"version_inside": screen.encloses(lay["version_pill"]),
			"toast_inside": screen.encloses(lay["toast_rect"]),
			"cards_ok": cards_ok, "play_inside": screen.encloses(lay["btn_play"]),
			"rotate_hint_shown": (lay["rotate_hint"] as Rect2).size.x > 0.0,
			"look_inside": screen.encloses(lay["look_control"]) and screen.encloses(lay["look_title"]),
			"look_clear": not (lay["look_control"] as Rect2).intersects(joy_rect)
				and not (lay["look_control"] as Rect2).intersects(lay["btn_eat"])
				and not (lay["look_control"] as Rect2).intersects(lay["btn_sprint"])
				and not (lay["look_control"] as Rect2).intersects(lay["btn_bite"])
				and not (lay["look_control"] as Rect2).intersects(lay["btn_atk1"])
				and not (lay["look_control"] as Rect2).intersects(lay["btn_atk2"]),
			"cluster_gap_min": gap_min, "cluster_gap_ok": gap_min >= 12.0,
			# v0.7.1 zones tile the screen at the 45% split, full height.
			"zone_split_frac": float(lay["zone_split_x"]) / vp.x,
			"zones_tile": (lay["joy_zone"] as Rect2).position == Vector2.ZERO
				and absf((lay["joy_zone"] as Rect2).size.x - vp.x * 0.45) < 0.01
				and absf((lay["orbit_zone"] as Rect2).position.x - vp.x * 0.45) < 0.01
				and absf((lay["orbit_zone"] as Rect2).end.x - vp.x) < 0.01
				and (lay["joy_zone"] as Rect2).size.y == vp.y
				and (lay["orbit_zone"] as Rect2).size.y == vp.y,
			"min_sizes_ok": min_sizes_ok, "toast_clear": toast_clear,
			"bite_diameter": br * 2.0, "btn_diameter": sr * 2.0, "atk_diameter": ar * 2.0,
			"joy_diameter": float(lay["joy_base_radius"]) * 2.0,
			"btn_bite": lay["btn_bite"], "btn_sprint": lay["btn_sprint"],
			"btn_atk1": lay["btn_atk1"], "btn_atk2": lay["btn_atk2"],
			"btn_eat": lay["btn_eat"], "btn_rest": lay["btn_rest"],
			"rest_diameter": float(lay["rest_radius"]) * 2.0, "mm_radius": mm_r,
			"bar_size": (lay["bars"][0] as Rect2).size,
			"camera": camera_params(vp),
		}
	out["current_viewport"] = get_viewport().get_visible_rect().size
	out["current_camera"] = _camera_params()
	out["cam_fov_now"] = cam.fov if cam != null else -1.0
	out["cam_dist_now"] = cam_dist
	get_tree().root.size = old_size
	return out


## Verification v0.7.2: bleed chance/bonus/stacks/DoT + rest staunch/
## heal/interrupt + wild rest. Restores a clean para run after.
func debug_bleed_checks() -> Dictionary:
	var r := {}
	# Raptor bonus asserted from the table.
	var rb := Species.bleed_profile("raptor", 0)
	var pb := Species.bleed_profile("para", 0)
	r["raptor_bite_chance"] = float(rb[0])
	r["para_bite_chance"] = float(pb[0])
	r["raptor_bonus_ok"] = float(rb[0]) > float(pb[0]) + 0.3 and float(rb[1]) > float(pb[1]) * 2.0
	r["slash_chance"] = float(Species.bleed_profile("raptor", 2)[0])
	r["armour_cuts_chance"] = _bleed_chance("raptor", Species.attack("raptor", 0), "trike") \
		< _bleed_chance("raptor", Species.attack("raptor", 0), "compy")
	# Forced bleed on a wild trike: stacks, DoT total over 2s.
	debug_start_as("raptor")
	var trike: Dictionary = {}
	for d in wild:
		if d["species"] == "trike":
			trike = d
			break
	trike["pos"] = player_pos + Vector3(6, 0, 0)
	trike["hp"] = 260.0
	var applied := _apply_bleed_wild(trike, Species.attack("raptor", 2), "raptor", 1.0, true)
	_apply_bleed_wild(trike, Species.attack("raptor", 2), "raptor", 1.0, true)
	r["bleed_applied"] = applied
	r["bleed_stacks"] = int(trike["bleed_stacks"])
	r["bleed_dps"] = float(trike["bleed_dps"])
	var hp0 := float(trike["hp"])
	for i in 20:
		_update_wild(0.1)
	r["dot_2s"] = hp0 - float(trike["hp"])
	r["trail_drops"] = blood_drops.size()
	# Rest: player bleeding -> rest staunches stacks + heals; damage wakes.
	debug_start_as("para")
	hp = hp_max() * 0.5
	_apply_bleed_player(Species.attack("raptor", 2), "raptor", true)
	_apply_bleed_player(Species.attack("raptor", 2), "raptor", true)
	r["player_stacks"] = player_bleed_stacks
	var rest_ok := toggle_rest()
	r["rest_started"] = rest_ok and player_resting
	var hp1 := hp
	for i in 60: # 6s rest (cover may speed staunch)
		_update_rest(0.1)
	r["stacks_after_rest"] = player_bleed_stacks
	r["healed"] = hp - hp1
	r["rest_heals_ok"] = hp > hp1
	_damage_player(3.0, player_pos + Vector3(4, 0, 0))
	r["damage_interrupts_rest"] = not player_resting and rise_t > 0.0
	r["attack_blocked_rising"] = not try_attack(0)
	# Wild wounded rest: bleeding trike far from raptors rests + staunches.
	for d in wild:
		if d["species"] == "raptor":
			d["pos"] = Vector3(-170, height_at(-170, 170), 170)
	var wt: Dictionary = {}
	for d in wild:
		if d["species"] == "trike":
			wt = d
			break
	wt["pos"] = Vector3(60, height_at(60, 60), 60)
	wt["hp"] = 100.0
	_apply_bleed_wild(wt, Species.attack("raptor", 2), "raptor", 1.0, true)
	var bleed_t0 := float(wt["bleed_t"])
	for i in 30:
		_update_wild(0.1)
	r["wild_rest_state"] = String(wt["state"])
	r["wild_resting"] = bool(wt.get("resting", false)) or String(wt["state"]) == "rest"
	r["wild_staunch_faster"] = float(wt["bleed_t"]) < bleed_t0 - 3.0
	r["sane"] = bool(r["raptor_bonus_ok"]) and bool(r["armour_cuts_chance"]) \
		and applied and int(r["bleed_stacks"]) == 2 and float(r["dot_2s"]) > 3.0 \
		and int(r["trail_drops"]) > 0 and bool(r["rest_started"]) \
		and int(r["stacks_after_rest"]) < 2 and bool(r["rest_heals_ok"]) \
		and bool(r["damage_interrupts_rest"]) and bool(r["attack_blocked_rising"]) \
		and bool(r["wild_resting"]) and bool(r["wild_staunch_faster"])
	debug_start_as("para")
	return r

## Verification: movement numbers as assertions (v0.2.4).
func debug_movement_checks() -> Dictionary:
	var pst := P()
	var hatch_top := float(pst["top_speed"]) * float(Species.STAGE_SPEED_MULT[0])
	# Accel sim: hatchling stage_s 0.55, species accel, hatchling top speed
	var vel := Vector3.ZERO
	var desired := Vector3(0, 0, -hatch_top)
	var t_full := 0.0
	var dt := 1.0 / 60.0
	for i in 240:
		vel = vel.move_toward(desired, (float(pst["accel"]) / 0.55) * dt)
		t_full += dt
		if vel.length() >= hatch_top - 0.01:
			break
	# Stop distance from elder sprint top, species decel
	var v := Species.sprint_top("para", float(Species.STAGE_SPEED_MULT[3]))
	var stop_d := 0.0
	for i in 600:
		if v <= 0.01:
			break
		stop_d += v * dt
		v = maxf(0.0, v - (float(pst["decel"]) / 1.05) * dt)
	# Diagonal == cardinal: normalized keys
	var diag := Vector2(1, -1).normalized().length()
	return {
		"accel_time_to_full_hatchling_s": t_full,
		"stop_distance_from_sprint_m": stop_d,
		"joy_half_tilt_frac": shape_input_mag(0.5),
		"joy_quarter_tilt_frac": shape_input_mag(0.25),
		"joy_deadzone_frac": shape_input_mag(0.10),
		"joy_rim_frac": shape_input_mag(1.0),
		"diagonal_len": diag,
		"top_speeds_by_stage": [0, 1, 2, 3].map(func(i): return float(pst["top_speed"]) * float(Species.STAGE_SPEED_MULT[i])),
		"sprint_top_elder": Species.sprint_top("para", float(Species.STAGE_SPEED_MULT[3])),
		"colliders": colliders.size(),
		"player_vel": player_vel, "player_speed_now": player_speed_now,
		"cam_fov": cam.fov if cam != null else -1.0,
	}

# ---------------------------------------------------------------- main loop
func _process(delta: float) -> void:
	delta = minf(delta, 0.05) # hitch cap: no physics explosions on frame spikes
	# v0.6.0 hitstop: brief slow-mo on heavy landed hits.
	if hitstop_t > 0.0:
		hitstop_t = maxf(0.0, hitstop_t - delta)
		delta *= 0.12
	shake_amt = maxf(0.0, shake_amt - delta * 1.4)
	dmg_dir_t = maxf(0.0, dmg_dir_t - delta)
	_update_puffs(delta)
	_update_blood_drops(delta)
	time_alive += delta
	herd_toast_cd = maxf(0.0, herd_toast_cd - delta)
	if toast_t > 0.0:
		toast_t -= delta
		if toast_t <= 0.0:
			toast = ""
	# Day cycle runs even on title screen so the valley feels alive
	day_t += delta / 240.0
	if day_t >= 1.0:
		day_t -= 1.0
		day += 1
		if started:
			_show_toast("Day %d" % day)
	_update_sun()
	if started:
		_update_player(delta)
		_update_stats(delta)
	_update_wild(delta)
	_update_camera(delta)
	# Carcasses decay; title preview model idles behind the cards.
	for m in meats.duplicate():
		m["t"] = float(m["t"]) - delta
		if float(m["t"]) <= 0.0:
			(m["node"] as Node3D).visible = false
			meat_pool.append(m["node"])
			meats.erase(m)
	if not started and not player_parts.is_empty():
		if player_parts.get("anim") != null:
			DinoModel.update_anim(player_parts, 0.0, delta, 0.0)
		else:
			DinoFactory.animate(player_parts, 0.0, 0.0, 0.25, time_alive)
	# Fern regrowth (v0.7.0: staggered to 4Hz, was 200 checks/frame)
	fern_regrow_acc += delta
	if fern_regrow_acc >= 0.25:
		var fdt := fern_regrow_acc
		fern_regrow_acc = 0.0
		for f in ferns:
			if float(f["amount"]) < 1.0:
				f["amount"] = minf(1.0, float(f["amount"]) + fdt * 0.008)
				_fern_transform(int(f["idx"]))

func _build_collider_grid() -> void:
	collider_grid.clear()
	for c in colliders:
		var cell := Vector2i(floori(float(c["x"]) / COLLIDER_CELL), floori(float(c["z"]) / COLLIDER_CELL))
		if not collider_grid.has(cell):
			collider_grid[cell] = []
		collider_grid[cell].append(c)

func _collide(pos: Vector3, radius: float) -> Vector3:
	# Circle push-out vs trunk/rock colliders: slide around, never snag.
	# v0.7.0: spatial-hash lookup (3x3 cells) instead of scanning all
	# ~374 colliders for every dino every frame.
	var cx := floori(pos.x / COLLIDER_CELL)
	var cz := floori(pos.z / COLLIDER_CELL)
	for gx in range(cx - 1, cx + 2):
		for gz in range(cz - 1, cz + 2):
			for c in collider_grid.get(Vector2i(gx, gz), []):
				var dx := pos.x - float(c["x"])
				var dz := pos.z - float(c["z"])
				var rr := radius + float(c["r"])
				var d2 := dx * dx + dz * dz
				if d2 < rr * rr and d2 > 0.0001:
					var d := sqrt(d2)
					pos.x = float(c["x"]) + dx / d * rr
					pos.z = float(c["z"]) + dz / d * rr
	return pos

func _update_player(delta: float) -> void:
	for i in 3:
		attack_cds[i] = maxf(0.0, float(attack_cds[i]) - delta)
	bite_cd = float(attack_cds[0])
	attack_t = maxf(0.0, attack_t - delta)
	attack_lock_t = maxf(0.0, attack_lock_t - delta)
	# v0.6.0: hit-flash decay, buffered attack, recovery cancel window
	# (sprinting out of the last part of an attack recovers faster).
	if not player_parts.is_empty() and float(player_parts.get("flash_t", 0.0)) > 0.0:
		player_parts["flash_t"] = float(player_parts["flash_t"]) - delta
		if float(player_parts["flash_t"]) <= 0.0:
			DinoModel.set_flash(player_parts, false)
	if buffered_slot >= 0:
		buffered_t -= delta
		if buffered_t <= 0.0:
			buffered_slot = -1
		elif attack_lock_t <= 0.0 and float(attack_cds[buffered_slot]) <= 0.0:
			var bs := buffered_slot
			buffered_slot = -1
			try_attack(bs)
	if attack_t > 0.0 and attack_t < 0.28 and overlay != null \
			and bool(overlay.sprint_held):
		attack_t = maxf(0.0, attack_t - delta * 2.0) # cancel window
	attack_motion_t = maxf(0.0, attack_motion_t - delta)
	eat_cd = maxf(0.0, eat_cd - delta)
	# Player status effects (wild kit: raptor slash bleed, pounce pin,
	# trike stomp stun/slow).
	player_stun_t = maxf(0.0, player_stun_t - delta)
	player_slow_t = maxf(0.0, player_slow_t - delta)
	if player_slow_t <= 0.0:
		player_slow_mult = 1.0
	_update_rest(delta) # v0.7.2 staunch/heal before bleed tick
	if player_bleed_t > 0.0 and not player_resting:
		player_bleed_t = maxf(0.0, player_bleed_t - delta)
		hp = maxf(0.0, hp - player_bleed_dps * delta)
		blood_acc += delta
		if blood_acc > 0.65: # drip trail while moving/bleeding
			blood_acc = 0.0
			_spawn_blood_drop(player_pos, player_bleed_stacks)
			_spawn_puff(player_pos, Color(0.72, 0.12, 0.10, 0.45), 0.55)
		if player_bleed_t <= 0.0:
			player_bleed_stacks = 0
			player_bleed_dps = 0.0
	# v0.6.2 latch: compy timed ride / raptor flank latch (stamina
	# drain, DoT, host buck). Steering suspended while attached.
	_update_player_latch(delta)
	# Host-player shake decay + sprint-hold shaking.
	if not player_latched_by.is_empty():
		shake_meter = maxf(0.0, shake_meter - delta * 0.30)
		if (overlay != null and bool(overlay.sprint_held)) or Input.is_key_pressed(KEY_SHIFT):
			_player_shake(delta * 1.7)
	if dead_t > 0.0:
		dead_t -= delta
		player_vel = Vector3.ZERO
		player_speed_now = 0.0
		_place(player_parts, player_pos, player_yaw, player_scale())
		if player_parts.get("anim") != null:
			DinoModel.update_anim(player_parts, 0.0, delta, 0.0, "death")
		else:
			DinoFactory.animate(player_parts, player_phase, 0.0, 1.0, time_alive)
		if dead_t <= 0.0:
			_respawn()
		return
	var input := Vector2.ZERO
	if overlay != null:
		input = overlay.joy_vec
	var keys := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		keys.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		keys.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		keys.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		keys.y += 1.0
	if keys.length() > 0.0:
		input = keys.normalized() # diagonal == cardinal speed
	if Input.is_key_pressed(KEY_E):
		try_eat_drink()
	if Input.is_key_pressed(KEY_T) and not bool(_key_prev.get(KEY_T, false)):
		toggle_rest() # v0.7.2 rest / rise
	_key_prev[KEY_T] = Input.is_key_pressed(KEY_T)
	if player_resting and input.length() > 0.35:
		_wake_from_rest("You get up") # steering input rises (slow)
	# Attack keys edge-triggered (hold does not auto-rotate the kit):
	# Space/F/1 bite, Q/2 unique1, R/3 unique2.
	for pair in [[KEY_SPACE, 0], [KEY_F, 0], [KEY_1, 0], [KEY_Q, 1], [KEY_2, 1], [KEY_R, 2], [KEY_3, 2]]:
		var k: int = pair[0]
		var down := Input.is_key_pressed(k)
		if down and not bool(_key_prev.get(k, false)):
			try_attack(int(pair[1]))
		_key_prev[k] = down
	var stage_s: float = player_scale()
	var pst := P()
	var base_speed := float(pst["top_speed"]) * float(Species.STAGE_SPEED_MULT[stage_idx()])
	var mag := shape_input_mag(clampf(input.length(), 0.0, 1.0))
	if player_stun_t > 0.0 or latch_active or player_resting or rise_t > 0.0:
		mag = 0.0 # pinned / latched / resting / rising: no steering
	elif player_slow_t > 0.0:
		mag *= player_slow_mult
	if not player_latched_by.is_empty():
		mag *= 0.72 # raptor drag on the host
	var want_sprint: bool = ((overlay != null and bool(overlay.sprint_held)) or Input.is_key_pressed(KEY_SHIFT)) and mag > 0.05
	if stamina <= 0.5:
		sprint_lockout = true
	if sprint_lockout and stamina > stamina_pool() * 0.22:
		sprint_lockout = false
	var sprinting := want_sprint and not sprint_lockout
	# v0.3.3: sprint engages at once (attack damp 9.0, ~63% in 0.11s);
	# release stays gentler (3.2) so letting go doesn't feel like a wall.
	sprint_amt = lerpf(sprint_amt, 1.0 if sprinting else 0.0, damp_k(9.0 if sprinting else 3.2, delta))
	if sprinting:
		stamina = maxf(0.0, stamina - delta * float(pst["stamina_drain"]) * (0.6 + 0.4 * sprint_amt))
	# Desired velocity (input direction, not facing: body turns to catch up)
	var desired := Vector3.ZERO
	if mag > 0.0:
		var move_yaw := input_move_yaw(input)
		var dir := Vector3(-sin(move_yaw), 0, -cos(move_yaw))
		var top := base_speed * mag * (1.0 + (float(pst["sprint_mult"]) - 1.0) * sprint_amt)
		# Slope: uphill costs, downhill gives a little
		var ahead_h := height_at(player_pos.x + dir.x * 2.2, player_pos.z + dir.z * 2.2)
		var slope := (ahead_h - height_at(player_pos.x, player_pos.z)) / 2.2
		top *= clampf(1.0 - slope * 0.55, 0.62, 1.12)
		# Water drag: shallow wading, deep swim-slow + stamina drain
		var ground_h := height_at(player_pos.x, player_pos.z)
		if ground_h < WATER_Y - 0.7:
			top *= float(pst["swim_mult"]) # species swim strength (para best)
			stamina = maxf(0.0, stamina - delta * 6.0)
		elif ground_h < WATER_Y + 0.12:
			top *= float(pst["wade_mult"])
		desired = dir * top
		# Turn body toward travel: nimble at low speed, weightier at sprint
		var turn_rate := lerpf(float(pst["turn_low"]), float(pst["turn_high"]),
			clampf(player_speed_now / (base_speed * float(pst["sprint_mult"])), 0.0, 1.0))
		var dyaw := wrapf(move_yaw - player_yaw, -PI, PI)
		var step := clampf(dyaw, -turn_rate * delta, turn_rate * delta)
		player_yaw += step
		player_lean = lerpf(player_lean, clampf(-step / maxf(delta, 0.001) * 0.035, -0.16, 0.16), damp_k(6.0, delta))
	else:
		player_lean = lerpf(player_lean, 0.0, damp_k(6.0, delta))
	# Acceleration curves: brisk launch, firm stop, no ice
	var accel := (float(pst["accel"]) if desired.length() > player_vel.length() else float(pst["decel"])) / maxf(stage_s, 0.55)
	var prev_speed := player_vel.length()
	player_vel = player_vel.move_toward(desired, accel * delta)
	player_pitch = lerpf(player_pitch, clampf((player_vel.length() - prev_speed) / maxf(delta, 0.001) * -0.006, -0.10, 0.08), damp_k(5.0, delta))
	player_pos += player_vel * delta
	player_pos = _collide(player_pos, float(pst["radius"]) * stage_s)
	# Soft world bounds: push-back force inside the rim, hard clamp at edge
	var d := Vector2(player_pos.x, player_pos.z).length()
	if d > WORLD_R - 8.0:
		var push := Vector3(-player_pos.x, 0, -player_pos.z).normalized() * (d - (WORLD_R - 8.0)) * 2.4
		player_vel += push * delta
	if d > WORLD_R:
		var k := WORLD_R / d
		player_pos.x *= k
		player_pos.z *= k
	player_speed_now = player_vel.length()
	if latch_active:
		_pin_player_to_host() # flank lock wins over integration
	# Gait phase from distance travelled / stride length (no foot-sliding)
	player_phase += player_speed_now * delta * (2.5 / maxf(stage_s, 0.4))
	var target_y := maxf(height_at(player_pos.x, player_pos.z), WATER_Y - 0.55)
	if latch_active:
		target_y = player_pos.y # flank height, set by _pin_player_to_host
	if absf(target_y - player_y_smooth) > 2.5:
		player_y_smooth = target_y
	else:
		player_y_smooth = lerpf(player_y_smooth, target_y, damp_k(16.0, delta))
	player_pos.y = player_y_smooth
	graze_amt = maxf(0.0, graze_amt - delta * 0.8)
	_place(player_parts, player_pos, player_yaw, player_scale())
	if player_resting or rise_t > 0.0: # lie-down pose: lowered, settled
		var rroot := player_parts["root"] as Node3D
		var lie := 1.0 if player_resting else clampf(rise_t / float(Species.REST["rise_time"]), 0.0, 1.0)
		rroot.scale.y *= lerpf(1.0, 0.68, lie)
		rroot.position.y -= 0.18 * player_scale() * lie
	# Attack motion visuals: leap hop, stomp squash pulse, screech shake.
	if attack_motion_t > 0.0:
		var root := player_parts["root"] as Node3D
		var mt := attack_motion_t / 0.42
		if attack_motion_kind == "leap":
			root.position.y += sin(clampf(1.0 - mt, 0.0, 1.0) * PI) * 1.1 * player_scale()
		elif attack_motion_kind == "stomp":
			root.scale.y *= 1.0 - sin(clampf(1.0 - mt, 0.0, 1.0) * PI) * 0.16
		elif attack_motion_kind == "screech":
			root.position.x += sin(time_alive * 55.0) * 0.05
	if player_parts.get("anim") != null:
		DinoModel.update_anim(player_parts, player_speed_now, delta, 0.0, ("screech" if attack_motion_kind == "screech" and attack_motion_t > 0.0 else attack_clip) if attack_t > 0.0 else "")
	else: # procedural fallback player: code gait
		DinoFactory.animate(player_parts, player_phase,
			clampf(player_speed_now / 9.0, 0.0, 1.0), graze_amt,
			time_alive + player_phase, player_lean, player_pitch,
			("screech" if attack_motion_kind == "screech" and attack_motion_t > 0.0 else attack_clip) if attack_t > 0.0 else "")
	# Species senses (v0.5.0): prey hears/smells raptors, trike watches
	# the herd, raptor smells prey.
	sense_warning = ""
	if player_species in ["raptor", "carno"]:
		var prey_name := ""
		var prey_d := 1e9
		for wd in wild:
			if wd["species"] in ["compy", "trike", "omni"]:
				var rd := Vector2(wd["pos"].x - player_pos.x, wd["pos"].z - player_pos.z).length()
				if rd < prey_d:
					prey_d = rd
					prey_name = String(Species.get_species(wd["species"])["name"])
		if prey_d < float(pst["smell"]):
			sense_warning = "Prey scent: %s nearby" % prey_name
		# Bleeding prey smells stronger: scent range x1.6, named.
		for wd in wild:
			if int(wd.get("bleed_stacks", 0)) > 0:
				var bd := Vector2(wd["pos"].x - player_pos.x, wd["pos"].z - player_pos.z).length()
				if bd < float(pst["smell"]) * 1.6:
					sense_warning = "Blood scent: wounded %s nearby!" % Species.get_species(wd["species"])["name"]
	else:
		for wd in wild:
			if wd["species"] in ["raptor", "carno"]:
				var rd := Vector2(wd["pos"].x - player_pos.x, wd["pos"].z - player_pos.z).length()
				if rd < float(pst["hearing"]):
					sense_warning = "Predator near the herd!" if player_species == "trike" else "You hear a predator close by!"
				elif rd < float(pst["sight"]):
					sense_warning = "Predator scent on the wind…"
	if player_resting:
		if prompt == "" or not prompt.begins_with("Resting — predator"):
			prompt = "Resting… %s REST/T to rise" % ("bleeding staunching · " if player_bleed_stacks > 0 else "healing · ")
	elif player_bleed_stacks > 0:
		prompt = "You're bleeding x%d! REST to stop it" % player_bleed_stacks
	elif latch_active and latch_kind == "raptor":
		prompt = "LATCHED! Stamina draining — POUNCE = JUMP OFF"
	elif not player_latched_by.is_empty():
		prompt = "Raptor latched on! Shake: mash SPRINT / attacks!"
	elif _near_water(player_pos):
		prompt = "Tap DRINK"
	elif is_carnivore():
		prompt = "Tap MEAT" if _nearest_meat_dist() < 4.6 else "Hunt: BITE prey for meat"
	elif player_species == "omni" and _nearest_meat_dist() < 4.6:
		prompt = "Tap MEAT (or graze ferns)"
	elif _nearest_fern_dist() < 4.6:
		prompt = "Tap EAT"
	else:
		prompt = ""

func _nearest_fern_dist() -> float:
	var best := 1e9
	for f in ferns:
		if float(f["amount"]) < 0.35:
			continue
		var d := Vector2(f["pos"].x - player_pos.x, f["pos"].z - player_pos.z).length()
		if d < best:
			best = d
	return best

func _update_stats(delta: float) -> void:
	if dead_t > 0.0:
		return
	var pst := P()
	hunger = maxf(0.0, hunger - delta * float(pst["hunger_drain"]))
	thirst = maxf(0.0, thirst - delta * float(pst["thirst_drain"]))
	if sprint_amt < 0.15 and not latch_active:
		stamina = minf(stamina_pool(), stamina + delta *
			(float(pst["stamina_regen_idle"]) if player_speed_now < 1.0 else float(pst["stamina_regen_move"])))
	if hunger <= 0.0 or thirst <= 0.0:
		hp -= delta * 2.2
	elif hunger > hunger_cap() * 0.45 and thirst > thirst_cap() * 0.45:
		hp = minf(hp_max(), hp + delta * 1.1)
	if hp <= 0.0:
		hp = 0.0
		dead_t = 2.4
		_show_toast("You didn't make it…")

func _respawn() -> void:
	dead_t = 0.0
	growth = maxf(0.0, growth * 0.5)
	hp = hp_max()
	hunger = hunger_cap() * 0.8
	thirst = thirst_cap() * 0.8
	stamina = stamina_pool()
	attack_cds = [0.0, 0.0, 0.0]
	attack_lock_t = 0.0
	player_stun_t = 0.0
	player_slow_t = 0.0
	player_bleed_t = 0.0
	player_bleed_dps = 0.0
	player_bleed_stacks = 0
	player_resting = false
	rest_t = 0.0
	rise_t = 0.0
	latch_target = {}
	latch_t = 0.0
	latch_active = false
	latch_kind = ""
	player_latched_by = {}
	shake_meter = 0.0
	player_pos = Vector3(24, 0, 30)
	player_pos.y = height_at(player_pos.x, player_pos.z)
	player_y_smooth = player_pos.y
	player_vel = Vector3.ZERO
	sprint_amt = 0.0
	cam_focus_init = false
	_place(player_parts, player_pos, player_yaw, player_scale())
	_update_camera(0.0) # snap: never lerp the camera through terrain
	_show_toast("Day %d — a new %s %s" % [day, stage_name(), P()["name"]])

func _is_night() -> bool:
	return day_t < 0.24 or day_t > 0.78

## Ecosystem relations (v0.5.0): wild AI reads the player's species.
## Raptors hunt para/compy players, avoid trike players unless starving
## and the trike is young, never hunt a raptor player (pack mates).
func _raptor_would_hunt_player(raptor_hunger_frac: float) -> bool:
	if not started or dead_t > 0.0:
		return false
	match player_species:
		"para": return stage_idx() <= 2 or raptor_hunger_frac > 0.80
		"compy", "omni": return true
		"trike": return raptor_hunger_frac > 0.82 and stage_idx() <= 1 \
			or raptor_hunger_frac > 0.68 # latch attempt on a tank
		_: return false

## Does this wild prey species flee the player at this distance?
func _prey_flees_player(species: String, dist_player: float) -> bool:
	if not started or dead_t > 0.0:
		return false
	if player_species in ["raptor", "carno"]:
		# Trikes stand and defend vs predator players; small prey flee.
		return species in ["compy", "omni"] and dist_player < 34.0
	if species == "compy" and player_species in ["para", "trike", "omni"]:
		return dist_player < 12.0 and (player_species == "trike" or stage_idx() >= 2)
	return false

## Wild dinos use their kit too (v0.5.1), fairness-capped: unique
## cooldowns run 1.8x the player's, stamina is spent, and the raptor
## pounce is telegraphed by toast when it targets the player.
func _wild_use_attack(d: Dictionary, slot: int) -> Dictionary:
	var atk := Species.attack(d["species"], slot)
	if slot == 1:
		d["atk1_cd"] = float(atk["cooldown"]) * 1.8
	elif slot == 2:
		d["atk2_cd"] = float(atk["cooldown"]) * 1.8
	d["stamina"] = maxf(0.0, float(d["stamina"]) - float(atk["stamina"]))
	d["anim_override"] = String(atk["anim"])
	d["anim_override_t"] = 0.85
	_sound_hook(String(atk["sound"]), d["pos"])
	return atk

## Status effect on the player from a wild attack.
func _apply_effect_player(atk: Dictionary, attacker_species: String = "") -> void:
	match String(atk["effect"]):
		"slow":
			player_slow_t = maxf(player_slow_t, float(atk["effect_dur"]))
			player_slow_mult = minf(player_slow_mult, float(atk["effect_power"]))
		"stun", "knockdown":
			# Pin is brief vs player (fairness); big player species
			# (trike) shrug it to a slow, like wild big dinos.
			if float(P()["mass"]) < 500.0:
				player_stun_t = maxf(player_stun_t, minf(float(atk["effect_dur"]), 0.75))
			else:
				player_slow_t = maxf(player_slow_t, float(atk["effect_dur"]))
				player_slow_mult = minf(player_slow_mult, 0.5)
		"bleed":
			_apply_bleed_player(atk, attacker_species, true)
	if String(atk["effect"]) != "bleed" and attacker_species != "":
		_apply_bleed_player(atk, attacker_species)

## --- v0.6.1 Triceratops herd defence (Cat: "go into defense or
## hostile mode when predators are close not run away") ---
## Steering/formation patterns (arrive, formation slots, face-threat)
## implemented originally after GitHub evaluation — see CREDITS.md.
const TRIKE_DEFEND_R := 30.0 # predator this close: herd stands
const TRIKE_HOSTILE_R := 16.0 # adults advance inside this range
const TRIKE_CLEAR_R := 38.0 # predator beyond this: stand down
const TRIKE_LEASH_R := 24.0 # max chase distance from defend anchor
const TRIKE_FLEE_HP_FRAC := 0.25 # badly wounded: flee
const TRIKE_OVERWHELM_N := 4 # predators within 35m + outnumbered: flee

## Pure decision: none / defend / hostile / flee for one trike.
func _trike_defence_mode(d: Dictionary, pred_d: float, pred_count: int,
		defender_count: int) -> String:
	if pred_d > TRIKE_DEFEND_R:
		return "none"
	var hp_frac := float(d["hp"]) / float(Species.get_species("trike")["hp"])
	if hp_frac < TRIKE_FLEE_HP_FRAC:
		return "flee" # badly wounded
	if pred_count >= TRIKE_OVERWHELM_N and defender_count < pred_count:
		return "flee" # overwhelmed and outnumbered
	if pred_d < TRIKE_HOSTILE_R and float(d["scale"]) >= 0.88:
		return "hostile" # adult: advance on the predator
	return "defend"

## Defensive-front slot: adults outer (toward predator), young inner,
## spread laterally across the front. Rank by size so big trikes
## take the outside of the arc.
func _trike_formation_slot(d: Dictionary, centre: Vector3,
		threat_pos: Vector3) -> Vector3:
	var herd: Array = []
	for o in wild:
		if o["species"] == "trike" and Vector2(o["pos"].x - centre.x,
				o["pos"].z - centre.z).length() < 55.0:
			herd.append(o)
	herd.sort_custom(func(a, b): return float(a["scale"]) > float(b["scale"]))
	var idx := herd.find(d)
	if idx < 0:
		idx = 0
	var n := maxi(herd.size(), 1)
	var to_threat := Vector2(threat_pos.x - centre.x, threat_pos.z - centre.z)
	to_threat = to_threat.normalized() if to_threat.length() > 0.01 else Vector2(0, -1)
	var perp := Vector2(-to_threat.y, to_threat.x)
	var lateral := (float(idx) - float(n - 1) * 0.5) * 4.6
	var adult := float(d["scale"]) >= 0.95
	var depth := 3.0 if adult else -3.5 # adults outer, young sheltered
	var slot := centre + Vector3(to_threat.x, 0, to_threat.y) * depth \
		+ Vector3(perp.x, 0, perp.y) * lateral
	slot.y = height_at(slot.x, slot.z)
	return slot

func _update_wild(delta_in: float) -> void:
	var night := _is_night()
	for d in wild:
		# v0.7.0 far-AI tick staggering: dinos >110m from the player
		# (and not latched/combat) think at ~15Hz with accumulated
		# delta; near dinos keep full rate. Movement/timers use the
		# accumulated step, so behaviour is unchanged, just coarser.
		var delta := delta_in
		var _far_d := Vector2(player_pos.x - d["pos"].x, player_pos.z - d["pos"].z).length()
		if started and _far_d > 110.0 and int(d.get("latched_by", 0)) == 0:
			d["tick_acc"] = float(d.get("tick_acc", 0.0)) + delta_in
			if float(d["tick_acc"]) < 0.066:
				continue
			delta = float(d["tick_acc"])
			d["tick_acc"] = 0.0
		if float(d["hp"]) <= 0.0:
			_kill_wild(d) # gored/bitten to death: carcass + respawn
		d["state_t"] = float(d["state_t"]) - delta
		d["bite_cd"] = maxf(0.0, float(d["bite_cd"]) - delta)
		d["atk_cd"] = maxf(0.0, float(d["atk_cd"]) - delta)
		d["atk1_cd"] = maxf(0.0, float(d["atk1_cd"]) - delta)
		d["atk2_cd"] = maxf(0.0, float(d["atk2_cd"]) - delta)
		d["flee_t"] = maxf(0.0, float(d["flee_t"]) - delta)
		d["latch_cd"] = maxf(0.0, float(d.get("latch_cd", 0.0)) - delta)
		d["buck_shake_t"] = maxf(0.0, float(d.get("buck_shake_t", 0.0)) - delta)
		d["stun_t"] = maxf(0.0, float(d["stun_t"]) - delta)
		d["startle_t"] = maxf(0.0, float(d["startle_t"]) - delta)
		d["slow_t"] = maxf(0.0, float(d["slow_t"]) - delta)
		if float(d["parts"].get("flash_t", 0.0)) > 0.0:
			d["parts"]["flash_t"] = float(d["parts"]["flash_t"]) - delta
			if float(d["parts"]["flash_t"]) <= 0.0:
				DinoModel.set_flash(d["parts"], false)
		if float(d["slow_t"]) <= 0.0:
			d["slow_mult"] = 1.0
		# DoT effects: bleed + compy latch tick through armour lightly
		# (already armour-adjusted on application via dps values).
		if float(d["bleed_t"]) > 0.0:
			# v0.7.2: resting wild dinos staunch instead of draining.
			if bool(d.get("resting", false)):
				d["bleed_t"] = maxf(0.0, float(d["bleed_t"]) - delta * 2.5)
			else:
				d["bleed_t"] = maxf(0.0, float(d["bleed_t"]) - delta)
				d["hp"] = float(d["hp"]) - float(d["bleed_dps"]) * delta
				d["bleed_trail_t"] = float(d.get("bleed_trail_t", 0.0)) + delta
				if float(d["bleed_trail_t"]) > 0.8 and _far_d < 130.0:
					d["bleed_trail_t"] = 0.0
					_spawn_blood_drop(d["pos"], int(d.get("bleed_stacks", 1)))
					_spawn_puff(d["pos"], Color(0.72, 0.12, 0.10, 0.45), 0.6)
			if float(d["bleed_t"]) <= 0.0:
				d["bleed_stacks"] = 0
				d["bleed_dps"] = 0.0
		if float(d["latch_t"]) > 0.0:
			d["latch_t"] = maxf(0.0, float(d["latch_t"]) - delta)
			d["hp"] = float(d["hp"]) - float(d["latch_dps"]) * delta
		# Metabolism: every species drains at its own rate (v0.3.2).
		var wst: Dictionary = Species.get_species(d["species"])
		d["hunger"] = maxf(0.0, float(d["hunger"]) - delta * float(wst["hunger_drain"]))
		d["thirst"] = maxf(0.0, float(d["thirst"]) - delta * float(wst["thirst_drain"]))
		if d["species"] != "raptor" and String(d["state"]) == "graze":
			d["hunger"] = minf(float(wst["hunger_cap"]), float(d["hunger"]) + delta * 3.0)
		if _near_water(d["pos"]):
			d["thirst"] = float(wst["thirst_cap"])
		var pos: Vector3 = d["pos"]
		var species: String = d["species"]
		var to_player := Vector2(player_pos.x - pos.x, player_pos.z - pos.z)
		var dist_player := to_player.length()
		var desired := Vector3.ZERO
		var speed := 0.0
		var graze_target := 0.0

		if species == "raptor" and _update_wild_latch(d, delta):
			continue # latched to a flank: AI suspended
		if species == "raptor":
			_update_raptor(d, delta, night, dist_player)
			continue
		if species == "carno":
			_update_carno(d, delta, night, dist_player)
			continue
		# Herbivores / prey
		d["resting"] = false # re-set below only in rest branches
		var threat: Vector3 = Vector3.INF
		var threat_d := 1e9
		for o in wild:
			if o["species"] in ["raptor", "carno"]:
				var dd := Vector2(o["pos"].x - pos.x, o["pos"].z - pos.z).length()
				if dd < threat_d:
					threat_d = dd
					threat = o["pos"]
		var hst: Dictionary = Species.get_species(species)
		# Detection: bold trike lets threats closer; alert compy bolts early.
		var flee_r := float(hst["sight"]) * lerpf(0.65, 0.40, float(hst["boldness"]))
		# v0.6.1 predator accounting for trike defence: nearest predator
		# is a wild raptor OR a raptor player; count pack + defenders.
		var pred_pos: Vector3 = threat
		var pred_d := threat_d
		var pred_count := 0
		var defender_count := 0
		if species == "trike":
			for o in wild:
				var od := Vector2(o["pos"].x - pos.x, o["pos"].z - pos.z).length()
				if o["species"] in ["raptor", "carno"] and od < 35.0:
					pred_count += 1
				if o["species"] == "trike" and od < 50.0:
					defender_count += 1
			if player_species in ["raptor", "carno"] and started and dead_t <= 0.0:
				if dist_player < 35.0:
					pred_count += 1
				if dist_player < pred_d:
					pred_d = dist_player
					pred_pos = player_pos
			# Trike player: herd mates join defence around the player
			# when a raptor threatens the player, even if it is still
			# beyond this trike's own trigger radius.
			if player_species == "trike" and started and dead_t <= 0.0 \
					and dist_player < 55.0 and threat_d < 1e8:
				var threat_to_player := Vector2(threat.x - player_pos.x,
					threat.z - player_pos.z).length()
				if threat_to_player < TRIKE_DEFEND_R and threat_to_player < pred_d:
					pred_d = threat_to_player
					pred_pos = threat
		var defence_mode := "none"
		if species == "trike":
			defence_mode = _trike_defence_mode(d, pred_d, pred_count, defender_count)
			# Hysteresis: once standing, hold until predator clears 38m
			# (wounded/overwhelmed flee still wins via the mode above).
			if defence_mode == "none" and pred_d < TRIKE_CLEAR_R \
					and String(d["state"]) in ["defend", "hostile"]:
				defence_mode = "hostile" if pred_d < TRIKE_HOSTILE_R \
					and float(d["scale"]) >= 0.88 else "defend"
			if defence_mode in ["defend", "hostile"] \
					and String(d["state"]) not in ["defend", "hostile"]:
				if d["defend_anchor"] == Vector3.INF:
					d["defend_anchor"] = pos
				if herd_toast_cd <= 0.0 and dist_player < 60.0 and started:
					herd_toast_cd = 20.0
					_show_toast("The herd turns to face you!" \
						if player_species in ["raptor", "carno"] \
						else "The herd turns to face the predators!")
			elif pred_d > TRIKE_CLEAR_R:
				d["defend_anchor"] = Vector3.INF
				d["face_yaw"] = -999.0
		# Trike herd defence (kit): STOMP shockwave when a raptor is
		# close and the unique is ready, else GORE in horn range.
		if species == "trike" and pred_d < 5.5 and float(d["atk2_cd"]) <= 0.0 \
				and float(d["stamina"]) >= float(Species.attack("trike", 2)["stamina"]):
			var stomp := _wild_use_attack(d, 2)
			for o in wild:
				if o["species"] in ["raptor", "carno"] and Vector2(o["pos"].x - pos.x, o["pos"].z - pos.z).length() < float(stomp["range"]):
					o["hp"] = float(o["hp"]) - Species.damage_taken(o["species"], float(stomp["damage"]))
					o["vel"] = Vector3(o["pos"].x - pos.x, 0, o["pos"].z - pos.z).normalized() * float(stomp["knockback"])
					_apply_effect_wild(o, stomp, 1.0, "trike")
					o["flee_t"] = 4.0
					o["hunt_t"] = -8.0
			if player_species in ["raptor", "carno"] and started and dead_t <= 0.0 and dist_player < float(stomp["range"]):
				if latch_active and latch_target == d:
					_detach_player_latch("buck") # stomp shakes the latch loose
				_damage_player(Species.damage_taken(player_species, float(stomp["damage"])), pos)
				player_vel += Vector3(player_pos.x - pos.x, 0, player_pos.z - pos.z).normalized() * float(stomp["knockback"])
				_apply_effect_player(stomp, "trike")
				_show_toast("The Triceratops stomped you!")
			elif dist_player < 60.0:
				_show_toast("The Triceratops stomped!")
		elif species == "trike" and threat_d < 4.6 and float(d["atk_cd"]) <= 0.0:
			for o in wild:
				if o["species"] in ["raptor", "carno"] and Vector2(o["pos"].x - pos.x, o["pos"].z - pos.z).length() < 4.6:
					d["atk_cd"] = float(hst["attack_cd"])
					var gore := _wild_use_attack(d, 1)
					o["hp"] = float(o["hp"]) - Species.damage_taken(o["species"], float(gore["damage"]))
					var kaway := Vector3(o["pos"].x - pos.x, 0, o["pos"].z - pos.z).normalized()
					o["vel"] = kaway * float(gore["knockback"])
					_apply_effect_wild(o, gore, 1.0, "trike")
					o["flee_t"] = 4.0
					o["hunt_t"] = -8.0
					if dist_player < 60.0:
						_show_toast("The Triceratops gored a raptor!")
					break
		# Compy kit defence: SCREECH startles a close raptor, POUNCE
		# is a leap away when it gets really close.
		if species == "compy" and threat_d < 14.0 and float(d["atk2_cd"]) <= 0.0 \
				and float(d["stamina"]) >= float(Species.attack("compy", 2)["stamina"]):
			var screech := _wild_use_attack(d, 2)
			for o in wild:
				if o["species"] == "raptor" and Vector2(o["pos"].x - pos.x, o["pos"].z - pos.z).length() < float(screech["range"]):
					_apply_effect_wild(o, screech, 1.0, "compy")
					o["flee_t"] = maxf(float(o["flee_t"]), 1.4)
					o["hunt_t"] = minf(float(o["hunt_t"]), -3.0)
		elif species == "compy" and threat_d < 6.0 and float(d["atk1_cd"]) <= 0.0 \
				and float(d["stamina"]) >= float(Species.attack("compy", 1)["stamina"]):
			_wild_use_attack(d, 1)
			var leap_away := Vector2(pos.x - threat.x, pos.z - threat.z).normalized()
			d["vel"] = Vector3(leap_away.x, 0, leap_away.y) * 13.0
		# Trike herd defence vs a raptor PLAYER in horn range.
		if species == "trike" and player_species in ["raptor", "carno"] and started \
				and dead_t <= 0.0 and dist_player < 4.6 and float(d["atk_cd"]) <= 0.0 \
				and not latch_active: # latched: buck attempts instead of gore
			d["atk_cd"] = float(hst["attack_cd"])
			var gore_p := _wild_use_attack(d, 1)
			_damage_player(Species.damage_taken(player_species, float(gore_p["damage"])), pos)
			player_vel += Vector3(player_pos.x - pos.x, 0, player_pos.z - pos.z).normalized() * float(gore_p["knockback"])
			_apply_effect_player(gore_p, "trike")
			_show_toast("The Triceratops gored you!")
		if _prey_flees_player(species, dist_player) and dist_player < threat_d:
			threat = player_pos
			threat_d = dist_player
		if species == "trike" and defence_mode in ["defend", "hostile"]:
			# STAND: face the predator, head lowered, front formation.
			d["state"] = defence_mode
			graze_target = 0.6 # head-down threat display
			var to_pred := Vector2(pred_pos.x - pos.x, pred_pos.z - pos.z)
			var pred_dir := to_pred.normalized() if to_pred.length() > 0.01 else Vector2(0, -1)
			d["face_yaw"] = atan2(-pred_dir.x, -pred_dir.y)
			# Paw the ground now and then while the predator is close.
			d["paw_t"] = float(d["paw_t"]) - delta
			if float(d["paw_t"]) <= 0.0 and pred_d < 18.0:
				d["paw_t"] = rng.randf_range(2.5, 4.5)
				if float(d["anim_override_t"]) <= 0.0:
					d["anim_override"] = "attack"
					d["anim_override_t"] = 0.5
			var anchor: Vector3 = d["defend_anchor"]
			if anchor == Vector3.INF:
				anchor = pos
				d["defend_anchor"] = pos
			var leash_d := Vector2(pos.x - anchor.x, pos.z - anchor.z).length()
			if defence_mode == "hostile" and pred_d > 4.0 \
					and (leash_d < TRIKE_LEASH_R or pred_d < 6.0):
				# Advance / short chase: drive the predator off, then
				# the leash pulls the trike back to the herd.
				desired = Vector3(pred_dir.x, 0, pred_dir.y)
				speed = Species.sprint_top("trike", float(d["scale"])) * 0.85
			elif leash_d > TRIKE_LEASH_R and pred_d >= 6.0:
				var to_anchor := Vector2(anchor.x - pos.x, anchor.z - pos.z)
				desired = Vector3(to_anchor.normalized().x, 0, to_anchor.normalized().y)
				speed = float(hst["top_speed"]) * float(d["scale"])
			else:
				# Arrive at the defensive-front slot (adults outer).
				var centre := player_pos if player_species == "trike" and started else anchor
				var slot := _trike_formation_slot(d, centre, pred_pos)
				var to_slot := Vector2(slot.x - pos.x, slot.z - pos.z)
				if to_slot.length() > 1.2:
					desired = Vector3(to_slot.normalized().x, 0, to_slot.normalized().y)
					speed = float(hst["top_speed"]) * float(d["scale"]) \
						* clampf(to_slot.length() / 8.0, 0.35, 1.0) # arrive
				else:
					speed = 0.0 # hold the line, facing the predator
		elif species == "trike" and defence_mode == "flee":
			# Only badly wounded (<25% HP) or overwhelmed trikes run.
			d["state"] = "flee"
			d["face_yaw"] = -999.0
			var away_t := Vector2(pos.x - pred_pos.x, pos.z - pred_pos.z).normalized()
			desired = Vector3(away_t.x, 0, away_t.y)
			speed = Species.sprint_top(species, float(d["scale"])) if float(d["stamina"]) > 1.0 else float(hst["top_speed"]) * float(d["scale"])
		elif threat_d < flee_r and species != "trike":
			d["state"] = "flee"
			var away := Vector2(pos.x - threat.x, pos.z - threat.z).normalized()
			if species == "compy":
				away = away.rotated(sin(time_alive * 3.1 + float(d["phase"])) * 0.7)
			desired = Vector3(away.x, 0, away.y)
			# Flee at sprint top while stamina lasts, else cruise top.
			speed = Species.sprint_top(species, float(d["scale"])) if float(d["stamina"]) > 1.0 else float(hst["top_speed"]) * float(d["scale"])
		elif started and species == player_species and species in ["trike", "compy", "omni"] \
				and dist_player > (20.0 if species == "trike" else 13.0):
			# Herd/flock mates drift after the player, graze when close.
			d["state"] = "wander"
			var to_p2 := Vector2(player_pos.x - pos.x, player_pos.z - pos.z)
			desired = Vector3(to_p2.normalized().x, 0, to_p2.normalized().y)
			speed = float(hst["wander_speed"]) * float(d["scale"]) * 1.7
			if dist_player > 55.0:
				speed = Species.sprint_top(species, float(d["scale"])) * 0.8
		elif (int(d.get("bleed_stacks", 0)) > 0 or float(d["hp"]) < float(hst["hp"]) * 0.45) \
				and threat_d > flee_r * 1.6 and float(d["flee_t"]) <= 0.0:
			# v0.7.2 wounded rest: lie down, staunch bleed, heal.
			d["state"] = "rest"
			d["resting"] = true
			speed = 0.0
			graze_target = 0.3
			d["hp"] = minf(float(hst["hp"]), float(d["hp"]) + float(hst["hp"]) * float(Species.REST["heal_frac"]) * delta)
		elif night and float(hst["night_activity"]) < 0.5:
			d["state"] = "rest"
			d["resting"] = true
			speed = 0.0
			graze_target = 0.35
		else:
			if float(d["state_t"]) <= 0.0:
				var hungry_frac := float(d["hunger"]) / float(hst["hunger_cap"])
				d["state"] = "wander" if rng.randf() < lerpf(0.25, 0.60, hungry_frac) else "graze"
				d["state_t"] = rng.randf_range(2.5, 6.0)
				if d["state"] == "wander":
					var t: Vector3
					if float(d["thirst"]) < float(hst["thirst_cap"]) * 0.35:
						var la := atan2(pos.z - LAKE_C.z, pos.x - LAKE_C.x)
						t = LAKE_C + Vector3(cos(la), 0, sin(la)) * (LAKE_R + 7.0) # to the shore
					else:
						var a := rng.randf() * TAU
						t = pos + Vector3(cos(a) * rng.randf_range(8, 30), 0, sin(a) * rng.randf_range(8, 30))
					if Vector2(t.x, t.z).length() < WORLD_R - 12 and height_at(t.x, t.z) > 0.3:
						d["target"] = t
			if d["state"] == "wander":
				var to_t := Vector2(d["target"].x - pos.x, d["target"].z - pos.z)
				if to_t.length() > 2.0:
					desired = Vector3(to_t.normalized().x, 0, to_t.normalized().y)
					speed = float(hst["wander_speed"]) * float(d["scale"])
				else:
					d["state"] = "graze"
			else:
				graze_target = 1.0 if species == "trike" else 0.6
		_move_dino(d, desired, speed, graze_target, delta)

## Wild Carnotaurus (v0.8.0): horned sprint predator. Hunts compy/
## omni and vulnerable players; trike herd defence is its counter.
func _update_carno(d: Dictionary, delta: float, _night: bool, dist_player: float) -> void:
	var pos: Vector3 = d["pos"]
	var cst: Dictionary = Species.get_species("carno")
	var hunger_frac := 1.0 - float(d["hunger"]) / float(cst["hunger_cap"])
	var aggro_r := float(cst["sight"]) * lerpf(0.85, 1.25, hunger_frac)
	var prey_pos := Vector3.INF
	var prey_d := 1e9
	var prey_is_player := false
	var prey_dict: Dictionary = {}
	var player_prey: bool = started and dead_t <= 0.0 and dist_player < aggro_r and (
		player_species in ["compy", "omni"] or (player_species == "para" and (stage_idx() <= 2 or hunger_frac > 0.75))
		or (player_species == "trike" and hunger_frac > 0.85 and stage_idx() <= 1)
		or (player_species == "raptor" and hunger_frac > 0.8))
	if player_prey:
		prey_pos = player_pos; prey_d = dist_player; prey_is_player = true
	else:
		for o in wild:
			if o["species"] in ["compy", "omni"]:
				var dd := Vector2(o["pos"].x - pos.x, o["pos"].z - pos.z).length()
				if int(o.get("bleed_stacks", 0)) > 0:
					dd *= 0.55
				if dd < prey_d:
					prey_d = dd; prey_pos = o["pos"]; prey_dict = o
	var desired := Vector3.ZERO
	var speed := 0.0
	if float(d["flee_t"]) > 0.0 or float(d["hp"]) < float(cst["hp"]) * float(cst["flee_threshold"]):
		d["state"] = "flee"
		var away := Vector2(pos.x - player_pos.x, pos.z - player_pos.z).normalized()
		desired = Vector3(away.x, 0, away.y)
		speed = Species.sprint_top("carno", float(d["scale"]))
	elif prey_d < aggro_r and not _in_deep_water(prey_pos):
		d["state"] = "hunt"
		d["hunt_t"] = float(d["hunt_t"]) + delta
		if float(d["hunt_t"]) > lerpf(10.0, 16.0, hunger_frac) or float(d["stamina"]) <= 0.5:
			d["state"] = "prowl"; d["hunt_t"] = -7.0
		else:
			var to_p := Vector2(prey_pos.x - pos.x, prey_pos.z - pos.z)
			desired = Vector3(to_p.normalized().x, 0, to_p.normalized().y)
			speed = Species.sprint_top("carno", float(d["scale"]))
			if float(d["stamina"]) <= 1.0:
				speed = float(cst["top_speed"]) * float(d["scale"])
			# HEADBUTT dash from mid-range, else BITE in range.
			if prey_d > 5.0 and prey_d < 11.0 and float(d["atk1_cd"]) <= 0.0 and float(d["stamina"]) >= 30.0:
				var hb := _wild_use_attack(d, 1)
				var leap := Vector2(prey_pos.x - pos.x, prey_pos.z - pos.z).normalized()
				d["vel"] = Vector3(leap.x, 0, leap.y) * float(hb["dash"])
				if prey_is_player:
					var land := clampf(1.1 - prey_d / 11.0 * 0.45, 0.6, 1.0)
					_damage_player(Species.damage_taken(player_species, float(hb["damage"]) * land), pos)
					_apply_effect_player(hb, "carno")
					_show_toast("A Carnotaurus headbutts you!")
				elif not prey_dict.is_empty():
					prey_dict["hp"] = float(prey_dict["hp"]) - Species.damage_taken(prey_dict["species"], float(hb["damage"]))
					_apply_effect_wild(prey_dict, hb, 1.0, "carno")
			elif prey_d < 3.4 and float(d["bite_cd"]) <= 0.0:
				d["bite_cd"] = float(cst["attack_cd"])
				d["anim_override"] = "attack"; d["anim_override_t"] = 0.85
				_sound_hook("carno_bite", pos)
				if prey_is_player:
					_damage_player(Species.damage_taken(player_species, float(cst["damage"])), pos)
					_apply_bleed_player(Species.attack("carno", 0), "carno")
					_show_toast("A Carnotaurus bit you! Run!")
				elif not prey_dict.is_empty():
					_kill_prey(prey_pos)
					d["hunger"] = float(cst["hunger_cap"]); d["hunt_t"] = -8.0
	else:
		d["hunt_t"] = minf(0.0, float(d["hunt_t"]) + delta)
		if started and player_species == "carno" and dist_player > 18.0:
			d["state"] = "prowl"
			var to_pp := Vector2(player_pos.x - pos.x, player_pos.z - pos.z)
			desired = Vector3(to_pp.normalized().x, 0, to_pp.normalized().y)
			speed = float(cst["wander_speed"]) * float(d["scale"]) * 1.8
			_move_dino(d, desired, speed, 0.0, delta)
			return
		if float(d["state_t"]) <= 0.0:
			d["state"] = "prowl"; d["state_t"] = rng.randf_range(3, 7)
			var a := rng.randf() * TAU
			var t := pos + Vector3(cos(a) * rng.randf_range(15, 45), 0, sin(a) * rng.randf_range(15, 45))
			if Vector2(t.x, t.z).length() < WORLD_R - 10 and height_at(t.x, t.z) > 0.3:
				d["target"] = t
		var to_t := Vector2(d["target"].x - pos.x, d["target"].z - pos.z)
		if to_t.length() > 2.5:
			desired = Vector3(to_t.normalized().x, 0, to_t.normalized().y)
			speed = float(cst["wander_speed"]) * float(d["scale"])
	_move_dino(d, desired, speed, 0.0, delta)

func _update_raptor(d: Dictionary, delta: float, night: bool, dist_player: float) -> void:
	var pos: Vector3 = d["pos"]
	var desired := Vector3.ZERO
	var speed := 0.0
	var rst: Dictionary = Species.get_species("raptor")
	# Senses: sight by day, smell + night boldness after dark; a hungry
	# raptor ranges further (aggression scaled by empty stomach).
	var hunger_frac := 1.0 - float(d["hunger"]) / float(rst["hunger_cap"])
	var aggro_r := float(rst["sight"]) * (float(rst["night_activity"]) if night else 1.0)
	aggro_r = maxf(aggro_r, float(rst["smell"]) * 0.62) * lerpf(0.85, 1.20, hunger_frac)
	# v0.7.2 blood scent: bleeding player/prey is tracked from further.
	if player_bleed_stacks > 0 and _raptor_would_hunt_player(hunger_frac):
		aggro_r *= 1.45
	# Choose prey: player if close/small, else nearest compy
	var prey_pos := Vector3.INF
	var prey_d := 1e9
	var prey_is_player := false
	var prey_host: Dictionary = {}
	if dist_player < aggro_r and _raptor_would_hunt_player(hunger_frac):
		prey_pos = player_pos
		prey_d = dist_player
		prey_is_player = true
	else:
		for o in wild:
			if o["species"] in ["compy", "omni"]:
				var dd := Vector2(o["pos"].x - pos.x, o["pos"].z - pos.z).length()
				if int(o.get("bleed_stacks", 0)) > 0:
					dd *= 0.55 # bleeding prey preferred (blood scent)
				if dd < prey_d:
					prey_d = dd
					prey_pos = o["pos"]
		# Starving raptor with no small prey: latch onto a trike flank.
		if prey_d >= aggro_r and hunger_frac > 0.72 and float(d.get("latch_cd", 0.0)) <= 0.0:
			for o in wild:
				if o["species"] == "trike" and int(o.get("latched_by", 0)) == 0:
					var dd2 := Vector2(o["pos"].x - pos.x, o["pos"].z - pos.z).length()
					if dd2 < prey_d and dd2 < aggro_r * 0.75:
						prey_d = dd2
						prey_pos = o["pos"]
						prey_host = o
	if float(d["flee_t"]) > 0.0 or float(d["startle_t"]) > 0.0 or float(d["hp"]) < float(rst["hp"]) * float(rst["flee_threshold"]):
		# Gored/kicked off or badly hurt: break away and recover.
		d["state"] = "flee"
		var threat_pos := player_pos
		var td := 1e9
		for o in wild:
			if o["species"] == "trike":
				var dd := Vector2(o["pos"].x - pos.x, o["pos"].z - pos.z).length()
				if dd < td:
					td = dd
					threat_pos = o["pos"]
		var away := Vector2(pos.x - threat_pos.x, pos.z - threat_pos.z).normalized()
		desired = Vector3(away.x, 0, away.y)
		speed = Species.sprint_top("raptor", float(d["scale"])) if float(d["stamina"]) > 1.0 else float(rst["top_speed"])
		if float(d["hp"]) < float(rst["hp"]) * float(rst["flee_threshold"]):
			d["hp"] = minf(float(rst["hp"]), float(d["hp"]) + delta * 1.5) # lick wounds
	elif prey_d < aggro_r and not _in_deep_water(prey_pos):
		d["state"] = "hunt"
		d["hunt_t"] = float(d["hunt_t"]) + delta
		# Endurance is the raptor's weakness: burst ends with its stamina,
		# sooner when well-fed, later when starving.
		if float(d["hunt_t"]) > lerpf(9.0, 15.0, hunger_frac) or float(d["stamina"]) <= 0.5:
			d["state"] = "prowl"
			d["hunt_t"] = -6.0 # cooldown before hunting again
		else:
			# Lead the target slightly
			var lead := prey_pos
			if prey_is_player:
				lead += Vector3(-sin(player_yaw), 0, -cos(player_yaw)) * player_speed_now * 0.35
			var to_p := Vector2(lead.x - pos.x, lead.z - pos.z)
			desired = Vector3(to_p.normalized().x, 0, to_p.normalized().y)
			# v0.6.0 spacing/circling: bite on cooldown at mid range ->
			# strafe-orbit the prey instead of face-tanking, then re-engage.
			if prey_d > 3.2 and prey_d < 8.5 and float(d["bite_cd"]) > 0.35 \
					and float(d["atk1_cd"]) > 0.0:
				var orbit_dir := 1.0 if int(float(d["phase"]) * 10.0) % 2 == 0 else -1.0
				var tang := Vector2(-desired.z, desired.x) * orbit_dir
				desired = (desired * 0.45 + Vector3(tang.x, 0, tang.y) * 0.9).normalized()
			speed = Species.sprint_top("raptor", float(d["scale"])) * (1.06 if night else 1.0)
			if float(d["stamina"]) <= 1.0:
				speed = float(rst["top_speed"]) * float(d["scale"])
			# Kit: POUNCE from mid-range (telegraphed, long wild
			# cooldown), SLASH up close sometimes, else BITE.
			if prey_d > 5.0 and prey_d < 10.5 and float(d["atk1_cd"]) <= 0.0 \
					and float(d["stamina"]) >= float(Species.attack("raptor", 1)["stamina"]) + 18.0:
				var pounce := _wild_use_attack(d, 1)
				var leap_dir := Vector2(prey_pos.x - pos.x, prey_pos.z - pos.z).normalized()
				d["vel"] = Vector3(leap_dir.x, 0, leap_dir.y) * float(pounce["dash"])
				if prey_is_player:
					# Lands if the player doesn't change line: damage
					# scaled by how close the leap starts (fairness).
					var land := clampf(1.15 - prey_d / 10.5 * 0.5, 0.55, 1.0)
					_damage_player(Species.damage_taken(player_species, float(pounce["damage"]) * land), pos)
					if _is_larger_host(player_species) and player_latched_by.is_empty() \
							and float(d.get("latch_cd", 0.0)) <= 0.0 and dead_t <= 0.0:
						_attach_wild_latch(d, {}, true) # flank latch (v0.6.2)
					else:
						_show_toast("A raptor pounces!")
						_apply_effect_player(pounce, "raptor")
				elif not prey_host.is_empty():
					prey_host["hp"] = float(prey_host["hp"]) - Species.damage_taken("trike", float(pounce["damage"]))
					_attach_wild_latch(d, prey_host, false)
				else:
					_kill_prey(prey_pos)
					d["hunger"] = float(rst["hunger_cap"])
					d["hunt_t"] = -8.0
			elif prey_d < 2.8 and float(d["atk2_cd"]) <= 0.0 and prey_is_player \
					and float(d["stamina"]) >= float(Species.attack("raptor", 2)["stamina"]):
				var slash := _wild_use_attack(d, 2)
				_damage_player(Species.damage_taken(player_species, float(slash["damage"])), pos)
				_apply_effect_player(slash, "raptor")
				_show_toast("A raptor slashed you — you're bleeding!")
			elif prey_d < 2.6 and float(d["bite_cd"]) <= 0.0 and prey_host.is_empty():
				d["bite_cd"] = float(rst["attack_cd"])
				d["anim_override"] = "attack"
				d["anim_override_t"] = 0.85
				_sound_hook("raptor_bite", pos)
				if prey_is_player:
					_damage_player(Species.damage_taken(player_species, float(rst["damage"])), pos)
					_apply_bleed_player(Species.attack("raptor", 0), "raptor")
					var kb := Vector3(player_pos.x - pos.x, 0, player_pos.z - pos.z).normalized()
					player_vel += kb * float(rst["damage"]) * 0.06 # light predator, small shove
					_show_toast("A raptor bit you! Run!")
				else:
					_kill_prey(prey_pos)
					d["hunger"] = float(rst["hunger_cap"]) # fed: stops hunting
					d["hunt_t"] = -8.0
	else:
		d["hunt_t"] = minf(0.0, float(d["hunt_t"]) + delta)
		if started and player_species == "raptor" and dist_player > 16.0:
			# Pack mates lope after a raptor player between hunts.
			d["state"] = "prowl"
			var to_pp := Vector2(player_pos.x - pos.x, player_pos.z - pos.z)
			desired = Vector3(to_pp.normalized().x, 0, to_pp.normalized().y)
			speed = float(rst["wander_speed"]) * float(d["scale"]) * 1.8
			_move_dino(d, desired, speed, 0.0, delta)
			return
		if float(d["state_t"]) <= 0.0:
			d["state"] = "prowl"
			d["state_t"] = rng.randf_range(3, 7)
			var a := rng.randf() * TAU
			var t := pos + Vector3(cos(a) * rng.randf_range(15, 45), 0, sin(a) * rng.randf_range(15, 45))
			if Vector2(t.x, t.z).length() < WORLD_R - 10 and height_at(t.x, t.z) > 0.3:
				d["target"] = t
		var to_t := Vector2(d["target"].x - pos.x, d["target"].z - pos.z)
		if to_t.length() > 2.5:
			desired = Vector3(to_t.normalized().x, 0, to_t.normalized().y)
			speed = float(rst["wander_speed"]) * float(d["scale"])
	_move_dino(d, desired, speed, 0.0, delta)

func _kill_prey(at: Vector3) -> void:
	for o in wild:
		if o["species"] in ["compy", "omni"] and Vector2(o["pos"].x - at.x, o["pos"].z - at.z).length() < 3.0:
			_kill_wild(o) # carcass stays for scavenging / raptor player
			return

func _move_dino(d: Dictionary, desired: Vector3, speed: float, graze_target: float, delta: float) -> void:
	var st: Dictionary = Species.get_species(d["species"])
	var pos: Vector3 = d["pos"]
	# Separation from neighbours
	var sep := Vector3.ZERO
	for o in wild:
		if o == d:
			continue
		var diff := Vector2(pos.x - o["pos"].x, pos.z - o["pos"].z)
		var dd := diff.length()
		var sep_r := float(st["radius"]) + float(Species.get_species(o["species"])["radius"]) + 2.2
		if dd > 0.01 and dd < sep_r:
			sep += Vector3(diff.normalized().x, 0, diff.normalized().y) * (sep_r - dd) * 0.55
	if started:
		var diffp := Vector2(pos.x - player_pos.x, pos.z - player_pos.z)
		if diffp.length() > 0.01 and diffp.length() < 2.6 and d["species"] not in ["raptor", "carno"]:
			sep += Vector3(diffp.normalized().x, 0, diffp.normalized().y) * 0.8
	var spd_want := speed
	var want_vel := desired * speed + sep * 2.2
	if float(d["slow_t"]) > 0.0:
		want_vel *= float(d["slow_mult"])
	if int(d.get("latched_by", 0)) > 0:
		want_vel *= 0.78 # raptor drag on the host
	if float(d["stun_t"]) > 0.0:
		want_vel = Vector3.ZERO # stunned/knocked down: no steering
	var ground_h := height_at(pos.x, pos.z)
	if ground_h < WATER_Y - 0.7:
		want_vel *= float(st["swim_mult"])
	elif ground_h < WATER_Y + 0.12:
		want_vel *= float(st["wade_mult"])
	# Species accel, scaled by urgency: wander ambles, flight/hunt launches.
	var urgency := clampf(speed / maxf(Species.sprint_top(d["species"], float(d["scale"])), 0.1), 0.0, 1.0)
	var accel := float(st["accel"]) * lerpf(0.35, 1.0, urgency)
	var vel: Vector3 = d["vel"]
	vel = vel.move_toward(want_vel, accel * delta)
	pos += vel * delta
	pos = _collide(pos, float(st["radius"]) * float(d["scale"]))
	# Soft bounds steering, then hard clamp
	var dist_c := Vector2(pos.x, pos.z).length()
	if dist_c > WORLD_R - 10.0:
		vel += Vector3(-pos.x, 0, -pos.z).normalized() * (dist_c - (WORLD_R - 10.0)) * 1.8 * delta
	if dist_c > WORLD_R:
		pos.x *= WORLD_R / dist_c
		pos.z *= WORLD_R / dist_c
	var target_y := maxf(height_at(pos.x, pos.z), WATER_Y - 0.5)
	pos.y = lerpf(pos.y, target_y, damp_k(14.0, delta)) if absf(target_y - pos.y) < 2.5 else target_y
	# v0.7.0 stuck recovery: wanting to move but barely progressing
	# (wedged on a trunk/rock/shore) -> sidestep nudge + retarget.
	if speed > 1.0 and spd_want > 1.0:
		var moved := Vector2(pos.x - float(d.get("last_x", pos.x)), pos.z - float(d.get("last_z", pos.z))).length()
		if moved < speed * delta * 0.25:
			d["stuck_t"] = float(d.get("stuck_t", 0.0)) + delta
			if float(d["stuck_t"]) > 1.2:
				d["stuck_t"] = 0.0
				var side := Vector3(-desired.z, 0, desired.x) * (1.0 if rng.randf() < 0.5 else -1.0)
				pos += side * 1.6
				pos = _collide(pos, float(st["radius"]) * float(d["scale"]))
				d["state_t"] = 0.0 # pick a fresh wander target next think
		else:
			d["stuck_t"] = 0.0
	d["last_x"] = pos.x
	d["last_z"] = pos.z
	d["pos"] = pos
	d["vel"] = vel
	var spd := Vector2(vel.x, vel.z).length()
	d["speed_now"] = spd
	# Wild stamina: sprinting drains the pool, anything else refills it.
	if spd > float(st["top_speed"]) * float(d["scale"]):
		d["stamina"] = maxf(0.0, float(d["stamina"]) - delta * float(st["stamina_drain"]))
	else:
		d["stamina"] = minf(float(st["stamina_pool"]), float(d["stamina"]) + delta *
			(float(st["stamina_regen_idle"]) if spd < 1.0 else float(st["stamina_regen_move"])))
	if float(d.get("face_yaw", -999.0)) > -900.0:
		# v0.6.1 trike defence: face the predator even while shuffling
		# sideways into formation or standing still.
		var fyaw := wrapf(float(d["face_yaw"]) - float(d["yaw"]), -PI, PI)
		d["yaw"] = float(d["yaw"]) + clampf(fyaw,
			-float(st["turn_low"]) * delta, float(st["turn_low"]) * delta)
	elif spd > 0.4:
		var target_yaw := atan2(-vel.x, -vel.z)
		var turn_rate := lerpf(float(st["turn_low"]), float(st["turn_high"]),
			clampf(spd / maxf(Species.sprint_top(d["species"], float(d["scale"])), 0.1), 0.0, 1.0))
		var dyaw := wrapf(target_yaw - float(d["yaw"]), -PI, PI)
		d["yaw"] = float(d["yaw"]) + clampf(dyaw, -turn_rate * delta, turn_rate * delta)
	d["phase"] = float(d["phase"]) + spd * delta * (2.5 / float(d["scale"]))
	d["graze"] = lerpf(float(d["graze"]), graze_target, damp_k(3.0, delta))
	_place(d["parts"], pos, float(d["yaw"]), float(d["scale"]))
	var lean := clampf(wrapf(atan2(-vel.x, -vel.z) - float(d["yaw"]), -PI, PI) * 0.12, -0.12, 0.12) if spd > 0.4 else 0.0
	if float(d["anim_override_t"]) > 0.0:
		d["anim_override_t"] = float(d["anim_override_t"]) - delta
		if float(d["anim_override_t"]) <= 0.0:
			d["anim_override"] = ""
	var dist_p := Vector2(player_pos.x - pos.x, player_pos.z - pos.z).length()
	if d["parts"].get("anim") != null:
		DinoModel.update_anim(d["parts"], spd, delta, dist_p, String(d["anim_override"]))
	else: # procedural fallback keeps code gait; detail LOD beyond 55m
		if d["parts"].has("detail"):
			var show_detail := dist_p < 55.0
			for n in d["parts"]["detail"]:
				(n as Node3D).visible = show_detail
		DinoFactory.animate(d["parts"], float(d["phase"]), clampf(spd / 9.0, 0.0, 1.0),
			float(d["graze"]), time_alive + float(d["phase"]), lean, 0.0,
			String(d["anim_override"]))

func _update_sun() -> void:
	# day_t 0.25 sunrise, 0.5 noon, 0.75 sunset
	var sun_ang := (day_t - 0.25) / 0.5 * PI # 0 at sunrise, PI at sunset
	var elev := sin(sun_ang)
	var azim := lerpf(-1.25, 1.25, clampf((day_t - 0.25) / 0.5, 0.0, 1.0))
	sun.rotation = Vector3(-maxf(elev, -0.25) * 1.15 - 0.12, azim, 0.35)
	var day_amt := clampf(elev * 1.6, 0.0, 1.0)
	var dusk_amt := clampf(1.0 - absf(elev) * 2.6, 0.0, 1.0) * (1.0 if elev > -0.12 else 0.25)
	sun.light_energy = lerpf(0.16, 1.25, day_amt) # v0.9.0 punchier key for toon bands
	# v0.4.2: dusk was orange-brown murk (Cat 18:24 shot) — gentler
	# warm lerps so greens/blues keep separation at golden hour.
	sun.light_color = Color(0.55, 0.65, 0.95).lerp(Color(1.0, 0.97, 0.90), day_amt).lerp(Color(1.0, 0.64, 0.40), dusk_amt * 0.45)
	# v0.9.0 vivid sky palette: deeper saturated noon blue, pale
	# horizon, warm dusk kept blue-retaining (v0.4.2 lesson).
	sky_top_col = Color(0.015, 0.03, 0.10).lerp(Color(0.10, 0.38, 0.85), day_amt).lerp(Color(0.26, 0.24, 0.50), dusk_amt * 0.35)
	sky_horizon_col = Color(0.06, 0.09, 0.18).lerp(Color(0.62, 0.80, 0.92), day_amt).lerp(Color(0.96, 0.52, 0.28), dusk_amt * 0.80)
	if sky_mat != null:
		sky_mat.set_shader_parameter("top_color", sky_top_col)
		sky_mat.set_shader_parameter("horizon_color", sky_horizon_col)
		sky_mat.set_shader_parameter("ground_color",
			Color(0.05, 0.08, 0.06).lerp(Color(0.16, 0.26, 0.15), day_amt))
		sky_mat.set_shader_parameter("sun_color", sun.light_color)
		sky_mat.set_shader_parameter("cloud_color",
			Color(0.16, 0.20, 0.32).lerp(Color(1.02, 1.0, 0.98), day_amt).lerp(Color(1.0, 0.72, 0.55), dusk_amt * 0.5))
		sky_mat.set_shader_parameter("cloud_shadow",
			Color(0.08, 0.11, 0.20).lerp(Color(0.58, 0.68, 0.84), day_amt).lerp(Color(0.55, 0.42, 0.52), dusk_amt * 0.45))
		sky_mat.set_shader_parameter("cloud_amount", 0.42)
		sky_mat.set_shader_parameter("stars_amount",
			clampf(1.0 - day_amt * 2.2, 0.0, 1.0) * (1.0 - dusk_amt * 0.7))
	var e := env.environment
	# Fog harmonised with the horizon (v0.3.7: was lerped toward teal
	# 0.32/0.50/0.56, which walled the valley in dark teal).
	e.fog_light_color = sky_horizon_col.lerp(Color(0.52, 0.66, 0.78), 0.30 + dusk_amt * 0.45) # v0.9.0 stronger dusk sky needs stronger blue pull (fog stays blue>=red)
	# v0.2.0 noon fog 0.0034 white-outed the valley at gameplay range;
	# 0.0011 leaves the floor clear and only hazes the mountain ring.
	e.fog_density = lerpf(0.0016, 0.00055, day_amt) + dusk_amt * 0.00035
	e.ambient_light_energy = lerpf(0.28, 0.60, day_amt) + dusk_amt * 0.08 # v0.9.0 toon contrast + dusk lift
	# Cool fill at dusk: sky ambient alone turned everything orange.
	e.ambient_light_color = Color(0.45, 0.56, 0.72)
	e.ambient_light_sky_contribution = 1.0 - dusk_amt * 0.38
	if water_mat != null:
		# v0.4.1 depth-shader uniforms follow the day cycle: deep centre,
		# pale shallows, sky reflection tint. Deep alpha stays >= 0.9 so
		# the centre reads as water, not glass; edges fade in shader.
		var deep := Color(0.004, 0.03, 0.07, 0.93) \
			.lerp(Color(0.012, 0.17, 0.30, 0.93), day_amt) \
			.lerp(Color(0.02, 0.10, 0.19, 0.93), dusk_amt * 0.35)
		var shallow := Color(0.02, 0.07, 0.10, 1.0) \
			.lerp(Color(0.16, 0.46, 0.48, 1.0), day_amt) \
			.lerp(Color(0.09, 0.29, 0.34, 1.0), dusk_amt * 0.40) # v0.4.2 was pink-tan
		water_mat.set_shader_parameter("deep_color", deep)
		water_mat.set_shader_parameter("shallow_color", shallow)
		water_mat.set_shader_parameter("sky_color",
			sky_horizon_col.lerp(Color(0.26, 0.48, 0.70), 0.45 + dusk_amt * 0.28))

## v0.5.5 (Cat: "Fix the camera closer to the dinosaur position it at
## the tip of the tail a little over head height"): camera anchor is
## derived from the species body metrics in species.gd, scaled by
## player_scale() so growth/species transitions are smooth (cam_dist
## itself is exp-damped toward the target). Distance = tail-tip offset
## behind the origin + a small margin; focus height = 0.85x head
## height, so at the default pitch the camera sits ~1.15-1.3x head
## height — a little over the head, looking forward over the dino.
func camera_metrics() -> Dictionary:
	var row := P()
	var sc := player_scale()
	var body_len := float(row["body_length"]) * sc
	var head_h := float(row["head_height"]) * sc
	var tail_off := body_len * float(row["tail_frac"])
	var margin := clampf(0.30 * body_len, 0.45, 1.05)
	var dist := tail_off + margin
	var focus_h := head_h * 0.85
	var cam_h := focus_h + dist * sin(0.30) # height at default pitch
	return {"species": player_species, "stage": stage_name(),
		"body_length": body_len, "head_height": head_h,
		"tail_offset": tail_off, "margin": margin, "dist": dist,
		"focus_height": focus_h, "cam_height_default_pitch": cam_h,
		"height_ratio": cam_h / maxf(head_h, 0.01)}

## Pull the camera in when a trunk/rock circle blocks the
## focus->camera segment (cheap segment-circle test over colliders).
func _camera_pull_in(focus: Vector3, want: Vector3) -> Vector3:
	var seg := want - focus
	var seg_len := seg.length()
	if seg_len < 0.01:
		return want
	var dir := seg / seg_len
	var best_t := seg_len
	for c in colliders:
		var to_c := Vector3(float(c["x"]), focus.y, float(c["z"])) - focus
		var t := to_c.dot(dir)
		if t < 0.2 or t > best_t:
			continue
		var closest := focus + dir * t
		var dx := closest.x - float(c["x"])
		var dz := closest.z - float(c["z"])
		var r := float(c["r"]) + 0.35
		if dx * dx + dz * dz < r * r:
			best_t = maxf(t - r, 0.55) # stop before the trunk, never inside focus
	return focus + dir * best_t

func _update_camera(delta: float) -> void:
	var cp := _camera_params() # v0.3.4: landscape framing
	var cm := camera_metrics() # v0.5.5: tail-tip anchor, head height
	# Landscape keeps a touch more room (10% -> 5%: Cat asked closer).
	var dist_target := float(cm["dist"]) * (1.05 if bool(cp["landscape"]) else 1.0)
	if delta > 0.0:
		cam_dist = lerpf(cam_dist, dist_target, damp_k(3.5, delta))
		# Orbit inertia: actual yaw/pitch chase targets with exp damping
		# v0.3.3: orbit chase 14 -> 22 (less perceived lag, inertia kept).
		# v0.3.5: 22 -> 16 with the halved sensitivity — calmer settle, no
		# whip. Exp damping approaches the target monotonically, so it
		# cannot overshoot regardless of drag speed.
		cam_yaw = lerp_angle(cam_yaw, cam_yaw_target, damp_k(16.0, delta))
		cam_pitch = lerpf(cam_pitch, cam_pitch_target, damp_k(16.0, delta))
	else:
		cam_dist = dist_target
		cam_yaw = cam_yaw_target
		cam_pitch = cam_pitch_target
	# Focus ahead of the dino along camera-forward so the body sits
	# low in frame and doesn't block the centre; slight right shoulder.
	var cam_fwd := Vector3(-sin(cam_yaw), 0, -cos(cam_yaw))
	var cam_right := Vector3(cos(cam_yaw), 0, -sin(cam_yaw))
	var focus := player_pos + cam_fwd * (float(cm["body_length"]) * 0.38) \
		+ cam_right * (float(cm["body_length"]) * 0.10) \
		+ Vector3(0, float(cm["focus_height"]), 0)
	if started:
		focus += player_vel * 0.18 # velocity lookahead (halved: closer cam)
	if not started:
		cam_yaw_target += delta * 0.05
		cam_yaw = cam_yaw_target
		focus = Vector3(0, 3.0, -30)
		cam_pitch = float(cp["title_pitch"])
		cam_pitch_target = float(cp["title_pitch"])
	if not cam_focus_init or delta <= 0.0:
		cam_focus_smooth = focus
		cam_focus_init = true
	else:
		cam_focus_smooth = cam_focus_smooth.lerp(focus, damp_k(12.0, delta))
	var back := Vector3(sin(cam_yaw) * cos(cam_pitch), sin(cam_pitch), cos(cam_yaw) * cos(cam_pitch))
	var want := cam_focus_smooth + back * (cam_dist if started else float(cp["title_dist"]))
	if started:
		want = _camera_pull_in(cam_focus_smooth, want)
	# Hard floor, scaled to the body: a compy/hatchling camera lives
	# well under the old flat 1.6m floor, but it may still never sit
	# under the terrain (v0.2.2 'ground is gone' death-frame view).
	var floor_clear := clampf(float(cm["head_height"]) * 0.75, 0.40, 1.6) if started else 2.2
	want.y = maxf(want.y, height_at(want.x, want.z) + floor_clear)
	if delta > 0.0 and cam.position.length() > 0.1:
		cam.position = cam.position.lerp(want, damp_k(11.0, delta))
	else:
		cam.position = want
	cam.position.y = maxf(cam.position.y, height_at(cam.position.x, cam.position.z) + floor_clear)
	cam.position.y = maxf(cam.position.y, WATER_Y + clampf(floor_clear * 0.7, 0.30, 1.2))
	# Subtle sprint FOV kick
	var target_fov := float(cp["base_fov"]) + 5.0 * sprint_amt
	cam.fov = lerpf(cam.fov, target_fov, damp_k(4.0, delta)) if delta > 0.0 else target_fov
	# v0.6.0 impact shake: small, decays fast, scaled by hit size.
	if shake_amt > 0.001:
		cam.position += Vector3(
			sin(time_alive * 71.0), sin(time_alive * 83.0 + 1.7),
			cos(time_alive * 67.0)) * shake_amt * 0.35
	cam.look_at(cam_focus_smooth, Vector3.UP)


## Verification v0.7.0: perf budgets — collider grid equivalence,
## shadow/MSAA caps, visibility ranges, far-AI staggering, counts.
func debug_perf_checks() -> Dictionary:
	var grid_total := 0
	for cell in collider_grid:
		grid_total += (collider_grid[cell] as Array).size()
	# Grid collide must match brute-force collide on sample points.
	var grid_ok := true
	var rng2 := RandomNumberGenerator.new()
	rng2.seed = 777
	for i in 60:
		var p := Vector3(rng2.randf_range(-190, 190), 0, rng2.randf_range(-190, 190))
		var a := _collide(p, 0.8)
		var b := p
		for c in colliders:
			var dx := b.x - float(c["x"])
			var dz := b.z - float(c["z"])
			var rr := 0.8 + float(c["r"])
			var d2 := dx * dx + dz * dz
			if d2 < rr * rr and d2 > 0.0001:
				var dd := sqrt(d2)
				b.x = float(c["x"]) + dx / dd * rr
				b.z = float(c["z"]) + dz / dd * rr
		if Vector2(a.x - b.x, a.z - b.z).length() > 0.01:
			grid_ok = false
	# Count draw-ish nodes + multimesh instances.
	var mmi_count := 0
	var mm_instances := 0
	var vis_culled := 0
	var stack: Array = [self]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for ch in n.get_children():
			stack.append(ch)
		if n is MultiMeshInstance3D:
			mmi_count += 1
			mm_instances += (n as MultiMeshInstance3D).multimesh.instance_count
			if (n as MultiMeshInstance3D).visibility_range_end > 0.0:
				vis_culled += 1
	var far_count := 0
	for d in wild:
		if Vector2(player_pos.x - d["pos"].x, player_pos.z - d["pos"].z).length() > 110.0:
			far_count += 1
	var sane := grid_total == colliders.size() and grid_ok \
		and sun.directional_shadow_max_distance <= 160.0 \
		and int(ProjectSettings.get_setting("rendering/anti_aliasing/quality/msaa_3d")) <= 1 \
		and vis_culled >= 3 and wild.size() == 34
	return {"sane": sane, "colliders": colliders.size(),
		"grid_cells": collider_grid.size(), "grid_total": grid_total,
		"grid_matches_brute_force": grid_ok,
		"shadow_max_distance": sun.directional_shadow_max_distance,
		"msaa_3d": int(ProjectSettings.get_setting("rendering/anti_aliasing/quality/msaa_3d")),
		"multimesh_nodes": mmi_count, "multimesh_instances": mm_instances,
		"visibility_culled_multimeshes": vis_culled,
		"wild": wild.size(), "far_ai_staggered": far_count,
		"version": debug_state()["version"]}

## Verification v0.7.4: full Blender env set — 7 tree variants x300
## habitat-distributed, 5 rock variants x90, edible/wild ferns,
## bush, grounding, env tri budget, rigged critter clips.
func _mesh_tris(mesh: Mesh) -> int:
	if mesh == null or mesh.get_surface_count() == 0:
		return 0
	var arrays := mesh.surface_get_arrays(0)
	var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	if idx.size() > 0:
		return int(idx.size() / 3.0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	return int(verts.size() / 3.0)

func _avg(values: Array) -> float:
	if values.is_empty():
		return -1.0
	var total := 0.0
	for v in values:
		total += float(v)
	return total / values.size()

func debug_blender_checks() -> Dictionary:
	var tree_total := 0
	var tree_min := 999
	for c in blender_tree_counts:
		tree_total += int(c)
		tree_min = mini(tree_min, int(c))
	var rock_total := 0
	var rock_min := 999
	for c in blender_rock_counts:
		rock_total += int(c)
		rock_min = mini(rock_min, int(c))
	var mesh_ok: Array = []
	var env_tris := 0
	for variant in 7:
		var mesh := _glb_mesh(BLENDER_TREES[variant])
		mesh_ok.append(mesh != null and mesh.get_surface_count() > 0)
		env_tris += _mesh_tris(mesh) * int(blender_tree_counts[variant])
	for variant in 5:
		var mesh := _glb_mesh(BLENDER_ROCKS[variant])
		mesh_ok.append(mesh != null and mesh.get_surface_count() > 0)
		env_tris += _mesh_tris(mesh) * int(blender_rock_counts[variant])
	var fern_variant_counts := [0, 0]
	for f in ferns:
		fern_variant_counts[int(f["mm"])] += 1
	for variant in 3:
		var mesh := _glb_mesh(BLENDER_FERNS[variant])
		mesh_ok.append(mesh != null and mesh.get_surface_count() > 0)
		if variant < 2:
			env_tris += _mesh_tris(mesh) * int(fern_variant_counts[variant])
		else:
			env_tris += _mesh_tris(mesh) * wild_fern_count
	var bush_mesh := _glb_mesh(BLENDER_BUSH)
	mesh_ok.append(bush_mesh != null and bush_mesh.get_surface_count() > 0)
	env_tris += _mesh_tris(bush_mesh) * bush_count
	env_tris += 2600 * 20 # procedural grass tufts (5-seg cones)
	# Grounding: rock bases at/below terrain, never floating.
	var rocks_floating := 0
	for r in rock_debug:
		if float(r["bottom"]) > height_at(float(r["x"]), float(r["z"])) + 0.01:
			rocks_floating += 1
	var palm_avg_water := _avg(palm_water_d)
	var conifer_avg_r := _avg(conifer_radii)
	var jungle_avg_r := _avg(jungle_radii)
	# Rigged critter: instantiate hidden, find AnimationPlayer, play clips.
	var critter: Node = BLENDER_CRITTER.instantiate()
	critter.position = Vector3(0, -60, 0)
	critter.visible = false
	add_child(critter)
	var ap: AnimationPlayer = null
	var skeleton_found := false
	var stack: Array = [critter]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is AnimationPlayer:
			ap = n
		if n is Skeleton3D:
			skeleton_found = true
		for ch in n.get_children():
			stack.append(ch)
	var clips: Array = []
	var played: Array = []
	if ap != null:
		clips = Array(ap.get_animation_list())
		for clip in clips:
			ap.play(clip)
			ap.advance(0.1)
			if ap.current_animation == clip:
				played.append(clip)
	var sane := tree_total == 300 and tree_min >= 5 \
		and rock_total == 90 and rock_min >= 3 \
		and ferns.size() == 200 and fern_variant_counts == [100, 100] \
		and wild_fern_count == 110 and bush_count == 65 \
		and mesh_ok.size() == 16 and not mesh_ok.has(false) \
		and rocks_floating == 0 \
		and palm_avg_water >= 0.0 and palm_avg_water < 26.0 \
		and conifer_avg_r > jungle_avg_r \
		and env_tris > 80000 and env_tris < 175000 \
		and skeleton_found and ap != null \
		and clips.has("Idle") and clips.has("Walk") \
		and played.size() == clips.size() and clips.size() >= 2
	return {"sane": sane, "blender_trees_total": tree_total,
		"trees_per_variant": blender_tree_counts,
		"rocks_total": rock_total, "rocks_per_variant": blender_rock_counts,
		"edible_ferns": ferns.size(), "fern_variants": fern_variant_counts,
		"wild_ferns": wild_fern_count, "bushes": bush_count,
		"mesh_ok_count": mesh_ok.count(true), "rocks_floating": rocks_floating,
		"palm_avg_water_dist": palm_avg_water,
		"conifer_avg_radius": conifer_avg_r, "jungle_avg_radius": jungle_avg_r,
		"env_tris_estimate": env_tris,
		"critter_skeleton": skeleton_found, "critter_clips": clips,
		"critter_played": played, "version": debug_state()["version"]}


## Verification v0.7.5-v0.7.8: surfacing + faces — every species model carries the
## skin ShaderMaterial on all surfaces with scale textures + pattern
## uniforms, clips intact, hit-flash uniform toggles. Models kept
## alive (freeing GLB instances trips dummy-renderer errors).
var _surfacing_probe: Array = []
func debug_surfacing_checks() -> Dictionary:
	var per_species := {}
	var all_ok := true
	for sp in Species.ORDER:
		var parts := DinoModel.build(sp, true)
		_surfacing_probe.append(parts)
		var surfaces := 0
		var shader_surfaces := 0
		var tex_ok := true
		var patterns: Array = []
		for mi in parts.get("meshes", []):
			var mesh_i := mi as MeshInstance3D
			for i in mesh_i.mesh.get_surface_count():
				surfaces += 1
				var m := mesh_i.get_surface_override_material(i)
				if m is ShaderMaterial:
					shader_surfaces += 1
					var sm := m as ShaderMaterial
					var alb = sm.get_shader_parameter("scale_albedo")
					var rgh = sm.get_shader_parameter("scale_rough")
					if alb == null or rgh == null:
						tex_ok = false
					elif (alb as Texture2D).get_width() > 512:
						tex_ok = false
					patterns.append(int(sm.get_shader_parameter("pattern")))
		DinoModel.set_flash(parts, true)
		var freq_ok := true
		for mi2 in parts.get("meshes", []):
			var mm := (mi2 as MeshInstance3D).get_surface_override_material(0)
			if mm is ShaderMaterial:
				var sm2 := mm as ShaderMaterial
				if float(sm2.get_shader_parameter("scale_freq")) > 1.6 \
						or float(sm2.get_shader_parameter("bump_strength")) > 0.045:
					freq_ok = false
		var flash_on := 0.0
		var first_mesh: MeshInstance3D = parts["meshes"][0]
		var fm := first_mesh.get_surface_override_material(0) as ShaderMaterial
		if fm != null:
			flash_on = float(fm.get_shader_parameter("flash"))
		DinoModel.set_flash(parts, false)
		var clips: Dictionary = parts["clips"]
		var face: Dictionary = parts.get("face", {})
		var face_ok: bool = int(face.get("meshes", 0)) == 2 \
			and int(face.get("features", 0)) >= 14 \
			and String(face.get("bone", "")) == "Head"
		var ok: bool = surfaces > 0 and shader_surfaces == surfaces and tex_ok \
			and clips.has("idle") and clips.has("walk") and clips.has("run") and freq_ok \
			and flash_on > 0.0 and float(fm.get_shader_parameter("flash")) == 0.0 and face_ok
		all_ok = all_ok and ok
		per_species[sp] = {"surfaces": surfaces, "shader_surfaces": shader_surfaces, "freq_ok": freq_ok,
			"tex_ok": tex_ok, "patterns": patterns, "clips": clips.keys(),
			"flash_on": flash_on, "face": face, "face_ok": face_ok, "ok": ok}
	return {"sane": all_ok, "per_species": per_species,
		"version": debug_state()["version"]}
