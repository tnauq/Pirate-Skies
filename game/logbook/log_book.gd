class_name LogBook
extends RefCounted
## Found, sold and lost. Newest line first. Only the last 200 stay.

const LIMIT: int = 200
const PATH: String = "user://logbook.json"
const FOUND: String = "found"
const SOLD: String = "sold"
const LOST: String = "lost"

var _lines: Array[Dictionary] = []


func found(name: String) -> void:
	_push(FOUND, name)


func sold(name: String) -> void:
	_push(SOLD, name)


func lost(name: String) -> void:
	_push(LOST, name)


func count() -> int:
	return _lines.size()


func entries() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for line: Dictionary in _lines:
		out.append(line.duplicate())
	return out


func line_text(index: int) -> String:
	if index < 0 or index >= _lines.size():
		return ""
	var line: Dictionary = _lines[index]
	return "%s %s" % [str(line.get("kind", "")), str(line.get("name", ""))]


func write() -> bool:
	var rows: Array = []
	for line: Dictionary in _lines:
		rows.append(line)
	var tmp: String = PATH + ".tmp"
	var file: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(rows))
	file.flush()
	file.close()
	DirAccess.remove_absolute(PATH)
	DirAccess.rename_absolute(tmp, PATH)
	return FileAccess.file_exists(PATH)


func read() -> bool:
	_lines.clear()
	if not FileAccess.file_exists(PATH):
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not parsed is Array:
		return false
	for item: Variant in parsed as Array:
		if not item is Dictionary:
			continue
		var row: Dictionary = item as Dictionary
		_push(str(row.get("kind", "")), str(row.get("name", "")), false)
	return true


func _push(kind: String, name: String, front: bool = true) -> void:
	if kind.is_empty() or name.is_empty():
		return
	var line: Dictionary = {"kind": kind, "name": name}
	if front:
		_lines.insert(0, line)
	else:
		_lines.append(line)
	while _lines.size() > LIMIT:
		_lines.remove_at(_lines.size() - 1)
