class_name Drifting
extends RefCounted
## Wrecks found between islands. Spare planks, or a better hook spool.

const HOOK_IN: int = 8
const HOOK: String = "hook spool"
const PLANK: String = "plank"

var _left: Array[String] = []


func roll(rng: RandomNumberGenerator) -> Wreck:
	if _left.is_empty():
		_fill(rng)
	var item: String = _left.pop_back()
	if item == HOOK:
		return Wreck.new(PackedStringArray(), PackedStringArray([HOOK]))
	return Wreck.new(PackedStringArray(), PackedStringArray([PLANK, PLANK]))


func _fill(rng: RandomNumberGenerator) -> void:
	_left = [HOOK]
	for i: int in HOOK_IN - 1:
		_left.append(PLANK)
	for i: int in range(_left.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var swap: String = _left[i]
		_left[i] = _left[j]
		_left[j] = swap
