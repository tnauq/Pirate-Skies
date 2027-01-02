extends RefCounted
## A station hatch on a square collar. Seed changes span and lip.

const PALETTE: Material = preload("res://game/look/space.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var half: float = 0.72 + float(seed) * 0.08
	var thick: float = 0.16 + float(seed) * 0.02
	var lip: float = 0.18 + float(seed) * 0.02
	var door: float = half * 0.72
	var lean: float = rng.randf_range(-0.03, 0.03)
	_box(pen, Vector3(0.0, half + lip * 0.5, lean), Vector3(half * 2.0 + lip * 2.0, lip, thick + 0.06), I.DARK)
	_box(pen, Vector3(0.0, -half - lip * 0.5, lean), Vector3(half * 2.0 + lip * 2.0, lip, thick + 0.06), I.DARK)
	_box(pen, Vector3(-half - lip * 0.5, 0.0, lean), Vector3(lip, half * 2.0, thick + 0.06), I.DARK)
	_box(pen, Vector3(half + lip * 0.5, 0.0, lean), Vector3(lip, half * 2.0, thick + 0.06), I.DARK)
	_box(pen, Vector3(0.0, 0.0, lean + thick * 0.15), Vector3(door * 2.0, door * 2.0, thick * 0.55), I.BASE)
	var pane: float = door * 0.42
	_box(pen, Vector3(0.0, 0.08, lean + thick * 0.42), Vector3(pane * 2.0, pane * 1.4, 0.04), I.GLOW)
	_box(pen, Vector3(door * 0.72, -door * 0.15, lean + thick * 0.48), Vector3(0.16, 0.08, 0.10), I.TRIM)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Hatch"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, half + lip + 0.02, lean)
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
