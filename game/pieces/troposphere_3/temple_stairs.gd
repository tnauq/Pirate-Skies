extends RefCounted
## Overgrown temple stairs. Seed changes width, count and rise.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var steps: int = 4 + int(seed % 3)
	var width: float = rng.randf_range(1.6, 2.4)
	var tread: float = rng.randf_range(0.38, 0.52)
	var rise: float = rng.randf_range(0.18, 0.28)
	for n: int in steps:
		var y: float = rise * (float(n) + 0.5)
		var z: float = tread * (float(n) + 0.5)
		var w: float = width - float(n) * rng.randf_range(0.04, 0.08)
		_box(pen, Vector3(0.0, y, z), Vector3(w, rise, tread), I.BASE if n % 2 == 0 else I.DARK)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "TempleStairs"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, rise * float(steps) + 0.02, tread * (float(steps) - 0.5))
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
