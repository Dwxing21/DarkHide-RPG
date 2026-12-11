extends RefCounted
class_name Armors

const CATALOG := [
	{"name": "Traveler's Clothes", "protection": 0, "cost": 0},
	{"name": "Leather Armor", "protection": 2, "cost": 60},
	{"name": "Iron Cuirass", "protection": 4, "cost": 150},
	{"name": "Shadowguard Armor", "protection": 6, "cost": 300}
]


static func get_all() -> Array:
	return CATALOG.duplicate(true)


static func get_by_name(armor_name: String) -> Dictionary:
	for armor in CATALOG:
		if armor["name"] == armor_name:
			return armor.duplicate(true)
	return {}
