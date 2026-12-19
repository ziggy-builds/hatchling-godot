extends RefCounted
## SPECIES — single source of truth for every creature stat (v0.3.2).
## v0.5.1 attack kits (Cat: default bite + 2 species-unique attacks,
## dedicated buttons): each row's "attacks" array is [bite, unique1,
## unique2]. Fields: id/label/icon, kind (single/aoe/startle), damage
## (adult, stage-scaled for player), range m, arc_dot (facing dot
## minimum; -1 = any direction), cooldown s, stamina cost, knockback
## m/s added away from attacker, effect (none/slow/stun/bleed/latch/
## startle/knockdown), effect_dur s, effect_power (slow fraction kept,
## or DoT dps), dash m/s impulse toward facing/target, anim clip,
## sound hook name (no audio yet — hooks only), desc for cards/README.
## Unique attacks are situational (space, AoE, escape, DoT), not a
## strictly-better rotation: stamina + cooldowns gate spam.
## Cat: "Give each species unique stats making them completely different,
## strengths, weaknesses, speed, hunger and thirst drain."
##
## All gameplay numbers that differ per species live HERE and nowhere else:
## locomotion, body, metabolism, senses/behaviour. main3d.gd reads this
## table for the player and every wild dino; overlay3d.gd reads it for the
## title-screen species cards. To rebalance a species, edit one row.
##
## v0.6.2 raptor pounce-latch params live on the raptor pounce row
## (latch_drain/dps/buck_*); host buck_bonus/shake_need on para/trike.
## v0.6.1 (Cat: "Increase raptors speed a Triceratops shouldn't be
## able to out ran them"): raptor cruise 7.0 -> 7.8 m/s (already
## faster than a trike's 7.3 sprint, before sprinting), sprint
## x1.50 -> x1.55 (10.5 -> 12.1, fastest in the valley), accel
## 18 -> 19; stamina drain 17 -> 23 so the burst is ~3.9s, not
## ~5.3s — faster but finite. Adult para (11.8 sprint, deep
## stamina) still escapes on endurance; hatchling/compy/trike
## get run down. Trike flee_threshold 0.18 -> 0.25: herd defence
## holds unless badly wounded (see main3d trike defence).
## v0.5.3 (Cat: "Slow the hunger and thirst drain"): all drains
## scaled ~0.55x, species ratios preserved (para thirsty, compy
## frequent-small, raptor hungry, trike huge appetite). Wild dinos
## read the same table, so behaviour cadence scales coherently.
## v0.5.5 camera body metrics (Cat: camera "at the tip of the tail a
## little over head height"): body_length/head_height are metres at
## player_scale()==1.0; tail_frac = tail-tip offset behind the origin
## as a fraction of body_length. main3d scales them by player_scale().
## Units: speeds m/s, accel m/s^2, turn rad/s, drains points/sec,
## mass kg (relative knockback), radii metres, senses metres.
## top_speed is the ADULT cruise maximum; the player scales it by
## STAGE_SPEED_MULT, wild dinos by their individual size scale.
## Sprint top = top_speed * sprint_mult. Armour is a damage fraction
## negated (0.55 = takes 45% damage).

const STAGE_SPEED_MULT := [0.68, 0.84, 1.0, 1.12] # Hatchling..Elder
const STAGE_HP_MULT := [0.70, 0.85, 1.0, 1.15]
const STAGE_DAMAGE_MULT := [0.75, 0.90, 1.0, 1.15]
## Selection-screen order (v0.5.0: all four playable).
const ORDER := ["para", "trike", "compy", "raptor", "carno", "omni"]
## v0.7.2 bleed kits (Cat: blood system, raptors bleed out prey):
## per species per attack slot [chance, dps, duration s]. Raptor bonus:
## +0.15 chance and 1.35x dps on every attack (applied in main3d,
## armour cuts chance). Dedicated bleed attacks (gore/slash) always
## open a wound; the chance is their severity roll for stacking.
const BLEED := {
	"para": [[0.08, 0.8, 5.0], [0.05, 0.7, 5.0], [0.18, 1.2, 6.0]],
	"trike": [[0.12, 1.2, 6.0], [0.75, 2.6, 8.0], [0.10, 1.0, 5.0]],
	"compy": [[0.03, 0.4, 4.0], [0.20, 0.6, 5.0], [0.0, 0.0, 0.0]],
	"raptor": [[0.45, 2.2, 8.0], [0.60, 2.8, 9.0], [0.90, 3.4, 10.0]],
	"carno": [[0.30, 2.0, 7.0], [0.15, 1.2, 5.0], [0.10, 1.0, 5.0]],
	"omni": [[0.15, 0.8, 5.0], [0.65, 1.8, 7.0], [0.05, 0.5, 4.0]],
}
const BLEED_BONUS := {"para": [0.0, 1.0], "trike": [0.0, 1.0],
	"compy": [0.0, 1.0], "raptor": [0.15, 1.35],
	"carno": [0.05, 1.10], "omni": [0.0, 1.0]} # [chance+, dps x]
## Rest (v0.7.2): heal fraction of max HP/s, bleed staunch seconds
## per stack removed, stamina regen multiplier while resting.
const REST := {"heal_frac": 0.022, "staunch_per_stack": 2.5,
	"stamina_mult": 3.0, "rise_time": 0.7, "cover_mult": 1.5}

const TABLE := {
	"para": {
		"attacks": [
			{"id": "bite", "label": "BITE", "icon": "🦷", "kind": "single", "damage": 6.0, "range": 4.0, "arc_dot": -0.15, "cooldown": 0.65, "stamina": 5.0, "knockback": 2.0, "effect": "none", "effect_dur": 0.0, "effect_power": 0.0, "dash": 0.0, "anim": "attack", "sound": "para_bite", "desc": "Quick snap"},
			{"id": "kick", "label": "KICK", "icon": "🦵", "kind": "single", "damage": 9.0, "range": 4.6, "arc_dot": -1.0, "cooldown": 2.4, "stamina": 14.0, "knockback": 11.0, "effect": "slow", "effect_dur": 1.2, "effect_power": 0.55, "dash": 0.0, "anim": "attack", "sound": "para_kick", "desc": "Rear-leg space-maker, any direction"},
			{"id": "charge", "label": "CHARGE", "icon": "💨", "kind": "single", "damage": 12.0, "range": 7.5, "arc_dot": 0.25, "cooldown": 5.0, "stamina": 24.0, "knockback": 7.0, "effect": "knockdown", "effect_dur": 0.9, "effect_power": 0.0, "dash": 15.0, "anim": "jump", "sound": "para_charge", "desc": "Dash headbutt, breaks a raptor's grip"},
		],
		"name": "Parasaurolophus",
		"role": "Balanced runner",
		"diet": "Herbivore", "difficulty": "Balanced", "attack_name": "Bite",
		"trait": "Para: keen senses · deep stamina · thirsty",
		"player_scale": 1.0, "meat_nutrition": 0.0,
		"body_length": 4.6, "head_height": 2.6, "tail_frac": 0.48,
		"strengths": "Keen senses, deep stamina, strong swimmer, grows fast",
		"weaknesses": "Weak kick, thin hide, gets thirsty fast",
		# locomotion
		"top_speed": 7.6, "sprint_mult": 1.55, "accel": 15.0, "decel": 19.0,
		"turn_low": 6.0, "turn_high": 2.7, "wander_speed": 2.8,
		"stamina_pool": 120.0, "stamina_drain": 14.0,
		"stamina_regen_idle": 12.0, "stamina_regen_move": 6.0,
		"wade_mult": 0.85, "swim_mult": 0.55,
		# body
		"hp": 100.0, "damage": 6.0, "armour": 0.05, "mass": 2500.0,
		"radius": 0.55, "size_scale": 1.0, "attack_cd": 0.65,
		# metabolism
		"hunger_cap": 100.0, "thirst_cap": 100.0,
		"hunger_drain": 0.30, "thirst_drain": 0.44,
		"growth_rate": 1.0, "fern_nutrition": 26.0,
		# senses / behaviour
		"sight": 70.0, "smell": 40.0, "hearing": 55.0,
		"aggression": 0.10, "flee_threshold": 0.35, "boldness": 0.40,
		"night_activity": 0.70, "buck_bonus": 0.0, "shake_need": 3.0,
	},
	"trike": {
		"attacks": [
			{"id": "bite", "label": "BITE", "icon": "🦷", "kind": "single", "damage": 14.0, "range": 4.2, "arc_dot": -0.15, "cooldown": 1.1, "stamina": 8.0, "knockback": 3.0, "effect": "none", "effect_dur": 0.0, "effect_power": 0.0, "dash": 0.0, "anim": "attack", "sound": "trike_bite", "desc": "Beak snap"},
			{"id": "gore", "label": "GORE", "icon": "🦏", "kind": "single", "damage": 26.0, "range": 4.8, "arc_dot": 0.10, "cooldown": 3.2, "stamina": 22.0, "knockback": 8.0, "effect": "bleed", "effect_dur": 4.0, "effect_power": 2.0, "dash": 5.0, "anim": "attack", "sound": "trike_gore", "desc": "Horn thrust, bleeding wound + slow"},
			{"id": "stomp", "label": "STOMP", "icon": "🌋", "kind": "aoe", "damage": 12.0, "range": 6.2, "arc_dot": -1.0, "cooldown": 6.0, "stamina": 30.0, "knockback": 9.0, "effect": "stun", "effect_dur": 1.2, "effect_power": 0.0, "dash": 0.0, "anim": "jump", "sound": "trike_stomp", "desc": "Shockwave: knockback + stun small dinos"},
		],
		"name": "Triceratops",
		"role": "Armoured herd tank",
		"diet": "Herbivore", "difficulty": "Easy defence", "attack_name": "Bite",
		"trait": "Trike: armour · herd defence · huge appetite",
		"player_scale": 1.05, "meat_nutrition": 0.0,
		"body_length": 4.8, "head_height": 1.9, "tail_frac": 0.42,
		"strengths": "Huge HP, thick armour, horn gore, defends the herd",
		"weaknesses": "Slow, turns like a truck, enormous appetite, poor swimmer",
		"top_speed": 5.4, "sprint_mult": 1.35, "accel": 8.0, "decel": 10.0,
		"turn_low": 2.6, "turn_high": 1.4, "wander_speed": 2.2,
		"stamina_pool": 160.0, "stamina_drain": 20.0,
		"stamina_regen_idle": 8.0, "stamina_regen_move": 3.0,
		"wade_mult": 0.65, "swim_mult": 0.30,
		"hp": 260.0, "damage": 22.0, "armour": 0.55, "mass": 6000.0,
		"radius": 0.95, "size_scale": 1.05, "attack_cd": 1.6,
		"hunger_cap": 180.0, "thirst_cap": 150.0,
		"hunger_drain": 0.63, "thirst_drain": 0.47,
		"growth_rate": 0.6, "fern_nutrition": 18.0,
		"sight": 45.0, "smell": 25.0, "hearing": 35.0,
		"aggression": 0.35, "flee_threshold": 0.25, "boldness": 0.80,
		"night_activity": 0.35, "buck_bonus": 0.14, "shake_need": 2.2,
	},
	"compy": {
		"attacks": [
			{"id": "bite", "label": "BITE", "icon": "🦷", "kind": "single", "damage": 1.0, "range": 3.2, "arc_dot": -0.15, "cooldown": 0.45, "stamina": 3.0, "knockback": 0.5, "effect": "none", "effect_dur": 0.0, "effect_power": 0.0, "dash": 0.0, "anim": "attack", "sound": "compy_bite", "desc": "Harmless nip"},
			{"id": "pounce", "label": "POUNCE", "icon": "🐾", "kind": "single", "damage": 4.0, "range": 8.0, "arc_dot": 0.10, "cooldown": 4.0, "stamina": 16.0, "knockback": 0.0, "effect": "latch", "effect_dur": 2.5, "effect_power": 1.4, "dash": 16.0, "anim": "jump", "sound": "compy_pounce", "desc": "Leap on and latch, biting over time"},
			{"id": "screech", "label": "SCREECH", "icon": "📣", "kind": "startle", "damage": 0.0, "range": 16.0, "arc_dot": -1.0, "cooldown": 9.0, "stamina": 20.0, "knockback": 0.0, "effect": "startle", "effect_dur": 1.8, "effect_power": 0.0, "dash": 0.0, "anim": "attack", "sound": "compy_screech", "desc": "Startle predators, scatter the flock"},
		],
		"name": "Compsognathus",
		"role": "Tiny zigzag snack",
		"diet": "Herbivore", "difficulty": "Hard · fragile", "attack_name": "Bite",
		"trait": "Compy: zigzag · flock · eat constantly",
		"player_scale": 0.72, "meat_nutrition": 0.0,
		"body_length": 1.9, "head_height": 0.95, "tail_frac": 0.50,
		"strengths": "Fastest launch and turn in the valley, hard to catch, alert at night",
		"weaknesses": "Fragile, harmless bite, tiny stomach — must eat constantly",
		"top_speed": 6.2, "sprint_mult": 1.45, "accel": 22.0, "decel": 24.0,
		"turn_low": 9.0, "turn_high": 5.0, "wander_speed": 3.4,
		"stamina_pool": 70.0, "stamina_drain": 10.0,
		"stamina_regen_idle": 16.0, "stamina_regen_move": 9.0,
		"wade_mult": 0.75, "swim_mult": 0.40,
		"hp": 35.0, "damage": 1.0, "armour": 0.0, "mass": 3.0,
		"radius": 0.25, "size_scale": 1.0, "attack_cd": 0.45,
		"hunger_cap": 40.0, "thirst_cap": 35.0,
		"hunger_drain": 0.21, "thirst_drain": 0.17,
		"growth_rate": 1.8, "fern_nutrition": 12.0,
		"sight": 40.0, "smell": 30.0, "hearing": 60.0,
		"aggression": 0.05, "flee_threshold": 0.60, "boldness": 0.15,
		"night_activity": 1.15,
	},
	"raptor": {
		"attacks": [
			{"id": "bite", "label": "BITE", "icon": "🦷", "kind": "single", "damage": 11.0, "range": 4.0, "arc_dot": -0.15, "cooldown": 0.90, "stamina": 7.0, "knockback": 1.5, "effect": "none", "effect_dur": 0.0, "effect_power": 0.0, "dash": 0.0, "anim": "attack", "sound": "raptor_bite", "desc": "Savage snap"},
			{"id": "pounce", "label": "POUNCE", "icon": "🐾", "kind": "single", "damage": 18.0, "range": 10.5, "arc_dot": 0.20, "cooldown": 6.0, "stamina": 26.0, "knockback": 2.0, "effect": "knockdown", "effect_dur": 1.0, "effect_power": 0.0, "dash": 18.0, "anim": "jump", "sound": "raptor_pounce", "desc": "Leap pin on small prey; LATCH onto a larger dino's flank (stamina drains, bite DoT, jump/buck/stamina-out ends it)", "latch_drain": 11.0, "latch_dps": 5.5, "latch_buck_drain": 7.0, "latch_buck_interval": 1.5, "latch_buck_chance": 0.18, "latch_buck_rise": 0.07, "latch_cd_after": 18.0},
			{"id": "slash", "label": "SLASH", "icon": "🗡️", "kind": "single", "damage": 8.0, "range": 4.4, "arc_dot": -0.35, "cooldown": 3.0, "stamina": 15.0, "knockback": 3.0, "effect": "bleed", "effect_dur": 4.0, "effect_power": 2.5, "dash": 0.0, "anim": "attack", "sound": "raptor_slash", "desc": "Sickle-claw arc, bleeding wound"},
		],
		"name": "Utahraptor",
		"role": "Burst-speed night hunter",
		"diet": "Carnivore", "difficulty": "Predator", "attack_name": "Bite",
		"trait": "Raptor: smell prey · burst hunt · always hungry",
		"player_scale": 0.92, "meat_nutrition": 42.0,
		"body_length": 3.4, "head_height": 1.7, "tail_frac": 0.50,
		"strengths": "Fastest cruise and sprint in the valley, savage bite, tracks prey by smell, bolder at night",
		"weaknesses": "Low endurance — outlast the burst; fragile; always hungry; hates deep water",
		"top_speed": 7.8, "sprint_mult": 1.55, "accel": 19.0, "decel": 20.0,
		"turn_low": 7.0, "turn_high": 3.2, "wander_speed": 3.2,
		"stamina_pool": 90.0, "stamina_drain": 23.0,
		"stamina_regen_idle": 10.0, "stamina_regen_move": 4.0,
		"wade_mult": 0.70, "swim_mult": 0.35,
		"hp": 90.0, "damage": 11.0, "armour": 0.10, "mass": 70.0,
		"radius": 0.45, "size_scale": 1.0, "attack_cd": 0.90,
		"hunger_cap": 90.0, "thirst_cap": 70.0,
		"hunger_drain": 0.52, "thirst_drain": 0.33,
		"growth_rate": 0.9, "fern_nutrition": 0.0,
		"sight": 48.0, "smell": 85.0, "hearing": 50.0,
		"aggression": 0.90, "flee_threshold": 0.25, "boldness": 0.85,
		"night_activity": 1.35,
	},
	"carno": {
		"attacks": [
			{"id": "bite", "label": "BITE", "icon": "🦷", "kind": "single", "damage": 16.0, "range": 4.6, "arc_dot": -0.15, "cooldown": 1.0, "stamina": 8.0, "knockback": 3.0, "effect": "none", "effect_dur": 0.0, "effect_power": 0.0, "dash": 0.0, "anim": "attack", "sound": "carno_bite", "desc": "Horned predator snap"},
			{"id": "headbutt", "label": "HEADBUTT", "icon": "🐂", "kind": "single", "damage": 20.0, "range": 6.5, "arc_dot": 0.15, "cooldown": 4.5, "stamina": 24.0, "knockback": 10.0, "effect": "knockdown", "effect_dur": 1.0, "effect_power": 0.0, "dash": 13.0, "anim": "attack", "sound": "carno_headbutt", "desc": "Horned dash, knocks prey down"},
			{"id": "tailsweep", "label": "TAIL SWEEP", "icon": "🌪️", "kind": "aoe", "damage": 14.0, "range": 6.0, "arc_dot": -1.0, "cooldown": 5.5, "stamina": 26.0, "knockback": 11.0, "effect": "stun", "effect_dur": 1.0, "effect_power": 0.0, "dash": 0.0, "anim": "attack", "sound": "carno_tailsweep", "desc": "Muscular tail arc, clears space"},
		],
		"name": "Carnotaurus", "role": "Horned sprint predator",
		"diet": "Carnivore", "difficulty": "Apex predator", "attack_name": "Bite",
		"trait": "Carno: horns · sprint · tiny arms, huge appetite",
		"player_scale": 1.0, "meat_nutrition": 55.0,
		"body_length": 6.3, "head_height": 2.45, "tail_frac": 0.52,
		"strengths": "Big, fast for its size, horn headbutt, thick hide",
		"weaknesses": "Turns wide, always hungry, poor swimmer",
		"top_speed": 7.2, "sprint_mult": 1.50, "accel": 14.0, "decel": 16.0,
		"turn_low": 4.0, "turn_high": 2.0, "wander_speed": 3.0,
		"stamina_pool": 110.0, "stamina_drain": 20.0,
		"stamina_regen_idle": 9.0, "stamina_regen_move": 4.0,
		"wade_mult": 0.75, "swim_mult": 0.35,
		"hp": 170.0, "damage": 16.0, "armour": 0.25, "mass": 1500.0,
		"radius": 0.70, "size_scale": 1.0, "attack_cd": 1.0,
		"hunger_cap": 130.0, "thirst_cap": 100.0,
		"hunger_drain": 0.58, "thirst_drain": 0.40,
		"growth_rate": 0.7, "fern_nutrition": 0.0,
		"sight": 55.0, "smell": 60.0, "hearing": 45.0,
		"aggression": 0.95, "flee_threshold": 0.20, "boldness": 0.90,
		"night_activity": 0.80, "buck_bonus": 0.08, "shake_need": 2.6,
	},
	"omni": {
		"attacks": [
			{"id": "bite", "label": "BITE", "icon": "🦷", "kind": "single", "damage": 5.0, "range": 3.6, "arc_dot": -0.15, "cooldown": 0.55, "stamina": 4.0, "knockback": 1.0, "effect": "none", "effect_dur": 0.0, "effect_power": 0.0, "dash": 0.0, "anim": "attack", "sound": "omni_bite", "desc": "Quick omnivore snap"},
			{"id": "sickle", "label": "SICKLE SLASH", "icon": "🗡️", "kind": "single", "damage": 8.0, "range": 4.0, "arc_dot": -0.30, "cooldown": 2.8, "stamina": 13.0, "knockback": 2.0, "effect": "bleed", "effect_dur": 4.0, "effect_power": 1.8, "dash": 0.0, "anim": "attack", "sound": "omni_sickle", "desc": "Foot-claw slash, bleeding wound"},
			{"id": "dashleap", "label": "DASH LEAP", "icon": "💨", "kind": "single", "damage": 7.0, "range": 8.0, "arc_dot": 0.10, "cooldown": 4.0, "stamina": 18.0, "knockback": 4.0, "effect": "slow", "effect_dur": 1.4, "effect_power": 0.55, "dash": 15.0, "anim": "jump", "sound": "omni_dashleap", "desc": "Leap in or out, hamstrings prey"},
		],
		"name": "Omniraptor", "role": "Feathered omnivore opportunist",
		"diet": "Omnivore", "difficulty": "Flexible", "attack_name": "Bite",
		"trait": "Omniraptor: eats ferns AND meat · sickle claw · alert",
		"player_scale": 1.0, "meat_nutrition": 22.0,
		"body_length": 3.0, "head_height": 1.15, "tail_frac": 0.50,
		"strengths": "Eats anything, quick turns, keen senses, night-alert",
		"weaknesses": "Light build, modest bite, predators love it",
		"top_speed": 6.8, "sprint_mult": 1.50, "accel": 20.0, "decel": 22.0,
		"turn_low": 8.0, "turn_high": 4.5, "wander_speed": 3.2,
		"stamina_pool": 85.0, "stamina_drain": 15.0,
		"stamina_regen_idle": 13.0, "stamina_regen_move": 7.0,
		"wade_mult": 0.80, "swim_mult": 0.45,
		"hp": 60.0, "damage": 5.0, "armour": 0.05, "mass": 120.0,
		"radius": 0.35, "size_scale": 1.0, "attack_cd": 0.55,
		"hunger_cap": 70.0, "thirst_cap": 60.0,
		"hunger_drain": 0.34, "thirst_drain": 0.30,
		"growth_rate": 1.2, "fern_nutrition": 16.0,
		"sight": 55.0, "smell": 55.0, "hearing": 65.0,
		"aggression": 0.30, "flee_threshold": 0.45, "boldness": 0.50,
		"night_activity": 1.00,
	},
}

static func get_species(id: String) -> Dictionary:
	return TABLE[id]

static func ids() -> Array:
	return ORDER.duplicate()

## Sprint top speed (m/s) for a species at a size/stage multiplier.
static func sprint_top(id: String, scale_mult: float = 1.0) -> float:
	var s: Dictionary = TABLE[id]
	return float(s["top_speed"]) * scale_mult * float(s["sprint_mult"])

## Damage actually taken after armour.
static func damage_taken(target_id: String, raw: float) -> float:
	return raw * (1.0 - float(TABLE[target_id]["armour"]))

## Attack kit for a species: [bite, unique1, unique2] (v0.5.1).
static func attacks(id: String) -> Array:
	return TABLE[id]["attacks"]

static func attack(id: String, slot: int) -> Dictionary:
	return TABLE[id]["attacks"][clampi(slot, 0, 2)]

## Bleed profile [chance, dps, duration] incl. species bonus (raptor).
static func bleed_profile(id: String, slot: int) -> Array:
	var b: Array = BLEED[id][clampi(slot, 0, 2)]
	var bonus: Array = BLEED_BONUS[id]
	return [minf(0.97, float(b[0]) + float(bonus[0])),
		float(b[1]) * float(bonus[1]), float(b[2])]
