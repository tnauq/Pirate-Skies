extends RefCounted
## An open station corridor. Seed changes length, height and rib count.

const PALETTE: Material = preload("res://game/look/space.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var half_len: float = 1.35 + float(seed) * 0.18
	var half_w: float = 0.62 + float(seed) * 0.05
	var tall: float = 1.35 + float(seed) * 0.12
	var thick: float = 0.10 + float(seed) * 0.012
	var lean: float = rng.randf_range(-0.03, 0.03)
	_box(pen, Vector3(lean, thick * 0.5, 0.0), Vector3(half_w * 2.0, thick, half_len * 2.0), I.BASE)
	_box(pen, Vector3(-half_w + thick * 0.5 + lean, tall * 0.5, 0.0), Vector3(thick, tall, half_len * 2.0), I.DARK)
	_box(pen, Vector3(half_w - thick * 0.5 + lean, tall * 0.5, 0.0), Vector3(thick, tall, half_len * 2.0), I.DARK)
	_box(pen, Vector3(lean, tall - thick * 0.5, 0.0), Vector3(half_w * 2.0, thick, half_len * 2.0), I.BASE)
	var ribs: int = 2 + seed
	var rib_w: float = 0.10
	var span: float = half_len * 2.0 - rib_w
	for n: int in ribs:
		var t: float = 0.0 if ribs == 1 else float(n) / float(ribs - 1)
		var z: float = -half_len + rib_w * 0.5 + span * t
		_box(pen, Vector3(lean, tall * 0.5, z), Vector3(half_w * 2.0 + 0.04, tall + 0.04, rib_w), I.TRIM)
	var strip_h: float = 0.06
	_box(pen, Vector3(lean, tall * 0.55, 0.0), Vector3(0.08, strip_h, half_len * 1.6), I.GLOW)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "StationCorridor"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(lean, thick + 0.02, 0.0)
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
