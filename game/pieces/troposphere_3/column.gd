extends RefCounted
## A standing column and a broken drum beside it.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var tall: float = rng.randf_range(2.2, 3.1)
	var thick: float = rng.randf_range(0.28, 0.42)
	_box(pen, Vector3(-0.55, 0.12, 0.0), Vector3(thick * 1.6, 0.24, thick * 1.6), I.DARK)
	_box(pen, Vector3(-0.55, tall * 0.5, 0.0), Vector3(thick, tall, thick), I.BASE)
	_box(pen, Vector3(-0.55, tall + 0.1, 0.0), Vector3(thick * 1.45, 0.2, thick * 1.45), I.TRIM)
	var stump: float = rng.randf_range(0.35, 0.7)
	_box(pen, Vector3(0.7, stump * 0.5, 0.15), Vector3(thick * 0.95, stump, thick * 0.95), I.DARK)
	_box(pen, Vector3(0.95, thick * 0.45, 0.85), Vector3(stump * 1.2, thick * 0.9, thick * 0.9), I.BASE)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Column"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(-0.55, tall + 0.22, 0.0)
	body.add_child(hook)
	return body


func _box(pen: LowPoly, at: Vector3, size: Vector3, ink: LowPoly.Ink) -> void:
	var hx: float = size.x * 0.5
	var hy: float = size.y * 0.5
	var hz: float = size.z * 0.5
	var c: Array[Vector3] = [
		at + Vector3(-hx, -hy, -hz), at + Vector3(hx, -hy, -hz),
		at + Vector3(hx, -hy, hz), at + Vector3(-hx, -hy, hz),
		at + Vector3(-hx, hy, -hz), at + Vector3(hx, hy, -hz),
		at + Vector3(hx, hy, hz), at + Vector3(-hx, hy, hz),
	]
	pen.face(PackedVector3Array([c[0], c[3], c[2], c[1]]), ink)
	pen.face(PackedVector3Array([c[4], c[5], c[6], c[7]]), ink)
	pen.face(PackedVector3Array([c[0], c[1], c[5], c[4]]), ink)
	pen.face(PackedVector3Array([c[1], c[2], c[6], c[5]]), ink)
	pen.face(PackedVector3Array([c[2], c[3], c[7], c[6]]), ink)
	pen.face(PackedVector3Array([c[3], c[0], c[4], c[7]]), ink)
