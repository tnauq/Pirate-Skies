extends RefCounted
## A plank footbridge with camber, rails and stone abutments.

const PALETTE: Material = preload("res://game/look/mesosphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var length: float = rng.randf_range(3.2, 4.4)
	var width: float = rng.randf_range(0.85, 1.2)
	var rise: float = rng.randf_range(0.12, 0.22)
	var planks: int = 6 + int(seed % 3)
	for n: int in planks:
		var t: float = float(n) / float(planks - 1)
		var x: float = lerpf(-length * 0.5, length * 0.5, t)
		var y: float = 0.16 + sin(t * PI) * rise
		var half: float = width * 0.5 * rng.randf_range(0.92, 1.04)
		pen.face(PackedVector3Array([
			Vector3(x - 0.08, y + 0.05, -half), Vector3(x - 0.08, y + 0.05, half),
			Vector3(x + 0.08, y + 0.05, half), Vector3(x + 0.08, y + 0.05, -half),
		]), I.BASE if n % 2 == 0 else I.DARK)
		pen.face(PackedVector3Array([
			Vector3(x - 0.08, y, -half), Vector3(x + 0.08, y, -half),
			Vector3(x + 0.08, y, half), Vector3(x - 0.08, y, half),
		]), I.DARK)
	var rail_h: float = rng.randf_range(0.55, 0.75)
	for side: float in [-1.0, 1.0]:
		var z: float = side * (width * 0.5)
		for n: int in 4:
			var t: float = float(n) / 3.0
			var x: float = lerpf(-length * 0.42, length * 0.42, t)
			var y: float = 0.16 + sin(t * PI) * rise
			_post(pen, Vector3(x, y, z), rail_h)
		_rail(pen, length, width, rise, z, rail_h)
	_abutment(pen, Vector3(-length * 0.5, 0.0, 0.0), width, I.TRIM)
	_abutment(pen, Vector3(length * 0.5, 0.0, 0.0), width, I.TRIM)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Footbridge"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, 0.22 + rise + 0.02, 0.0)
	body.add_child(hook)
	return body


func _post(pen: LowPoly, at: Vector3, high: float) -> void:
	pen.face(PackedVector3Array([
		at + Vector3(-0.04, 0.0, -0.04), at + Vector3(0.04, 0.0, -0.04),
		at + Vector3(0.04, high, -0.04), at + Vector3(-0.04, high, -0.04),
	]), I.DARK)
	pen.face(PackedVector3Array([
		at + Vector3(-0.04, 0.0, 0.04), at + Vector3(-0.04, high, 0.04),
		at + Vector3(0.04, high, 0.04), at + Vector3(0.04, 0.0, 0.04),
	]), I.DARK)


func _rail(pen: LowPoly, length: float, width: float, rise: float, z: float, rail_h: float) -> void:
	var a := Vector3(-length * 0.42, 0.16 + rail_h, z)
	var b := Vector3(0.0, 0.16 + rise + rail_h, z)
	var c := Vector3(length * 0.42, 0.16 + rail_h, z)
	pen.face(PackedVector3Array([
		a + Vector3(0.0, 0.03, 0.03), b + Vector3(0.0, 0.03, 0.03),
		b + Vector3(0.0, -0.03, -0.03), a + Vector3(0.0, -0.03, -0.03),
	]), I.TRIM)
	pen.face(PackedVector3Array([
		b + Vector3(0.0, 0.03, 0.03), c + Vector3(0.0, 0.03, 0.03),
		c + Vector3(0.0, -0.03, -0.03), b + Vector3(0.0, -0.03, -0.03),
	]), I.TRIM)


func _abutment(pen: LowPoly, at: Vector3, width: float, ink: LowPoly.Ink) -> void:
	var hx: float = 0.28
	var hy: float = 0.22
	var hz: float = width * 0.55
	var c: Array[Vector3] = [
		at + Vector3(-hx, 0.0, -hz), at + Vector3(hx, 0.0, -hz),
		at + Vector3(hx, 0.0, hz), at + Vector3(-hx, 0.0, hz),
		at + Vector3(-hx, hy, -hz), at + Vector3(hx, hy, -hz),
		at + Vector3(hx, hy, hz), at + Vector3(-hx, hy, hz),
	]
	pen.face(PackedVector3Array([c[0], c[3], c[2], c[1]]), ink)
	pen.face(PackedVector3Array([c[4], c[5], c[6], c[7]]), ink)
	pen.face(PackedVector3Array([c[0], c[1], c[5], c[4]]), ink)
	pen.face(PackedVector3Array([c[1], c[2], c[6], c[5]]), ink)
	pen.face(PackedVector3Array([c[2], c[3], c[7], c[6]]), ink)
	pen.face(PackedVector3Array([c[3], c[0], c[4], c[7]]), ink)
