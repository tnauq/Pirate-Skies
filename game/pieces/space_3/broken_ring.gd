extends RefCounted
## A station ring with a missing sector. Seed changes radius and the gap.

const PALETTE: Material = preload("res://game/look/space.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var radius: float = 1.15 + float(seed) * 0.16
	var tube: float = 0.16 + float(seed) * 0.02
	var sides: int = 10
	var missing: int = 1 + (seed % 3)
	var wobble: float = rng.randf_range(0.02, 0.05)
	for i: int in sides - missing:
		var t: float = TAU * float(i) / float(sides)
		var jiggle: float = 1.0 + sin(t * 2.0 + float(seed)) * wobble
		var x: float = cos(t) * radius * jiggle
		var z: float = sin(t) * radius * jiggle
		var ink: LowPoly.Ink = I.TRIM if i == 0 or i == sides - missing - 1 else I.BASE
		_box(pen, Vector3(x, 0.0, z), Vector3(tube * 2.2, tube * 1.6, tube * 2.2), ink)
	var stub_t: float = TAU * float(sides - missing) / float(sides)
	var stub_x: float = cos(stub_t) * radius
	var stub_z: float = sin(stub_t) * radius
	_box(pen, Vector3(stub_x * 0.82, 0.0, stub_z * 0.82), Vector3(tube * 1.4, tube * 2.4, tube * 1.4), I.GLOW)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "BrokenRing"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(radius, tube * 0.8 + 0.02, 0.0)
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
