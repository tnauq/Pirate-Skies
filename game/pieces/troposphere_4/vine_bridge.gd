extends RefCounted
## A short vine bridge between two posts.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var span: float = rng.randf_range(2.4, 3.4)
	var post_h: float = rng.randf_range(1.1, 1.6)
	var thick: float = rng.randf_range(0.12, 0.18)
	_box(pen, Vector3(-span * 0.5, post_h * 0.5, 0.0), Vector3(thick, post_h, thick), I.DARK)
	_box(pen, Vector3(span * 0.5, post_h * 0.5, 0.0), Vector3(thick, post_h, thick), I.DARK)
	var deck_y: float = post_h * rng.randf_range(0.42, 0.58)
	_box(pen, Vector3(0.0, deck_y, 0.0), Vector3(span - thick, 0.08, 0.55), I.BASE)
	var vines: int = 2 + int(seed % 2)
	for n: int in vines:
		var z: float = -0.22 + 0.44 * float(n) / float(maxi(vines - 1, 1))
		_box(pen, Vector3(0.0, deck_y + 0.22, z), Vector3(span - thick * 0.4, 0.05, 0.05), I.TRIM)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "VineBridge"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(span * 0.5, post_h + 0.02, 0.0)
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
