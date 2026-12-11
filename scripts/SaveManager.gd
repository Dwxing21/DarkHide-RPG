extends Node

const SAVE_FILE := "user://darkhide_save.json"
const TEMP_FILE := "user://darkhide_save.tmp"
const BACKUP_FILE := "user://darkhide_save.bak"
const SAVE_FILE_NAME := "darkhide_save.json"
const TEMP_FILE_NAME := "darkhide_save.tmp"
const BACKUP_FILE_NAME := "darkhide_save.bak"
const SAVE_VERSION := 1

var last_error: String = ""


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_FILE) \
		or FileAccess.file_exists(TEMP_FILE) \
		or FileAccess.file_exists(BACKUP_FILE)


func save_game(data: Dictionary) -> bool:
	last_error = ""
	var file := FileAccess.open(TEMP_FILE, FileAccess.WRITE)
	if file == null:
		last_error = "Could not open the temporary save file: %s" % error_string(FileAccess.get_open_error())
		push_error(last_error)
		return false

	file.store_string(JSON.stringify({
		"version": SAVE_VERSION,
		"data": data
	}, "\t"))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		last_error = "Could not write the temporary save file: %s" % error_string(write_error)
		push_error(last_error)
		return false

	var save_directory := DirAccess.open("user://")
	if save_directory == null:
		last_error = "Could not access the save directory: %s" % error_string(DirAccess.get_open_error())
		push_error(last_error)
		return false

	var had_current_save := save_directory.file_exists(SAVE_FILE_NAME)
	if had_current_save:
		if save_directory.file_exists(BACKUP_FILE_NAME):
			var remove_error := save_directory.remove(BACKUP_FILE_NAME)
			if remove_error != OK:
				last_error = "Could not replace the save backup: %s" % error_string(remove_error)
				push_error(last_error)
				return false

		var backup_error := save_directory.rename(SAVE_FILE_NAME, BACKUP_FILE_NAME)
		if backup_error != OK:
			last_error = "Could not back up the existing save: %s" % error_string(backup_error)
			push_error(last_error)
			return false

	var commit_error := save_directory.rename(TEMP_FILE_NAME, SAVE_FILE_NAME)
	if commit_error != OK:
		var restore_error := OK
		if had_current_save:
			restore_error = save_directory.rename(BACKUP_FILE_NAME, SAVE_FILE_NAME)
		last_error = "Could not finalize the save file: %s" % error_string(commit_error)
		if restore_error != OK:
			last_error += " The previous save could not be restored: %s" % error_string(restore_error)
		push_error(last_error)
		return false

	return true


func load_game() -> Dictionary:
	last_error = ""
	var candidates: Array[String] = [SAVE_FILE, TEMP_FILE, BACKUP_FILE]
	var failures: Array[String] = []
	var found_file := false
	for path in candidates:
		if not FileAccess.file_exists(path):
			continue
		found_file = true
		var data := _read_save_file(path)
		if not data.is_empty():
			if path != SAVE_FILE:
				push_warning("Recovered DARKHIDE save from %s." % path.get_file())
			last_error = ""
			return data
		failures.append("%s: %s" % [path.get_file(), last_error])

	if not found_file:
		last_error = "No save file was found."
	else:
		var failure_details := ""
		for failure in failures:
			if not failure_details.is_empty():
				failure_details += "; "
			failure_details += failure
		last_error = "No valid save file could be loaded. %s" % failure_details
	push_error(last_error)
	return {}


func _read_save_file(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		last_error = "Could not open the save file: %s" % error_string(FileAccess.get_open_error())
		return {}

	var json := JSON.new()
	var contents := file.get_as_text()
	var read_error := file.get_error()
	file.close()
	if read_error != OK:
		last_error = "Could not read the save file: %s" % error_string(read_error)
		return {}

	var parse_error := json.parse(contents)
	if parse_error != OK:
		last_error = "Could not parse the save file at line %d: %s" % [
			json.get_error_line(),
			json.get_error_message()
		]
		return {}

	var parsed_data: Variant = _normalize_json_numbers(json.data)
	if typeof(parsed_data) != TYPE_DICTIONARY:
		last_error = "The save file has an invalid format."
		return {}

	var envelope: Dictionary = parsed_data
	if typeof(envelope.get("version")) != TYPE_INT or envelope["version"] != SAVE_VERSION:
		last_error = "The save file version is not supported."
		return {}
	if typeof(envelope.get("data")) != TYPE_DICTIONARY:
		last_error = "The save file is missing game data."
		return {}
	return envelope["data"]


func _normalize_json_numbers(value: Variant) -> Variant:
	if typeof(value) == TYPE_FLOAT:
		if value == floor(value) and absf(value) <= 9007199254740991.0:
			return int(value)
	elif typeof(value) == TYPE_ARRAY:
		var normalized_array: Array = []
		for item in value:
			normalized_array.append(_normalize_json_numbers(item))
		return normalized_array
	elif typeof(value) == TYPE_DICTIONARY:
		var normalized_dictionary: Dictionary = {}
		for key in value:
			normalized_dictionary[key] = _normalize_json_numbers(value[key])
		return normalized_dictionary
	return value
