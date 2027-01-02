extends RefCounted
## A jungle altar block with a slab top.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var wide: float = rng.randf_range(1.1, 1.6)
	var deep: float = rng.randf_range(0.7, 1.05)
	var high: float = rng.randf_range(0.7, 1.05)
	_box(pen, Vector3(0.0, high * 0.5, 0.0), Vector3(wide, high, deep), I.BASE)
	_box(pen, Vector3(0.0, high + 0.07, 0.0), Vector3(wide + 0.22, 0.14, deep + 0.22), I.TRIM)
	var horn: float = rng.randf_range(0.18, 0.32)
	_box(pen, Vector3(-wide * 0.38, high + 0.14 + horn * 0.5, -deep * 0.32), Vector3(0.12, horn, 0.12), I.DARK)
	_box(pen, Vector3(wide * 0.38, high + 0.14 + horn * 0.5, -deep * 0.32), Vector3(0.12, horn, 0.12), I.DARK)
	_box(pen, Vector3(0.0, high + 0.2, 0.05), Vector3(wide * 0.28, 0.08, deep * 0.28), I.GLOW)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Altar"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, high + 0.16, 0.0)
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
