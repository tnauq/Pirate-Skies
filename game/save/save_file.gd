class_name SaveFile
extends RefCounted
## Banked gold, cosmetics and discoveries. Nothing else is written to disk.

const VERSION: int = 1
const PATH: String = "user://save.json"
const TEMP_PATH: String = "user://save.json.tmp"
const GOOD_PATH: String = "user://save.json.good"
const DAMAGED_PATH: String = "user://save.json.damaged"

var gold: int = 0
var cosmetics: PackedStringArray = PackedStringArray()
var discoveries: PackedStringArray = PackedStringArray()


func bank(amount: int) -> void:
	gold += amount


func add_cosmetic(name: String) -> void:
	if name.is_empty() or cosmetics.has(name):
		return
	cosmetics.append(name)


func add_discovery(name: String) -> void:
	if name.is_empty() or discoveries.has(name):
		return
	discoveries.append(name)


func has_cosmetic(name: String) -> bool:
	return cosmetics.has(name)


func has_discovery(name: String) -> bool:
	return discoveries.has(name)


## Write a second file first, then swap it into place and keep a last-good copy.
func write() -> bool:
	var body: String = JSON.stringify(_to_data())
	var tmp: FileAccess = FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if tmp == null:
		return false
	tmp.store_string(body)
	tmp.flush()
	tmp.close()
	if not _looks_good(FileAccess.get_file_as_string(TEMP_PATH)):
		DirAccess.remove_absolute(TEMP_PATH)
		return false
	_replace(PATH, TEMP_PATH)
	_copy(PATH, GOOD_PATH)
	return true


## Load the current file, or the last good one if the current file is damaged.
func read() -> bool:
	if _try(PATH):
		return true
	if FileAccess.file_exists(PATH):
		_set_aside(PATH)
	if _try(GOOD_PATH):
		_copy(GOOD_PATH, PATH)
		return true
	gold = 0
	cosmetics = PackedStringArray()
	discoveries = PackedStringArray()
	return false


func _to_data() -> Dictionary:
	return {
		"version": VERSION,
		"gold": gold,
		"cosmetics": Array(cosmetics),
		"discoveries": Array(discoveries),
	}


func _try(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var text: String = FileAccess.get_file_as_string(path)
	if not _looks_good(text):
		return false
	_from_data(JSON.parse_string(text) as Dictionary)
	return true


func _looks_good(text: String) -> bool:
	if text.is_empty():
		return false
	var parser: JSON = JSON.new()
	if parser.parse(text) != OK:
		return false
	return parser.data is Dictionary


func _from_data(data: Dictionary) -> void:
	gold = int(data.get("gold", data.get("banked", 0)))
	cosmetics = _names(data.get("cosmetics", []))
	discoveries = _names(data.get("discoveries", []))


func _names(value: Variant) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	if not value is Array:
		return out
	for item: Variant in value as Array:
		var name: String = str(item)
		if name.is_empty() or out.has(name):
			continue
		out.append(name)
	return out


func _set_aside(path: String) -> void:
	DirAccess.remove_absolute(DAMAGED_PATH)
	DirAccess.rename_absolute(path, DAMAGED_PATH)


func _replace(dest: String, src: String) -> void:
	DirAccess.remove_absolute(dest)
	DirAccess.rename_absolute(src, dest)


func _copy(src: String, dest: String) -> void:
	if not FileAccess.file_exists(src):
		return
	var text: String = FileAccess.get_file_as_string(src)
	var out: FileAccess = FileAccess.open(dest, FileAccess.WRITE)
	if out == null:
		return
	out.store_string(text)
	out.flush()
	out.close()
