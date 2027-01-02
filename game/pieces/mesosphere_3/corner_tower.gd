extends RefCounted
## A corner tower with a wider foot and merlons. Seed changes sides and height.

const PALETTE: Material = preload("res://game/look/mesosphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var sides: int = 6 + int(seed % 3)
	var radius: float = rng.randf_range(0.85, 1.15)
	var height: float = rng.randf_range(3.2, 4.4)
	var foot: float = rng.randf_range(0.28, 0.42)
	var base_r: float = radius * rng.randf_range(1.12, 1.28)
	_prism(pen, base_r, 0.0, foot, sides, I.DARK)
	_prism(pen, radius, foot, height, sides, I.BASE)
	var cap_y: float = height + 0.14
	_prism(pen, radius * 1.08, height, cap_y, sides, I.TRIM)
	var merlon_h: float = rng.randf_range(0.32, 0.48)
	var merlon_w: float = rng.randf_range(0.28, 0.4)
	var step: int = 2
	for i: int in range(0, sides, step):
		var t: float = TAU * float(i) / float(sides)
		var at := Vector3(cos(t) * radius * 0.92, cap_y + merlon_h * 0.5, sin(t) * radius * 0.92)
		_box(pen, at, Vector3(merlon_w, merlon_h, merlon_w), I.TRIM)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "CornerTower"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, cap_y + 0.02, 0.0)
	body.add_child(hook)
	return body


func _prism(pen: LowPoly, radius: float, y0: float, y1: float, sides: int, ink: LowPoly.Ink) -> void:
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var p := Vector3(cos(t) * radius, 0.0, sin(t) * radius)
		bottom.append(p + Vector3(0.0, y0, 0.0))
		top.append(p + Vector3(0.0, y1, 0.0))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, ink)
	pen.band(bottom, top, ink)
	pen.face(top, ink)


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
