class_name Tune
extends RefCounted
## Every number a playtest might change, read from `tune.json`. No other file holds one.
##
##     var speed: float = Tune.number("cannon.speed")

const FILE: String = "res://game/core/tune.json"

static var _numbers: Dictionary[String, float] = {}


## The number with this name. Asking for one that doesn't exist is an error.
static func number(name: String) -> float:
	if _numbers.is_empty():
		_read()
	if not _numbers.has(name):
		push_error("There's no number called \"%s\" in %s." % [name, FILE])
		return 0.0
	return _numbers[name]


## Every name, in order.
static func names() -> PackedStringArray:
	if _numbers.is_empty():
		_read()
	var found: PackedStringArray = PackedStringArray(_numbers.keys())
	found.sort()
	return found


## Changes a number until the game closes, or until `restore`. For tests, simulations and tuning while playing.
static func change(name: String, value: float) -> void:
	number(name)
	if _numbers.has(name):
		_numbers[name] = value


## Puts every number back to what the file says.
static func restore() -> void:
	_numbers.clear()


static func _read() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	if not data is Dictionary:
		push_error("%s can't be read." % FILE)
		return
	for group: String in ["gdd", "proposed"]:
		var numbers: Dictionary = (data as Dictionary).get(group, {})
		for name: String in numbers:
			_numbers[name] = float(numbers[name])
