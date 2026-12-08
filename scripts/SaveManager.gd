extends Node

const SAVE_FILE := "user://darkhide_save.json"
const SAVE_VERSION := 1

var last_error: String = ""


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_FILE)


func save_game(data: Dictionary) -> bool:
	last_error = ""
	var file := FileAccess.open(SAVE_FILE, FileAccess.WRITE)
	if file == null:
		last_error = "Could not open the save file: %s" % error_string(FileAccess.get_open_error())
		push_error(last_error)
		return false

	file.store_string(JSON.stringify({
		"version": SAVE_VERSION,
		"data": data
	}, "\t"))
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		last_error = "Could not write the save file: %s" % error_string(write_error)
		push_error(last_error)
		return false
	return true


func load_game() -> Dictionary:
	last_error = ""
	var file := FileAccess.open(SAVE_FILE, FileAccess.READ)
	if file == null:
		last_error = "Could not open the save file: %s" % error_string(FileAccess.get_open_error())
		push_error(last_error)
		return {}

	var json := JSON.new()
	var parse_error := json.parse(file.get_as_text())
	file.close()
	if parse_error != OK:
		last_error = "Could not parse the save file at line %d: %s" % [
			json.get_error_line(),
			json.get_error_message()
		]
		push_error(last_error)
		return {}

	if typeof(json.data) != TYPE_DICTIONARY:
		last_error = "The save file has an invalid format."
		push_error(last_error)
		return {}

	var envelope: Dictionary = json.data
	if typeof(envelope.get("version")) != TYPE_INT or envelope["version"] != SAVE_VERSION:
		last_error = "The save file version is not supported."
		push_error(last_error)
		return {}
	if typeof(envelope.get("data")) != TYPE_DICTIONARY:
		last_error = "The save file is missing game data."
		push_error(last_error)
		return {}
	return envelope["data"]
