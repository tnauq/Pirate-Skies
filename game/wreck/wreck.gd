class_name Wreck
extends RefCounted
## Loose cargo from a sunk ship. Fitted upgrades are already gone.

signal pocket_failed
signal lava_destroyed(item: String)

## True once the weightless pocket has failed and loose cargo is falling.
var falling: bool = false
## Height of the wreck and of the cargo still on it. Up is +Y.
var height: float = 0.0

var _loose: Array[String] = []
var _lived: float = 0.0
var _lava_y: float = -INF


func _init(
	cargo: PackedStringArray = PackedStringArray(),
	supplies: PackedStringArray = PackedStringArray(),
	_upgrades: PackedStringArray = PackedStringArray(),
	lost_in_lava: bool = false
) -> void:
	if lost_in_lava:
		return
	for item: String in cargo:
		_loose.append(item)
	for item: String in supplies:
		_loose.append(item)


func step(dt: float) -> void:
	if dt <= 0.0:
		return
	if falling:
		return
	_lived += dt
	if _lived + 0.0001 < Tune.number("wreck.float_seconds"):
		return
	falling = true
	pocket_failed.emit()


func take(item: String) -> bool:
	var at: int = _loose.find(item)
	if at < 0:
		return false
	_loose.remove_at(at)
	return true


func lava_at(lava_height: float) -> void:
	_lava_y = lava_height
	if height > _lava_y:
		return
	while not _loose.is_empty():
		var item: String = _loose[0]
		_loose.remove_at(0)
		lava_destroyed.emit(item)
