extends RefCounted
## A short footbridge with planks and side rails. Seed changes length and rail height.

const PALETTE: Material = preload("res://game/look/mesosphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var length: float = rng.randf_range(3.2, 4.6)
	var width: float = rng.randf_range(0.9, 1.3)
	var rail_h: float = rng.randf_range(0.7, 1.0)
	# Deck
	_box(pen, Vector3(0.0, 0.12, 0.0), Vector3(length, 0.18, width), I.BASE)
	# Planks hint (dark strips)
	var planks: int = 4 + int(seed % 2)
	for i: int in planks:
		var z: float = -width * 0.3 + float(i) * (width * 0.6 / float(planks - 1))
		_box(pen, Vector3(0.0, 0.22, z), Vector3(length * 0.95, 0.04, 0.08), I.DARK)
	# Rails
	for side: float in [-1.0, 1.0]:
		var z: float = side * (width * 0.5 - 0.06)
		_box(pen, Vector3(0.0, rail_h * 0.5 + 0.15, z), Vector3(length, 0.08, 0.08), I.TRIM)
		# Posts
		for x: float in [-length * 0.4, 0.0, length * 0.4]:
			_box(pen, Vector3(x, rail_h * 0.5 + 0.1, z), Vector3(0.1, rail_h, 0.1), I.DARK)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Footbridge"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, 0.4, 0.0)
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
