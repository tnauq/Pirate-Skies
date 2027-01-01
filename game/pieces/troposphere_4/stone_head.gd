extends RefCounted
## A weathered stone head. Seed changes size and jaw.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var w: float = rng.randf_range(0.9, 1.3)
	var h: float = rng.randf_range(1.3, 1.8)
	var d: float = rng.randf_range(0.7, 1.0)
	_box(pen, Vector3(0.0, h * 0.5, 0.0), Vector3(w, h, d), I.BASE)
	_box(pen, Vector3(0.0, h * 0.78, d * 0.42), Vector3(w * 0.92, h * 0.16, d * 0.22), I.DARK)
	_box(pen, Vector3(0.0, h * 0.52, d * 0.52), Vector3(w * 0.22, h * 0.28, d * 0.28), I.TRIM)
	_box(pen, Vector3(-w * 0.22, h * 0.62, d * 0.48), Vector3(w * 0.16, h * 0.1, d * 0.08), I.DARK)
	_box(pen, Vector3(w * 0.22, h * 0.62, d * 0.48), Vector3(w * 0.16, h * 0.1, d * 0.08), I.DARK)
	var jaw: float = rng.randf_range(0.18, 0.32)
	_box(pen, Vector3(0.0, h * 0.22, d * 0.38), Vector3(w * 0.7, jaw, d * 0.3), I.GLOW)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "StoneHead"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, h + 0.02, 0.0)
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
