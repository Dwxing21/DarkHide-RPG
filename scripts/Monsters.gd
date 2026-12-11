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
		"Organic Mass":
			return {
				"name": "Organic Mass", "hp": 30, "damage": 7,
				"min_damage": 5, "max_damage": 8, "hit_chance": 0.74,
				"xp": 18, "gold": 8
			}
		"Organic Mass Tendril":
			return {
				"name": "Organic Mass Tendril", "hp": 24, "damage": 8,
				"min_damage": 6, "max_damage": 10, "hit_chance": 0.68,
				"xp": 20, "gold": 9
			}
		"Organic Mass Brute":
			return {
				"name": "Organic Mass Brute", "hp": 42, "damage": 10,
				"min_damage": 8, "max_damage": 12, "hit_chance": 0.62,
				"xp": 26, "gold": 12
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
		"Pantina", "Unnamed Goddess":
			return {
				"name": "Pantina", "hp": 220, "damage": 13,
				"min_damage": 10, "max_damage": 16, "hit_chance": 0.7,
				"xp": 250, "gold": 200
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
			return "One of the smartest of the 20 ancient gods, Polimichanous helped create many of the world's inventions. His blessing can still be found on swords and other weapons. During the Great War, a fire machine he had built was sabotaged and burned him, leaving only his skeleton."
		"Pantina", "Unnamed Goddess":
			return "Pantina is Polimichanous's little sister and the all-seeing god. Her body is a huge eye, with two arms and two legs. She can see everything everywhere, including a person's strengths and weaknesses, but cannot see the past or future. The Time Twins made one exception when they welcomed her into the pantheon: she can predict up to ten seconds into the future. She wields a staff topped with a supernova, which grants her powers over time."
		_:
			return ""


# Tutorial dungeon: wave 1 is two Skeletons, waves 2-10 mix
# Skeleton + Archer Skeleton, per the design notes.
static func get_tutorial_wave(wave_number: int) -> Array:
	if wave_number == 1:
		return ["Skeleton", "Skeleton"]
	else:
		return ["Skeleton", "Archer Skeleton"]


static func get_dungeon_name(chapter_number: int, dungeon_number: int) -> String:
	if chapter_number == 2:
		return "Organic Mass Dungeon %d" % dungeon_number
	if dungeon_number == 1:
		return "Tutorial Dungeon"
	return "Dungeon %d" % dungeon_number


static func get_dungeon_wave(chapter_number: int, dungeon_number: int, wave_number: int) -> Array:
	if chapter_number == 1:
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
	if chapter_number == 2:
		var first_wave := wave_number == 1
		match dungeon_number:
			1:
				return ["Organic Mass", "Organic Mass"] if first_wave else ["Organic Mass", "Organic Mass Tendril"]
			2:
				return ["Organic Mass Tendril", "Organic Mass"] if first_wave else ["Organic Mass Tendril", "Organic Mass"]
			3:
				return ["Organic Mass Brute", "Organic Mass"] if first_wave else ["Organic Mass Brute", "Organic Mass Tendril"]
			4:
				return ["Organic Mass Brute", "Organic Mass Brute"] if first_wave else ["Organic Mass Brute", "Organic Mass"]
			5:
				return ["Organic Mass Tendril", "Organic Mass Brute"] if first_wave else ["Organic Mass Brute", "Organic Mass Tendril"]
			6:
				return ["Organic Mass Brute", "Organic Mass Brute"] if first_wave else ["Organic Mass Brute", "Organic Mass"]
			7:
				return ["Organic Mass Brute", "Organic Mass Tendril"] if first_wave else ["Organic Mass Brute", "Organic Mass Brute"]
			_:
				return []
	return []
