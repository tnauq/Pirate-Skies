extends RefCounted
## A battered castle wall with a walkway and merlons.

const PALETTE: Material = preload("res://game/look/mesosphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var half_len: float = rng.randf_range(2.2, 3.4)
	var thick: float = rng.randf_range(0.48, 0.68)
	var height: float = rng.randf_range(2.4, 3.2)
	var merlons: int = 3 + int(seed % 3)
	var foot := PackedVector3Array([
		Vector3(-half_len, 0.0, -thick * 0.7), Vector3(half_len, 0.0, -thick * 0.7),
		Vector3(half_len, 0.0, thick * 0.7), Vector3(-half_len, 0.0, thick * 0.7),
	])
	var walk := PackedVector3Array([
		Vector3(-half_len, height, -thick * 0.42), Vector3(half_len, height, -thick * 0.42),
		Vector3(half_len, height, thick * 0.42), Vector3(-half_len, height, thick * 0.42),
	])
	var under := foot.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(foot, walk, I.BASE)
	pen.face(walk, I.TRIM)
	_box(pen, Vector3(0.0, height + 0.06, -thick * 0.15), Vector3(half_len * 2.0, 0.12, thick * 0.55), I.DARK)
	var merlon_w: float = rng.randf_range(0.38, 0.52)
	var merlon_h: float = rng.randf_range(0.38, 0.55)
	var span: float = half_len * 2.0 - merlon_w
	for n: int in merlons:
		var t: float = 0.0 if merlons == 1 else float(n) / float(merlons - 1)
		var x: float = -half_len + merlon_w * 0.5 + span * t
		_box(pen, Vector3(x, height + 0.12 + merlon_h * 0.5, 0.0), Vector3(merlon_w, merlon_h, thick * 0.42), I.TRIM)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "CastleWall"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, height + 0.14, 0.0)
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
