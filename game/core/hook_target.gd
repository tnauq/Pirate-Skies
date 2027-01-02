class_name HookTarget
extends RefCounted
var hold := Vector3.ZERO
var velocity := Vector3.ZERO
var mass := INF

func at(seconds: float) -> Vector3:
	return hold + velocity * seconds
