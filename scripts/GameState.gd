extends Node

const WeaponCatalog = preload("res://scripts/Weapons.gd")
const ArmorCatalog = preload("res://scripts/Armors.gd")

# =========================================================
# DARKHIDE - GameState (Autoload Singleton)
# Holds the player's persistent state for the current vessel.
# =========================================================

var player_name: String = "Adventurer"
var profession: String = "Warrior"  # "Warrior", "Archer", "Sorcerer"

var level: int = 1
var xp: int = 0
var xp_to_next: int = 150

var max_hp: int = 50
var hp: int = 50
var max_mp: int = 20
var mp: int = 20

var strength: int = 5
var defence: int = 5
var magic: int = 5
var crit: int = 5

var gold: int = 100

var inventory: Array = []   # e.g. ["Healing Potion", "Magic Flask"]
var skills: Array = []      # e.g. ["Battle Focus", "Slaughter"]

var weapon: String = "Rusty Sword"
var weapon_base_damage: int = 8
var owned_weapons: Array = ["Rusty Sword"]
var armor: String = "Traveler's Clothes"
var owned_armors: Array = ["Traveler's Clothes"]

var current_wave: int = 0
var total_waves: int = 10
var current_chapter: int = 1
var dungeons_cleared: int = 0
var chapter_one_dungeons_cleared: int = 0

var vessel_name: String = "an unnamed vessel"
var tutorial_dungeon_cleared: bool = false
var first_boss_defeated: bool = false
var chapter_two_boss_defeated: bool = false


func to_save_data() -> Dictionary:
	return {
		"player_name": player_name,
		"profession": profession,
		"level": level,
		"xp": xp,
		"xp_to_next": xp_to_next,
		"max_hp": max_hp,
		"hp": hp,
		"max_mp": max_mp,
		"mp": mp,
		"strength": strength,
		"defence": defence,
		"magic": magic,
		"crit": crit,
		"gold": gold,
		"inventory": inventory.duplicate(),
		"skills": skills.duplicate(),
		"weapon": weapon,
		"weapon_base_damage": weapon_base_damage,
		"owned_weapons": owned_weapons.duplicate(),
		"armor": armor,
		"owned_armors": owned_armors.duplicate(),
		"current_wave": current_wave,
		"total_waves": total_waves,
		"current_chapter": current_chapter,
		"dungeons_cleared": dungeons_cleared,
		"chapter_one_dungeons_cleared": chapter_one_dungeons_cleared,
		"vessel_name": vessel_name,
		"tutorial_dungeon_cleared": tutorial_dungeon_cleared,
		"first_boss_defeated": first_boss_defeated,
		"chapter_two_boss_defeated": chapter_two_boss_defeated
	}


func load_save_data(data: Dictionary) -> bool:
	var required_types := {
		"player_name": TYPE_STRING,
		"profession": TYPE_STRING,
		"level": TYPE_INT,
		"xp": TYPE_INT,
		"xp_to_next": TYPE_INT,
		"max_hp": TYPE_INT,
		"hp": TYPE_INT,
		"max_mp": TYPE_INT,
		"mp": TYPE_INT,
		"strength": TYPE_INT,
		"defence": TYPE_INT,
		"magic": TYPE_INT,
		"crit": TYPE_INT,
		"gold": TYPE_INT,
		"inventory": TYPE_ARRAY,
		"skills": TYPE_ARRAY,
		"weapon": TYPE_STRING,
		"weapon_base_damage": TYPE_INT,
		"current_wave": TYPE_INT,
		"total_waves": TYPE_INT,
		"vessel_name": TYPE_STRING,
		"tutorial_dungeon_cleared": TYPE_BOOL,
		"first_boss_defeated": TYPE_BOOL
	}
	for key in required_types:
		if not data.has(key) or typeof(data[key]) != required_types[key]:
			return false
	var saved_profession: String = data["profession"]
	if not ["Warrior", "Archer", "Sorcerer"].has(saved_profession):
		return false
	var saved_owned_weapons: Variant = data.get("owned_weapons", [data["weapon"]])
	var saved_armor: Variant = data.get("armor", "Traveler's Clothes")
	var saved_owned_armors: Variant = data.get("owned_armors", ["Traveler's Clothes"])
	if typeof(saved_owned_weapons) != TYPE_ARRAY or typeof(saved_armor) != TYPE_STRING:
		return false
	if typeof(saved_owned_armors) != TYPE_ARRAY:
		return false
	for saved_weapon in saved_owned_weapons:
		if typeof(saved_weapon) != TYPE_STRING:
			return false
	for saved_armor_name in saved_owned_armors:
		if typeof(saved_armor_name) != TYPE_STRING or ArmorCatalog.get_by_name(str(saved_armor_name)).is_empty():
			return false
	if not saved_owned_weapons.has(data["weapon"]) or not saved_owned_armors.has(saved_armor):
		return false
	var saved_weapon_data: Dictionary = WeaponCatalog.get_by_name(saved_profession, str(data["weapon"]))
	if saved_weapon_data.is_empty():
		return false
	for saved_weapon_name in saved_owned_weapons:
		if WeaponCatalog.get_by_name(saved_profession, str(saved_weapon_name)).is_empty():
			return false
	if ArmorCatalog.get_by_name(str(saved_armor)).is_empty():
		return false
	var saved_dungeons_cleared: int = 0
	if data.has("dungeons_cleared"):
		if typeof(data["dungeons_cleared"]) != TYPE_INT:
			return false
		saved_dungeons_cleared = data["dungeons_cleared"]
	else:
		saved_dungeons_cleared = 1 if data["tutorial_dungeon_cleared"] else 0
	var saved_chapter: int = 1
	if data.has("current_chapter"):
		if typeof(data["current_chapter"]) != TYPE_INT:
			return false
		saved_chapter = data["current_chapter"]
	elif data["first_boss_defeated"]:
		saved_chapter = 2
	var saved_chapter_one_dungeons: int = 0
	if data.has("chapter_one_dungeons_cleared"):
		if typeof(data["chapter_one_dungeons_cleared"]) != TYPE_INT:
			return false
		saved_chapter_one_dungeons = data["chapter_one_dungeons_cleared"]
	elif data["first_boss_defeated"]:
		saved_chapter_one_dungeons = 7
	else:
		saved_chapter_one_dungeons = saved_dungeons_cleared
	var saved_chapter_two_boss_defeated: bool = false
	if data.has("chapter_two_boss_defeated"):
		if typeof(data["chapter_two_boss_defeated"]) != TYPE_BOOL:
			return false
		saved_chapter_two_boss_defeated = data["chapter_two_boss_defeated"]
	if not data.has("current_chapter") and saved_chapter == 2:
		saved_dungeons_cleared = 0

	if data["level"] < 1 or data["max_hp"] < 1 or data["max_mp"] < 0:
		return false
	if data["hp"] < 0 or data["hp"] > data["max_hp"]:
		return false
	if data["mp"] < 0 or data["mp"] > data["max_mp"]:
		return false
	if data["xp"] < 0 or data["xp_to_next"] < 1:
		return false
	if data["current_wave"] < 0 or data["total_waves"] < 1:
		return false
	if saved_chapter < 1 or saved_chapter > 2:
		return false
	if saved_chapter_one_dungeons < 0 or saved_chapter_one_dungeons > 7:
		return false
	if saved_dungeons_cleared < 0 or saved_dungeons_cleared > (6 if saved_chapter == 1 else 8):
		return false
	if (saved_chapter == 1 and data["first_boss_defeated"]) or \
		(saved_chapter == 2 and not data["first_boss_defeated"]):
		return false
	if saved_chapter == 2 and saved_chapter_one_dungeons != 7:
		return false
	if saved_chapter == 2 and (
		(saved_chapter_two_boss_defeated and saved_dungeons_cleared != 8) or
		(not saved_chapter_two_boss_defeated and saved_dungeons_cleared > 7)
	):
		return false
	for item in data["inventory"]:
		if typeof(item) != TYPE_STRING:
			return false
	for skill in data["skills"]:
		if typeof(skill) != TYPE_STRING:
			return false

	player_name = data["player_name"]
	profession = saved_profession
	level = data["level"]
	xp = data["xp"]
	xp_to_next = data["xp_to_next"]
	max_hp = data["max_hp"]
	hp = data["hp"]
	max_mp = data["max_mp"]
	mp = data["mp"]
	strength = data["strength"]
	defence = data["defence"]
	magic = data["magic"]
	crit = data["crit"]
	gold = data["gold"]
	inventory = data["inventory"].duplicate()
	skills = data["skills"].duplicate()
	weapon = data["weapon"]
	weapon_base_damage = saved_weapon_data["damage"]
	owned_weapons = saved_owned_weapons.duplicate()
	armor = saved_armor
	owned_armors = saved_owned_armors.duplicate()
	current_wave = data["current_wave"]
	total_waves = data["total_waves"]
	current_chapter = saved_chapter
	dungeons_cleared = saved_dungeons_cleared
	chapter_one_dungeons_cleared = saved_chapter_one_dungeons
	vessel_name = data["vessel_name"]
	tutorial_dungeon_cleared = data["tutorial_dungeon_cleared"]
	first_boss_defeated = data["first_boss_defeated"]
	chapter_two_boss_defeated = saved_chapter_two_boss_defeated
	return true


func reset_game(chosen_profession: String = "Warrior") -> void:
	profession = chosen_profession
	level = 1
	xp = 0
	xp_to_next = 150
	gold = 100
	inventory = ["Healing Potion", "Healing Potion"]
	skills = []
	current_wave = 0
	current_chapter = 1
	dungeons_cleared = 0
	chapter_one_dungeons_cleared = 0
	vessel_name = "an unnamed vessel"
	tutorial_dungeon_cleared = false
	first_boss_defeated = false
	chapter_two_boss_defeated = false
	_apply_profession_defaults()
	owned_weapons = [weapon]
	armor = "Traveler's Clothes"
	owned_armors = [armor]


func _apply_profession_defaults() -> void:
	match profession:
		"Warrior":
			max_hp = 60
			max_mp = 15
			strength = 7
			defence = 6
			magic = 2
			crit = 5
			weapon = "Rusty Sword"
			weapon_base_damage = 9
		"Archer":
			max_hp = 45
			max_mp = 20
			strength = 4
			defence = 4
			magic = 3
			crit = 8
			weapon = "Worn Bow"
			weapon_base_damage = 7
		"Sorcerer":
			max_hp = 40
			max_mp = 30
			strength = 2
			defence = 3
			magic = 8
			crit = 4
			weapon = "Cracked Staff"
			weapon_base_damage = 6
	hp = max_hp
	mp = max_mp


func add_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_to_next:
		xp -= xp_to_next
		_level_up()


func _level_up() -> void:
	level += 1
	max_hp += 8
	max_mp += 4
	hp = max_hp
	mp = max_mp
	strength += 1
	defence += 1
	magic += 1
	crit += 1
	xp_to_next = int(round(xp_to_next * 1.2))


func add_gold(amount: int) -> void:
	gold += amount


func spend_gold(amount: int) -> bool:
	if gold >= amount:
		gold -= amount
		return true
	return false


# Called when a chapter boss is defeated and the Soul Box is opened.
# Per the design doc: each chapter boss is one of the fallen gods whose
# vessel you inherit — boosts Strength and Crit, grants a profession-specific
# skill (Slaughter / Multi-Pierce / Magic Vines for the first one), and this
# new vessel is a strict upgrade over the last — old stats aren't kept, but
# weapons are.
func apply_vessel_upgrade(new_vessel_name: String) -> void:
	vessel_name = new_vessel_name
	strength += 4
	crit += 4
	max_hp += 15
	max_mp += 10
	hp = max_hp
	mp = max_mp

	var new_skill := ""
	match profession:
		"Warrior":
			new_skill = "Slaughter"
		"Archer":
			new_skill = "Multi-Pierce"
		"Sorcerer":
			new_skill = "Magic Vines"

	if new_skill != "" and not skills.has(new_skill):
		skills.append(new_skill)


func get_attack_damage(is_skill_boosted: bool = false) -> int:
	var stat_mod: float = 1.0 + (float(strength) * 0.02)
	var dmg: float = float(weapon_base_damage) * stat_mod

	if is_skill_boosted:
		dmg *= 1.2  # Battle Focus: +20% damage this round

	var crit_chance: float = float(crit) * 0.01
	if randf() < crit_chance:
		dmg *= 1.5

	return int(round(dmg))
