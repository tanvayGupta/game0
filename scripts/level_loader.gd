extends Node

var level_data: Dictionary = {}

func load_level(path: String) -> bool:
	if not FileAccess.file_exists(path):
		push_error("Level file not found: " + path)
		return false

	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Could not open level file: " + path)
		return false

	var json_text = file.get_as_text()
	var parsed_data = JSON.parse_string(json_text)

	if parsed_data == null or not parsed_data is Dictionary:
		push_error("Invalid level JSON.")
		return false

	level_data = parsed_data
	return true
