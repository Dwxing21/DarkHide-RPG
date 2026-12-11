extends RefCounted
class_name Weapons

const CATALOG := {
	"Warrior": [
		{"name": "Copper Sword", "damage": 12, "cost": 60},
		{"name": "Iron Sword", "damage": 16, "cost": 140},
		{"name": "Athenian Blade", "damage": 22, "cost": 280}
	],
	"Archer": [
		{"name": "Hunting Bow", "damage": 10, "cost": 60},
		{"name": "Recurve Bow", "damage": 14, "cost": 140},
		{"name": "Composite Bow", "damage": 20, "cost": 280}
	],
	"Sorcerer": [
		{"name": "Ash Staff", "damage": 9, "cost": 60},
		{"name": "Oak Staff", "damage": 13, "cost": 140},
		{"name": "Astral Staff", "damage": 19, "cost": 280}
	]
}


static func get_for_profession(profession: String) -> Array:
	return CATALOG.get(profession, []).duplicate(true)


static func get_by_name(profession: String, weapon_name: String) -> Dictionary:
	for weapon in CATALOG.get(profession, []):
		if weapon["name"] == weapon_name:
			return weapon.duplicate(true)
	return {}
