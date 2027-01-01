extends RefCounted
## A short covered stone tunnel. Seed changes length and height.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var length: float = rng.randf_range(2.0, 3.0)
	var high: float = rng.randf_range(1.4, 1.9)
	var wide: float = rng.randf_range(1.3, 1.8)
	var wall: float = rng.randf_range(0.18, 0.28)
	_box(pen, Vector3(0.0, 0.08, 0.0), Vector3(wide, 0.16, length), I.DARK)
	_box(pen, Vector3(-wide * 0.5 + wall * 0.5, high * 0.5, 0.0), Vector3(wall, high, length), I.BASE)
	_box(pen, Vector3(wide * 0.5 - wall * 0.5, high * 0.5, 0.0), Vector3(wall, high, length), I.BASE)
	_box(pen, Vector3(0.0, high + 0.1, 0.0), Vector3(wide + 0.08, 0.2, length + 0.08), I.TRIM)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "CoveredTunnel"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, high + 0.22, 0.0)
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
