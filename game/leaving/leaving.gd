class_name Leaving
extends RefCounted
## What happens to a ship when a sailor drops, comes back, or quits.

const CONNECTED: int = 0
const DROPPED: int = 1

## True once the last sailor has quit and the ship is a wreck.
var sunk: bool = false
## True while the ship (or its wreck) is still in the world.
var present: bool = true

var _crew: Dictionary[String, int] = {}
var _empty_for: float = 0.0
var _cargo: Array[String] = []
var _upgrades: Array[String] = []


func _init(
	cargo: PackedStringArray = PackedStringArray(),
	upgrades: PackedStringArray = PackedStringArray()
) -> void:
	for item: String in cargo:
		_cargo.append(item)
	for item: String in upgrades:
		_upgrades.append(item)


func board(sailor: String) -> void:
	if sunk or not present or sailor.is_empty():
		return
	_crew[sailor] = CONNECTED
	_empty_for = 0.0


func drop(sailor: String) -> void:
	if not _crew.has(sailor):
		return
	if int(_crew[sailor]) != CONNECTED:
		return
	_crew[sailor] = DROPPED


func come_back(sailor: String) -> bool:
	if not can_rejoin(sailor):
		return false
	_crew[sailor] = CONNECTED
	_empty_for = 0.0
	return true


func quit(sailor: String) -> void:
	if not _crew.has(sailor):
		return
	_crew.erase(sailor)
	if _crew.is_empty():
		_sink()


func step(dt: float) -> void:
	if sunk or not present or dt <= 0.0:
		return
	if _connected() > 0:
		_empty_for = 0.0
		return
	if _crew.is_empty():
		return
	_empty_for += dt
	if _empty_for + 0.0001 < _window():
		return
	present = false
	_crew.clear()


func attackable() -> bool:
	return present and not sunk


func can_rejoin(sailor: String) -> bool:
	if sunk or not present:
		return false
	if not _crew.has(sailor):
		return false
	return int(_crew[sailor]) == DROPPED


func has_cargo(item: String) -> bool:
	return _cargo.has(item)


func has_upgrade(item: String) -> bool:
	return _upgrades.has(item)


func take_loose(item: String) -> bool:
	if not sunk:
		return false
	var at: int = _cargo.find(item)
	if at < 0:
		return false
	_cargo.remove_at(at)
	return true


func connected_count() -> int:
	return _connected()


func _sink() -> void:
	sunk = true
	_upgrades.clear()
	_crew.clear()


func _connected() -> int:
	var n: int = 0
	for sailor: String in _crew:
		if int(_crew[sailor]) == CONNECTED:
			n += 1
	return n


func _window() -> float:
	return Tune.number("leaving.rejoin_minutes") * 60.0
