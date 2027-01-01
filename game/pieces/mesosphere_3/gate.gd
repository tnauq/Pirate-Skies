extends RefCounted
## A castle gate with two piers and an arched opening.

const PALETTE: Material = preload("res://game/look/mesosphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var opening: float = rng.randf_range(1.25, 1.75)
	var pier_w: float = rng.randf_range(0.5, 0.72)
	var thick: float = rng.randf_range(0.48, 0.68)
	var pier_h: float = rng.randf_range(2.1, 2.7)
	var half: float = opening * 0.5 + pier_w * 0.5
	_box(pen, Vector3(-half, pier_h * 0.5, 0.0), Vector3(pier_w, pier_h, thick), I.BASE)
	_box(pen, Vector3(half, pier_h * 0.5, 0.0), Vector3(pier_w, pier_h, thick), I.BASE)
	var segs: int = 5
	var radius: float = opening * 0.5
	var arch_z: float = thick * 0.5
	for z_sign: float in [-1.0, 1.0]:
		var z: float = z_sign * arch_z
		for i: int in segs:
			var t0: float = PI * float(i) / float(segs)
			var t1: float = PI * float(i + 1) / float(segs)
			var inner0 := Vector3(cos(t0) * radius, pier_h - radius + sin(t0) * radius, z)
			var inner1 := Vector3(cos(t1) * radius, pier_h - radius + sin(t1) * radius, z)
			var outer0 := Vector3(cos(t0) * (radius + 0.22), pier_h - radius + sin(t0) * (radius + 0.22), z)
			var outer1 := Vector3(cos(t1) * (radius + 0.22), pier_h - radius + sin(t1) * (radius + 0.22), z)
			if z_sign < 0.0:
				pen.face(PackedVector3Array([inner0, outer0, outer1, inner1]), I.DARK)
			else:
				pen.face(PackedVector3Array([inner0, inner1, outer1, outer0]), I.DARK)
	var crown_y: float = pier_h + 0.22
	_box(pen, Vector3(0.0, crown_y, 0.0), Vector3(opening + pier_w * 2.0, 0.28, thick + 0.06), I.TRIM)
	var merlons: int = 2 + int(seed % 3)
	var merlon_w: float = rng.randf_range(0.3, 0.42)
	var merlon_h: float = rng.randf_range(0.32, 0.46)
	var lintel_w: float = opening + pier_w * 2.0
	var span: float = lintel_w - merlon_w
	for n: int in merlons:
		var t: float = 0.0 if merlons == 1 else float(n) / float(merlons - 1)
		var x: float = -lintel_w * 0.5 + merlon_w * 0.5 + span * t
		_box(pen, Vector3(x, crown_y + 0.14 + merlon_h * 0.5, 0.0), Vector3(merlon_w, merlon_h, thick * 0.62), I.TRIM)
	_box(pen, Vector3(0.0, 0.07, 0.0), Vector3(opening, 0.14, thick * 0.8), I.DARK)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Gate"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, crown_y + 0.16, 0.0)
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
