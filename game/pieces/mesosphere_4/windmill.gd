extends RefCounted
## A windmill with a tower and four blades. Seed changes height and blade pitch.

const PALETTE: Material = preload("res://game/look/mesosphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var height: float = rng.randf_range(2.4, 3.6)
	var width: float = rng.randf_range(0.9, 1.3)
	# Tower
	_box(pen, Vector3(0.0, height * 0.5, 0.0), Vector3(width, height, width), I.BASE)
	# Cap
	_box(pen, Vector3(0.0, height + 0.15, 0.0), Vector3(width + 0.2, 0.3, width + 0.2), I.TRIM)
	# Hub
	_box(pen, Vector3(0.0, height * 0.65, width * 0.5 + 0.1), Vector3(0.3, 0.3, 0.2), I.DARK)
	# Blades (four, slightly offset by seed)
	var blade_len: float = rng.randf_range(1.4, 2.0)
	var pitch: float = rng.randf_range(-0.2, 0.2)
	for i: int in 4:
		var ang: float = TAU * float(i) / 4.0 + pitch
		var dir := Vector3(cos(ang), sin(ang), 0.0)
		var mid := Vector3(0.0, height * 0.65, width * 0.5 + 0.25) + dir * (blade_len * 0.5)
		_box(pen, mid, Vector3(0.12, blade_len, 0.06), I.LIGHT)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Windmill"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, height + 0.35, 0.0)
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
