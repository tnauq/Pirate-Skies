extends RefCounted
## A rock lip with a segmented water sheet and a plunge basin.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var half_w: float = rng.randf_range(1.0, 1.45)
	var deep: float = rng.randf_range(0.85, 1.2)
	var drop: float = rng.randf_range(1.7, 2.4)
	var lip: float = rng.randf_range(0.2, 0.32)
	_box(pen, Vector3(0.0, lip * 0.5, -deep * 0.5), Vector3(half_w * 2.0, lip, deep), I.BASE)
	_box(pen, Vector3(0.0, -drop * 0.35, 0.22), Vector3(half_w * 2.0, drop * 0.7, 0.45), I.DARK)
	pen.face(PackedVector3Array([
		Vector3(-half_w * 0.55, lip + 0.02, -deep * 0.7),
		Vector3(-half_w * 0.55, lip + 0.02, 0.05),
		Vector3(half_w * 0.55, lip + 0.02, 0.05),
		Vector3(half_w * 0.55, lip + 0.02, -deep * 0.7),
	]), I.GLOW)
	var inset: float = rng.randf_range(0.22, 0.38)
	var mid_y: float = -drop * 0.45
	pen.face(PackedVector3Array([
		Vector3(-half_w + inset, lip, 0.08),
		Vector3(-half_w + inset + 0.04, mid_y, 0.22),
		Vector3(half_w - inset - 0.04, mid_y, 0.22),
		Vector3(half_w - inset, lip, 0.08),
	]), I.GLOW)
	pen.face(PackedVector3Array([
		Vector3(-half_w + inset + 0.04, mid_y, 0.22),
		Vector3(-half_w + inset + 0.08, -drop + 0.12, 0.42),
		Vector3(half_w - inset - 0.08, -drop + 0.12, 0.42),
		Vector3(half_w - inset - 0.04, mid_y, 0.22),
	]), I.LIGHT)
	_box(pen, Vector3(0.0, -drop + 0.06, 0.7), Vector3(half_w * 2.1, 0.12, 0.9), I.DARK)
	pen.face(PackedVector3Array([
		Vector3(-half_w * 0.85, -drop + 0.13, 0.4),
		Vector3(-half_w * 0.85, -drop + 0.13, 1.05),
		Vector3(half_w * 0.85, -drop + 0.13, 1.05),
		Vector3(half_w * 0.85, -drop + 0.13, 0.4),
	]), I.GLOW)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Waterfall"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, lip + 0.03, -deep * 0.25)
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
