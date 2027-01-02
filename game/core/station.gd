class_name Station
extends RefCounted
var occupant := -1
var setting := 0.0

func take(actor: int) -> bool:
	if actor < 0 or occupant != -1:
		return false
	occupant = actor
	return true

func use(actor: int, value: float) -> bool:
	if actor < 0 or occupant != actor:
		return false
	setting = value
	return true

func release(actor: int) -> void:
	if occupant == actor:
		occupant = -1
