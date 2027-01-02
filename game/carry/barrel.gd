class_name Barrel
extends RefCounted
## One kind of supply, with a count and a cap.

var kind: String
var capacity: int
var count: int


func _init(p_kind: String, p_capacity: int, p_count: int = 0) -> void:
	kind = p_kind
	capacity = maxi(p_capacity, 0)
	count = clampi(p_count, 0, capacity)


func take_one() -> bool:
	if count <= 0:
		return false
	count -= 1
	return true


func put_one() -> bool:
	if count >= capacity:
		return false
	count += 1
	return true
