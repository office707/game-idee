class_name SaveGame
extends RefCounted
## Reads and writes the save file. Raise VERSION and extend _upgrade() when the format changes.

const VERSION: int = 1

static var path: String = "user://save.json"


static func write(data: Dictionary) -> void:
	data["version"] = VERSION
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_warning("Could not save: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(data))
	file.close()


## Returns an empty dictionary if there is nothing usable.
static func read() -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or json.data is not Dictionary:
		return {}
	return _upgrade(json.data)


static func erase() -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


static func _upgrade(data: Dictionary) -> Dictionary:
	if int(data.get("version", 0)) != VERSION:
		return {}
	return data
