extends RefCounted
## Original procedural dinosaur models built from primitives.
## Each dino is a Node3D with named pivots for code animation:
## legs[] (hip pivots), tail segments, neck/head pivot, body.

static func mat(color: Color, rough: float = 0.85) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	return m

static func _part(parent: Node3D, mesh: Mesh, material: Material, pos: Vector3, scl: Vector3 = Vector3.ONE, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = material
	mi.position = pos
	mi.scale = scl
	mi.rotation = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(mi)
	return mi

static func _sphere(r: float = 0.5) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 14
	s.rings = 8
	return s

static func _cyl(rt: float, rb: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = rt
	c.bottom_radius = rb
	c.height = h
	c.radial_segments = 10
	return c

static func _box() -> BoxMesh:
	return BoxMesh.new()

## Build a dinosaur. species: "para" | "trike" | "compy" | "raptor"
## Returns Dictionary: {root, legs:Array[Node3D], tail:Array[Node3D], head:Node3D, body:Node3D}
## Model faces +Z? Godot forward is -Z; we build facing -Z (head at -Z, tail +Z).
static func build(species: String) -> Dictionary:
	if species == "compy":
		return _build_compy()
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var legs: Array = []
	var tail: Array = []
	var head := Node3D.new()

	var skin: Color
	var belly: Color
	var stripe: Color
	var accent: Color
	match species:
		"para":
			skin = Color(0.30, 0.41, 0.22); belly = Color(0.64, 0.58, 0.40)
			stripe = Color(0.16, 0.24, 0.12); accent = Color(0.62, 0.33, 0.13)
		"trike":
			skin = Color(0.32, 0.35, 0.28); belly = Color(0.54, 0.52, 0.42)
			stripe = Color(0.18, 0.20, 0.16); accent = Color(0.78, 0.72, 0.58)
		"compy":
			skin = Color(0.42, 0.46, 0.20); belly = Color(0.72, 0.68, 0.46)
			stripe = Color(0.24, 0.28, 0.11); accent = Color(0.72, 0.45, 0.18)
		_: # raptor
			skin = Color(0.52, 0.33, 0.18); belly = Color(0.74, 0.60, 0.42)
			stripe = Color(0.10, 0.07, 0.05); accent = Color(0.84, 0.78, 0.66)

	var m_skin := mat(skin)
	var m_belly := mat(belly)
	var m_stripe := mat(stripe)
	var m_accent := mat(accent, 0.6)
	var m_eye := mat(Color(0.05, 0.04, 0.03), 0.25)

	var biped: bool = species in ["para", "compy", "raptor"]
	# Body proportions per species (length along Z, height Y, width X), body centre height
	var bl := 2.2; var bh := 1.1; var bw := 0.95; var cy := 1.35
	if species == "trike":
		bl = 2.6; bh = 1.35; bw = 1.25; cy = 1.15
	elif species == "compy":
		bl = 0.85; bh = 0.42; bw = 0.36; cy = 0.52
	elif species == "raptor":
		bl = 2.0; bh = 0.95; bw = 0.78; cy = 1.25

	# Torso + belly + chest
	_part(body, _sphere(0.5), m_skin, Vector3(0, cy, 0), Vector3(bw, bh, bl))
	_part(body, _sphere(0.5), m_belly, Vector3(0, cy - bh * 0.28, -bl * 0.05), Vector3(bw * 0.82, bh * 0.78, bl * 0.88))
	_part(body, _sphere(0.5), m_skin, Vector3(0, cy + bh * 0.08, -bl * 0.38), Vector3(bw * 0.9, bh * 0.92, bl * 0.55))

	# Back stripes: thin flattened boxes arched over the spine
	var n_stripes := 6 if species == "raptor" else 4
	for i in n_stripes:
		var t := float(i) / float(maxi(1, n_stripes - 1))
		var z := lerpf(-bl * 0.34, bl * 0.36, t)
		var w := bw * (1.02 - 0.25 * absf(t - 0.45))
		_part(body, _box(), m_stripe, Vector3(0, cy + bh * 0.40, z), Vector3(w, bh * 0.34, 0.10), Vector3(0.25, 0, 0))

	# Neck + head pivot at front of torso
	head.position = Vector3(0, cy + bh * 0.28, -bl * 0.48)
	body.add_child(head)
	var neck_len := 0.85 if species == "para" else (0.35 if species == "trike" else 0.55)
	if species == "compy":
		neck_len = 0.30
	_part(head, _cyl(bw * 0.20, bw * 0.30, neck_len), m_skin,
		Vector3(0, neck_len * 0.32, -neck_len * 0.30), Vector3.ONE, Vector3(0.85, 0, 0))
	var head_pos := Vector3(0, neck_len * 0.72, -neck_len * 0.78)
	var hs := bw * 0.62
	if species == "trike":
		hs = bw * 0.78
	# Skull + snout/beak
	_part(head, _sphere(0.5), m_skin, head_pos, Vector3(hs, hs * 0.92, hs * 1.35))
	var snout_len := hs * (1.15 if species in ["para", "raptor"] else 0.8)
	_part(head, _cyl(hs * 0.16, hs * 0.34, snout_len), m_belly if species == "para" else m_skin,
		head_pos + Vector3(0, -hs * 0.10, -snout_len * 0.55), Vector3(1, 1, 1), Vector3(PI / 2.0, 0, 0))
	if species == "raptor":
		# Lower jaw hint
		_part(head, _box(), m_belly, head_pos + Vector3(0, -hs * 0.34, -snout_len * 0.45), Vector3(hs * 0.5, hs * 0.16, snout_len * 0.9))
	# Eyes
	for sx in [-1.0, 1.0]:
		_part(head, _sphere(0.5), m_eye, head_pos + Vector3(sx * hs * 0.42, hs * 0.16, -hs * 0.42), Vector3.ONE * hs * 0.20)

	# Species signatures
	if species == "para":
		# Long swept-back crest
		_part(head, _cyl(0.035, 0.075, 1.15), m_accent,
			head_pos + Vector3(0, hs * 0.55, hs * 0.55), Vector3.ONE, Vector3(1.05, 0, 0))
		_part(head, _sphere(0.5), m_accent, head_pos + Vector3(0, hs * 0.42, hs * 0.05), Vector3(hs * 0.4, hs * 0.5, hs * 0.7))
	elif species == "trike":
		# Frill disc + brow horns + nose horn
		_part(head, _cyl(hs * 1.05, hs * 1.05, 0.09), m_stripe,
			head_pos + Vector3(0, hs * 0.28, hs * 0.42), Vector3(1, 1, 1), Vector3(PI / 2.0 - 0.28, 0, 0))
		_part(head, _cyl(hs * 0.88, hs * 0.88, 0.10), m_skin,
			head_pos + Vector3(0, hs * 0.28, hs * 0.40), Vector3(1, 1, 1), Vector3(PI / 2.0 - 0.28, 0, 0))
		for sx in [-1.0, 1.0]:
			_part(head, _cyl(0.01, 0.07, 0.85), m_accent,
				head_pos + Vector3(sx * hs * 0.34, hs * 0.42, -hs * 0.75), Vector3.ONE, Vector3(PI / 2.0 + 0.18, 0, sx * 0.10))
		_part(head, _cyl(0.01, 0.06, 0.45), m_accent,
			head_pos + Vector3(0, hs * 0.28, -snout_len * 0.95), Vector3.ONE, Vector3(0.5, 0, 0))
	elif species == "raptor":
		# Feather-ish crest ridge
		for i in 4:
			_part(head, _box(), m_stripe, head_pos + Vector3(0, hs * (0.48 - i * 0.05), hs * (-0.1 + i * 0.28)),
				Vector3(0.05, hs * 0.42, 0.16), Vector3(-0.5, 0, 0))

	# Tail: 3 tapering segments on pivots
	var tail_len := bl * (0.95 if biped else 0.55)
	var parent: Node3D = body
	var tz := bl * 0.46
	var ty := cy + bh * 0.05
	for i in 3:
		var seg := Node3D.new()
		seg.position = Vector3(0, ty if i == 0 else 0.0, tz if i == 0 else tail_len / 3.0)
		parent.add_child(seg)
		var r0 := bw * 0.30 * (1.0 - i * 0.26)
		var r1 := bw * 0.30 * (1.0 - (i + 1) * 0.26)
		_part(seg, _cyl(r1, r0, tail_len / 3.0), m_skin,
			Vector3(0, -0.04 * i, tail_len / 6.0), Vector3.ONE, Vector3(PI / 2.0, 0, 0))
		if species == "raptor":
			_part(seg, _box(), m_stripe, Vector3(0, r0 * 0.8, tail_len / 6.0), Vector3(r0 * 1.7, r0 * 0.7, 0.09))
		tail.append(seg)
		parent = seg

	# Legs with hip pivots
	var leg_positions: Array = []
	if biped:
		leg_positions = [Vector3(-bw * 0.34, cy - bh * 0.18, bl * 0.10), Vector3(bw * 0.34, cy - bh * 0.18, bl * 0.10)]
	else:
		leg_positions = [
			Vector3(-bw * 0.38, cy - bh * 0.25, -bl * 0.30), Vector3(bw * 0.38, cy - bh * 0.25, -bl * 0.30),
			Vector3(-bw * 0.38, cy - bh * 0.25, bl * 0.30), Vector3(bw * 0.38, cy - bh * 0.25, bl * 0.30)]
	var leg_len := cy - bh * 0.18
	if not biped:
		leg_len = cy - bh * 0.25
	for lp in leg_positions:
		var hip := Node3D.new()
		hip.position = lp
		body.add_child(hip)
		var thigh_r := bw * (0.30 if biped else 0.24)
		_part(hip, _sphere(0.5), m_skin, Vector3(0, -leg_len * 0.22, 0), Vector3(thigh_r * 2.0, leg_len * 0.62, thigh_r * 2.4))
		_part(hip, _cyl(thigh_r * 0.45, thigh_r * 0.62, leg_len * 0.55), m_skin,
			Vector3(0, -leg_len * 0.68, 0.02))
		# Foot + toes / sickle claw
		_part(hip, _box(), m_belly, Vector3(0, -leg_len + 0.05, -0.10), Vector3(thigh_r * 1.5, 0.10, 0.42))
		if species == "raptor":
			_part(hip, _cyl(0.005, 0.035, 0.30), m_accent,
				Vector3(0, -leg_len + 0.16, -0.30), Vector3.ONE, Vector3(-0.9, 0, 0))
		legs.append(hip)

	# Small arms for bipeds
	if biped and species != "compy":
		for sx in [-1.0, 1.0]:
			var arm := Node3D.new()
			arm.position = Vector3(sx * bw * 0.40, cy - bh * 0.05, -bl * 0.34)
			body.add_child(arm)
			_part(arm, _cyl(0.05, 0.09, 0.62), m_skin, Vector3(0, -0.28, -0.08), Vector3.ONE, Vector3(0.45, 0, sx * 0.15))
			legs.append(arm) # swings with gait, phase offset handled by index
	elif species == "compy":
		for sx in [-1.0, 1.0]:
			_part(body, _cyl(0.015, 0.035, 0.30), m_skin,
				Vector3(sx * bw * 0.42, cy - bh * 0.10, -bl * 0.30), Vector3.ONE, Vector3(0.7, 0, sx * 0.2))

	return {"root": root, "body": body, "legs": legs, "tail": tail, "head": head}

## Animate gait. phase advances with distance; speed_norm 0..1; graze lowers head.
static func animate(parts: Dictionary, phase: float, speed_norm: float, graze: float, t: float, lean: float = 0.0, pitch: float = 0.0, pose: String = "") -> void:
	if parts.get("compy_v2", false):
		_animate_compy(parts, phase, speed_norm, graze, t, lean, pitch, pose)
		return
	var legs: Array = parts["legs"]
	var amp := 0.55 * clampf(speed_norm, 0.0, 1.0)
	for i in legs.size():
		var leg: Node3D = legs[i]
		var off := 0.0
		if legs.size() >= 4 and i < 4:
			off = PI if (i == 1 or i == 2) else 0.0 # diagonal pairs (quadruped) / arms counter-swing
		elif i >= 2:
			off = PI # arms opposite legs
		else:
			off = PI * float(i)
		leg.rotation.x = sin(phase + off) * amp * (0.55 if i >= 2 and legs.size() > 2 else 1.0)
	var body: Node3D = parts["body"]
	body.position.y = absf(sin(phase)) * 0.07 * speed_norm + sin(t * 1.7) * 0.012
	body.rotation.z = sin(phase) * 0.03 * speed_norm + lean
	body.rotation.x = pitch + speed_norm * 0.04 # nose-down drive at speed
	var tail: Array = parts["tail"]
	for i in tail.size():
		var seg: Node3D = tail[i]
		seg.rotation.y = sin(phase * 0.5 - float(i) * 0.7 + t * 0.6) * (0.06 + 0.16 * speed_norm) - lean * 0.7
	var head: Node3D = parts["head"]
	head.rotation.x = graze * 0.85 - pitch * 0.7 + sin(phase * 2.0) * 0.04 * speed_norm + sin(t * 0.9) * 0.03

## ---- Compsognathus v2 (v0.5.4) -------------------------------------------
## No verifiable CC0 rigged compy exists (Quaternius pack has none; other
## packs are paid or unclear-license), so the compy gets a high-standard
## articulated procedural build to match the other species' quality bar:
## jointed hips/knees/ankles, arms with claws, S-neck, jaw, 5-segment tail,
## belly/stripe/spot patterning, eyes with highlights. Faces -Z.
static func _build_compy() -> Dictionary:
	var root := Node3D.new()
	var body := Node3D.new()
	root.add_child(body)
	var skin := Color(0.45, 0.52, 0.24)
	var skin_dark := Color(0.30, 0.38, 0.16)
	var belly := Color(0.78, 0.74, 0.52)
	var stripe := Color(0.20, 0.26, 0.10)
	var accent := Color(0.80, 0.52, 0.20)
	var m_skin := mat(skin, 0.8)
	var m_dark := mat(skin_dark, 0.85)
	var m_belly := mat(belly, 0.9)
	var m_stripe := mat(stripe, 0.85)
	var m_accent := mat(accent, 0.55)
	var m_eye := mat(Color(0.06, 0.05, 0.04), 0.2)
	var m_glint := mat(Color(0.95, 0.97, 0.92), 0.15)
	var cy := 0.56 # torso centre height; total length ~1.9m incl. tail
	var detail: Array = [] # decorative parts hidden beyond LOD distance
	# Torso: hips, ribcage, chest, belly (overlapping ellipsoids, smooth read)
	_part(body, _sphere(0.5), m_skin, Vector3(0, cy, 0.10), Vector3(0.40, 0.46, 0.62))
	_part(body, _sphere(0.5), m_skin, Vector3(0, cy + 0.03, -0.16), Vector3(0.36, 0.44, 0.52))
	var chest := _part(body, _sphere(0.5), m_dark, Vector3(0, cy + 0.10, -0.30), Vector3(0.30, 0.36, 0.34))
	_part(body, _sphere(0.5), m_belly, Vector3(0, cy - 0.13, -0.08), Vector3(0.31, 0.34, 0.72))
	_part(body, _sphere(0.5), m_belly, Vector3(0, cy - 0.10, -0.34), Vector3(0.24, 0.28, 0.30))
	# Dorsal stripe band + flank spots
	for i in 7:
		var t := float(i) / 6.0
		var z := lerpf(-0.34, 0.34, t)
		detail.append(_part(body, _box(), m_stripe, Vector3(0, cy + 0.205 - absf(t - 0.45) * 0.05, z),
			Vector3(0.30 - absf(t - 0.45) * 0.10, 0.13, 0.055), Vector3(0.22, 0, 0)))
	for sx in [-1.0, 1.0]:
		for i in 4:
			var z := -0.26 + i * 0.19
			detail.append(_part(body, _sphere(0.5), m_stripe, Vector3(sx * 0.185, cy + 0.06 - (i % 2) * 0.09, z),
				Vector3(0.045, 0.10, 0.13)))
	# S-neck pivot + head + jaw
	var neck := Node3D.new()
	neck.position = Vector3(0, cy + 0.14, -0.40)
	body.add_child(neck)
	_part(neck, _cyl(0.065, 0.105, 0.34), m_skin, Vector3(0, 0.10, -0.09), Vector3.ONE, Vector3(0.75, 0, 0))
	_part(neck, _sphere(0.5), m_belly, Vector3(0, 0.02, -0.14), Vector3(0.15, 0.20, 0.22))
	var head := Node3D.new()
	head.position = Vector3(0, 0.24, -0.24)
	neck.add_child(head)
	_part(head, _sphere(0.5), m_skin, Vector3.ZERO, Vector3(0.21, 0.20, 0.30)) # skull
	_part(head, _cyl(0.035, 0.085, 0.30), m_dark, Vector3(0, -0.015, -0.24), Vector3(1, 0.82, 1), Vector3(PI / 2.0, 0, 0)) # snout
	_part(head, _sphere(0.5), m_accent, Vector3(0, 0.085, -0.05), Vector3(0.13, 0.07, 0.22)) # brow ridge
	var jaw := Node3D.new()
	jaw.position = Vector3(0, -0.055, -0.06)
	head.add_child(jaw)
	_part(jaw, _cyl(0.028, 0.065, 0.28), m_belly, Vector3(0, -0.02, -0.15), Vector3(0.9, 0.7, 1), Vector3(PI / 2.0, 0, 0))
	for sx in [-1.0, 1.0]:
		_part(head, _sphere(0.5), m_eye, Vector3(sx * 0.088, 0.045, -0.10), Vector3.ONE * 0.062)
		detail.append(_part(head, _sphere(0.5), m_glint, Vector3(sx * 0.105, 0.072, -0.128), Vector3.ONE * 0.020))
		detail.append(_part(head, _sphere(0.5), m_dark, Vector3(sx * 0.032, 0.035, -0.365), Vector3.ONE * 0.022)) # nostril
	# Tail: 5 tapering segments, striped, slight upward curve
	var tail: Array = []
	var parent: Node3D = body
	var seg_len := 0.24
	for i in 5:
		var seg := Node3D.new()
		seg.position = Vector3(0, cy + 0.06, 0.36) if i == 0 else Vector3(0, 0.012, seg_len)
		parent.add_child(seg)
		var r0 := 0.115 * (1.0 - i * 0.17)
		var r1 := 0.115 * (1.0 - (i + 1) * 0.17)
		_part(seg, _cyl(r1, r0, seg_len + 0.04), m_skin, Vector3(0, 0, seg_len / 2.0), Vector3(0.92, 1, 1), Vector3(PI / 2.0, 0, 0))
		if i < 4:
			detail.append(_part(seg, _box(), m_stripe, Vector3(0, r0 * 0.72, seg_len * 0.55), Vector3(r0 * 1.55, r0 * 0.62, 0.045)))
		tail.append(seg)
		parent = seg
	# Legs: hip -> thigh, knee -> shin, ankle -> foot + 3 toes with claws
	var legs: Array = []
	var shins: Array = []
	var feet: Array = []
	for sx in [-1.0, 1.0]:
		var hip := Node3D.new()
		hip.position = Vector3(sx * 0.14, cy - 0.06, 0.14)
		body.add_child(hip)
		_part(hip, _sphere(0.5), m_skin, Vector3(0, -0.13, 0.01), Vector3(0.17, 0.34, 0.24)) # thigh
		detail.append(_part(hip, _sphere(0.5), m_stripe, Vector3(sx * 0.055, -0.10, 0.02), Vector3(0.07, 0.20, 0.16)))
		var knee := Node3D.new()
		knee.position = Vector3(0, -0.28, -0.02)
		hip.add_child(knee)
		_part(knee, _cyl(0.032, 0.052, 0.30), m_dark, Vector3(0, -0.14, 0.015), Vector3.ONE, Vector3(-0.10, 0, 0))
		var ankle := Node3D.new()
		ankle.position = Vector3(0, -0.29, 0.03)
		knee.add_child(ankle)
		_part(ankle, _box(), m_belly, Vector3(0, -0.035, -0.07), Vector3(0.085, 0.045, 0.20))
		for tx in [-0.045, 0.0, 0.045]:
			detail.append(_part(ankle, _cyl(0.004, 0.016, 0.085), m_accent, Vector3(tx, -0.045, -0.20), Vector3.ONE, Vector3(PI / 2.0 + 0.25, 0, tx * 2.2)))
		legs.append(hip)
		shins.append(knee)
		feet.append(ankle)
	# Arms: shoulder -> upper, elbow -> forearm + 2-finger claw hand
	var arms: Array = []
	var forearms: Array = []
	for sx in [-1.0, 1.0]:
		var sh := Node3D.new()
		sh.position = Vector3(sx * 0.155, cy - 0.02, -0.30)
		body.add_child(sh)
		_part(sh, _cyl(0.026, 0.042, 0.20), m_skin, Vector3(0, -0.09, -0.015), Vector3.ONE, Vector3(0.18, 0, sx * 0.12))
		var el := Node3D.new()
		el.position = Vector3(0, -0.19, -0.035)
		sh.add_child(el)
		_part(el, _cyl(0.018, 0.028, 0.17), m_dark, Vector3(0, -0.07, -0.03), Vector3.ONE, Vector3(0.55, 0, 0))
		for fx in [-0.022, 0.022]:
			detail.append(_part(el, _cyl(0.003, 0.011, 0.06), m_accent, Vector3(fx, -0.155, -0.085), Vector3.ONE, Vector3(1.15, 0, fx * 3.0)))
		arms.append(sh)
		forearms.append(el)
	var count := 0
	var stack: Array = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D:
			count += 1
		for c in n.get_children():
			stack.append(c)
	return {"root": root, "body": body, "legs": legs, "shins": shins, "feet": feet,
		"arms": arms, "forearms": forearms, "tail": tail, "neck": neck, "head": head,
		"jaw": jaw, "chest": chest, "compy_v2": true, "part_count": count,
		"detail": detail, "detail_count": detail.size()}

## Compy v2 gait/poses. pose: "" | "attack" (nip) | "jump" (pounce) | "screech"
static func _animate_compy(parts: Dictionary, phase: float, speed_norm: float,
		graze: float, t: float, lean: float, pitch: float, pose: String) -> void:
	var sn := clampf(speed_norm, 0.0, 1.0)
	var legs: Array = parts["legs"]
	var shins: Array = parts["shins"]
	var feet: Array = parts["feet"]
	var arms: Array = parts["arms"]
	var forearms: Array = parts["forearms"]
	for i in 2:
		var ph := phase + PI * float(i)
		legs[i].rotation.x = sin(ph) * (0.16 + 0.62 * sn)
		# Knee bends most during swing-through (leg moving forward)
		shins[i].rotation.x = -(0.18 + 0.85 * sn * maxf(0.0, cos(ph))) - 0.10 * sn
		feet[i].rotation.x = -legs[i].rotation.x * 0.55 - shins[i].rotation.x * 0.45 + sin(ph - 0.6) * 0.30 * sn
		arms[i].rotation.x = -0.55 + sin(ph + PI) * 0.38 * sn # tucked, counter-swing
		forearms[i].rotation.x = -0.85 + sin(ph) * 0.25 * sn
	var body: Node3D = parts["body"]
	body.position.y = absf(sin(phase)) * 0.055 * sn + sin(t * 2.1) * 0.008 * (1.0 - sn)
	body.rotation.z = sin(phase) * 0.045 * sn + lean
	body.rotation.x = pitch + sn * 0.10 - graze * 0.12
	var chest: MeshInstance3D = parts["chest"]
	var br := 1.0 + sin(t * 2.6) * 0.035 * (1.0 - sn * 0.6) # breathing
	chest.scale = Vector3(0.30 * br, 0.36 * br, 0.34)
	var tail: Array = parts["tail"]
	for i in tail.size():
		var seg: Node3D = tail[i]
		seg.rotation.y = sin(phase * 0.5 - float(i) * 0.55 + t * 0.8) * (0.05 + 0.13 * sn) - lean * 0.8
		seg.rotation.x = -0.035 + sin(phase - float(i) * 0.5) * 0.045 * sn
	var neck: Node3D = parts["neck"]
	var head: Node3D = parts["head"]
	var jaw: Node3D = parts["jaw"]
	neck.rotation.x = graze * 0.95 - sn * 0.18 + sin(phase * 2.0) * 0.05 * sn
	head.rotation.x = -graze * 0.45 - pitch * 0.7 + sin(t * 1.3) * 0.04 * (1.0 - sn)
	head.rotation.y = sin(t * 0.7) * 0.16 * (1.0 - sn) * (1.0 - graze) # alert idle scanning
	jaw.rotation.x = graze * (0.22 + 0.20 * maxf(0.0, sin(t * 7.0))) # nibbling
	if pose == "attack": # nip: head dart + jaw snap
		var k := 0.5 + 0.5 * sin(t * 26.0)
		neck.rotation.x -= 0.38 * k
		jaw.rotation.x = 0.55 * (1.0 - k) + 0.05
	elif pose == "jump": # pounce: tucked legs, arms reaching, jaw open
		for i in 2:
			legs[i].rotation.x = 0.75
			shins[i].rotation.x = -1.25
			arms[i].rotation.x = -1.65
			forearms[i].rotation.x = -0.25
		body.rotation.x -= 0.22
		jaw.rotation.x = 0.5
	elif pose == "screech": # head thrown back, jaw wide, arms flared
		neck.rotation.x = -0.55
		head.rotation.x = -0.35
		jaw.rotation.x = 0.85
		for i in 2:
			arms[i].rotation.z = (1.0 if i == 1 else -1.0) * 0.85
	else:
		for i in 2:
			arms[i].rotation.z = 0.0
