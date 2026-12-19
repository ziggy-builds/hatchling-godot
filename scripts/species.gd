extends RefCounted
## SPECIES — single source of truth for every creature stat (v0.3.2).
## Cat: "Give each species unique stats making them completely different,
## strengths, weaknesses, speed, hunger and thirst drain."
##
## All gameplay numbers that differ per species live HERE and nowhere else:
## locomotion, body, metabolism, senses/behaviour. main3d.gd reads this
## table for the player and every wild dino; overlay3d.gd reads it for the
## title-screen species cards. To rebalance a species, edit one row.
##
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
const ORDER := ["para", "trike", "compy", "raptor"]

const TABLE := {
	"para": {
		"name": "Parasaurolophus",
		"role": "Balanced runner",
		"diet": "Herbivore", "difficulty": "Balanced", "attack_name": "Kick",
		"trait": "Para: keen senses · deep stamina · thirsty",
		"player_scale": 1.0, "meat_nutrition": 0.0,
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
		"hunger_drain": 0.55, "thirst_drain": 0.80,
		"growth_rate": 1.0, "fern_nutrition": 26.0,
		# senses / behaviour
		"sight": 70.0, "smell": 40.0, "hearing": 55.0,
		"aggression": 0.10, "flee_threshold": 0.35, "boldness": 0.40,
		"night_activity": 0.70,
	},
	"trike": {
		"name": "Triceratops",
		"role": "Armoured herd tank",
		"diet": "Herbivore", "difficulty": "Easy defence", "attack_name": "Gore",
		"trait": "Trike: armour · herd defence · huge appetite",
		"player_scale": 1.05, "meat_nutrition": 0.0,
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
		"hunger_drain": 1.15, "thirst_drain": 0.85,
		"growth_rate": 0.6, "fern_nutrition": 18.0,
		"sight": 45.0, "smell": 25.0, "hearing": 35.0,
		"aggression": 0.35, "flee_threshold": 0.18, "boldness": 0.80,
		"night_activity": 0.35,
	},
	"compy": {
		"name": "Compsognathus",
		"role": "Tiny zigzag snack",
		"diet": "Herbivore", "difficulty": "Hard · fragile", "attack_name": "Nip",
		"trait": "Compy: zigzag · flock · eat constantly",
		"player_scale": 0.72, "meat_nutrition": 0.0,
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
		"hunger_drain": 0.38, "thirst_drain": 0.30,
		"growth_rate": 1.8, "fern_nutrition": 12.0,
		"sight": 40.0, "smell": 30.0, "hearing": 60.0,
		"aggression": 0.05, "flee_threshold": 0.60, "boldness": 0.15,
		"night_activity": 1.15,
	},
	"raptor": {
		"name": "Utahraptor",
		"role": "Burst-speed night hunter",
		"diet": "Carnivore", "difficulty": "Predator", "attack_name": "Bite",
		"trait": "Raptor: smell prey · burst hunt · always hungry",
		"player_scale": 0.92, "meat_nutrition": 42.0,
		"strengths": "Fastest sprint, savage bite, tracks prey by smell, bolder at night",
		"weaknesses": "Low endurance — outlast the burst; fragile; always hungry; hates deep water",
		"top_speed": 7.0, "sprint_mult": 1.50, "accel": 18.0, "decel": 20.0,
		"turn_low": 7.0, "turn_high": 3.2, "wander_speed": 3.2,
		"stamina_pool": 90.0, "stamina_drain": 17.0,
		"stamina_regen_idle": 10.0, "stamina_regen_move": 4.0,
		"wade_mult": 0.70, "swim_mult": 0.35,
		"hp": 90.0, "damage": 11.0, "armour": 0.10, "mass": 70.0,
		"radius": 0.45, "size_scale": 1.0, "attack_cd": 0.90,
		"hunger_cap": 90.0, "thirst_cap": 70.0,
		"hunger_drain": 0.95, "thirst_drain": 0.60,
		"growth_rate": 0.9, "fern_nutrition": 0.0,
		"sight": 48.0, "smell": 85.0, "hearing": 50.0,
		"aggression": 0.90, "flee_threshold": 0.25, "boldness": 0.85,
		"night_activity": 1.35,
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
