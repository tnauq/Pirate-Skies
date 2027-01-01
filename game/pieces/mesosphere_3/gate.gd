extends RefCounted
## A castle gate with two piers and a lintel. Seed changes span and height.

const PALETTE: Material = preload("res://game/look/mesosphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var opening: float = rng.randf_range(1.3, 1.9)
	var pier_w: float = rng.randf_range(0.55, 0.78)
	var thick: float = rng.randf_range(0.48, 0.68)
	var pier_h: float = rng.randf_range(2.2, 2.9)
	var lintel_h: float = rng.randf_range(0.42, 0.62)
	var half: float = opening * 0.5 + pier_w * 0.5
	_box(pen, Vector3(-half, pier_h * 0.5, 0.0), Vector3(pier_w, pier_h, thick), I.BASE)
	_box(pen, Vector3(half, pier_h * 0.5, 0.0), Vector3(pier_w, pier_h, thick), I.BASE)
	var lintel_y: float = pier_h + lintel_h * 0.5
	var lintel_w: float = opening + pier_w * 2.0
	_box(pen, Vector3(0.0, lintel_y, 0.0), Vector3(lintel_w, lintel_h, thick + 0.08), I.DARK)
	var merlons: int = 2 + int(seed % 3)
	var merlon_w: float = rng.randf_range(0.32, 0.44)
	var merlon_h: float = rng.randf_range(0.34, 0.5)
	var span: float = lintel_w - merlon_w
	for n: int in merlons:
		var t: float = 0.0 if merlons == 1 else float(n) / float(merlons - 1)
		var x: float = -lintel_w * 0.5 + merlon_w * 0.5 + span * t
		_box(pen, Vector3(x, pier_h + lintel_h + merlon_h * 0.5, 0.0), Vector3(merlon_w, merlon_h, thick * 0.7), I.TRIM)
	var step_h: float = 0.14
	_box(pen, Vector3(0.0, step_h * 0.5, 0.0), Vector3(opening, step_h, thick * 0.85), I.TRIM)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Gate"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, pier_h + lintel_h + 0.02, 0.0)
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
