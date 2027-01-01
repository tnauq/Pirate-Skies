class_name ChartPlace
extends RefCounted
## One spot on the chart. Unfound places stay off it.

var name: String = ""
var at: Vector3 = Vector3.ZERO
var found: bool = false


func _init(place_name: String = "", where: Vector3 = Vector3.ZERO, seen: bool = false) -> void:
	name = place_name
	at = where
	found = seen
