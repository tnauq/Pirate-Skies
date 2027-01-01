extends RefCounted
## A crenellated castle wall. Seed changes length, height and merlon count.

const PALETTE: Material = preload("res://game/look/mesosphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var half_len: float = rng.randf_range(2.2, 3.4)
	var thick: float = rng.randf_range(0.42, 0.62)
	var height: float = rng.randf_range(2.4, 3.2)
	var merlons: int = 3 + int(seed % 3)
	_box(pen, Vector3(0.0, height * 0.5, 0.0), Vector3(half_len * 2.0, height, thick), I.BASE)
	var cap_h: float = 0.16
	_box(pen, Vector3(0.0, height + cap_h * 0.5, 0.0), Vector3(half_len * 2.0 + 0.08, cap_h, thick + 0.12), I.DARK)
	var merlon_w: float = rng.randf_range(0.38, 0.52)
	var merlon_h: float = rng.randf_range(0.38, 0.55)
	var span: float = half_len * 2.0 - merlon_w
	for n: int in merlons:
		var t: float = 0.0 if merlons == 1 else float(n) / float(merlons - 1)
		var x: float = -half_len + merlon_w * 0.5 + span * t
		_box(pen, Vector3(x, height + cap_h + merlon_h * 0.5, 0.0), Vector3(merlon_w, merlon_h, thick * 0.72), I.TRIM)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "CastleWall"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, height + cap_h + 0.02, 0.0)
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
