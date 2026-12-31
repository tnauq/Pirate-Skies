class_name HookLine
extends RefCounted
## A taut grappling line. Slack does nothing. Tight, it takes only the motion that would stretch it.


var _length: float = 0.0
var _held: bool = false


func attach(from: Vector3, to: Vector3) -> bool:
	var span: float = from.distance_to(to)
	if span > Tune.number("hook.reach"):
		return false
	_length = span
	_held = true
	return true


func cut() -> void:
	_held = false


func pull(at: Vector3, velocity: Vector3, anchor: Vector3, dt: float) -> Vector3:
	if not _held:
		return velocity
	var offset: Vector3 = at - anchor
	var dist: float = offset.length()
	if dist <= _length or dist == 0.0:
		return velocity
	var radial: Vector3 = offset / dist
	var stretch: float = velocity.dot(radial)
	if stretch > 0.0:
		velocity -= radial * stretch
	return velocity
