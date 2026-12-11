extends RefCounted
class_name Monsters

# =========================================================
# DARKHIDE - Monster & Dungeon Wave Data
# =========================================================

static func get_monster(monster_name: String) -> Dictionary:
	match monster_name:
		"Skeleton":
			return {
				"name": "Skeleton", "hp": 20, "damage": 4,
				"min_damage": 3, "max_damage": 5, "hit_chance": 0.78,
				"xp": 10, "gold": 5
			}
		"Archer Skeleton":
			return {
				"name": "Archer Skeleton", "hp": 18, "damage": 5,
				"min_damage": 4, "max_damage": 7, "hit_chance": 0.66,
				"xp": 15, "gold": 6
			}
		"Wild Wolf":
			return {
				"name": "Wild Wolf", "hp": 22, "damage": 5,
				"min_damage": 3, "max_damage": 7, "hit_chance": 0.82,
				"xp": 15, "gold": 6
			}
		"Orc":
			return {
				"name": "Orc", "hp": 25, "damage": 6,
				"min_damage": 5, "max_damage": 8, "hit_chance": 0.72,
				"xp": 10, "gold": 5
			}
		"Giant Orc":
			return {
				"name": "Giant Orc", "hp": 40, "damage": 8,
				"min_damage": 7, "max_damage": 11, "hit_chance": 0.58,
				"xp": 20, "gold": 10
			}
		_:
			return {
				"name": "Unknown", "hp": 10, "damage": 2,
				"min_damage": 1, "max_damage": 3, "hit_chance": 0.7,
				"xp": 5, "gold": 0
			}


# The Chapter 1 boss guarding the way deeper into the caves — the fallen
# god whose vessel is inherited when defeated.
static func get_boss(boss_name: String) -> Dictionary:
	match boss_name:
		"Polimichanous":
			return {
				"name": "Polimichanous", "hp": 140, "damage": 10,
				"min_damage": 8, "max_damage": 13, "hit_chance": 0.72,
				"xp": 150, "gold": 120
			}
		_:
			return {
				"name": "Unknown Boss", "hp": 100, "damage": 8,
				"min_damage": 6, "max_damage": 11, "hit_chance": 0.7,
				"xp": 100, "gold": 50
			}


static func get_boss_lore(boss_name: String) -> String:
	match boss_name:
		"Polimichanous":
			return ""
		_:
			return ""


# Tutorial dungeon: wave 1 is two Skeletons, waves 2-10 mix
# Skeleton + Archer Skeleton, per the design notes.
static func get_tutorial_wave(wave_number: int) -> Array:
	if wave_number == 1:
		return ["Skeleton", "Skeleton"]
	else:
		return ["Skeleton", "Archer Skeleton"]


static func get_dungeon_name(dungeon_number: int) -> String:
	if dungeon_number == 1:
		return "Tutorial Dungeon"
	return "Dungeon %d" % dungeon_number


static func get_dungeon_wave(dungeon_number: int, wave_number: int) -> Array:
	if dungeon_number == 1:
		return get_tutorial_wave(wave_number)

	match dungeon_number:
		2:
			return ["Wild Wolf", "Wild Wolf"] if wave_number == 1 else ["Wild Wolf", "Skeleton"]
		3:
			return ["Orc", "Orc"] if wave_number == 1 else ["Wild Wolf", "Orc"]
		4:
			return ["Giant Orc", "Orc"] if wave_number == 1 else ["Orc", "Archer Skeleton"]
		5:
			return ["Giant Orc", "Giant Orc"] if wave_number == 1 else ["Giant Orc", "Wild Wolf"]
		6:
			return ["Giant Orc", "Archer Skeleton"] if wave_number == 1 else ["Giant Orc", "Orc"]
		_:
			return []
