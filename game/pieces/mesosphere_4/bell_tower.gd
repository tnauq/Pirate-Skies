extends RefCounted
## A bell tower with an open belfry and a hanging bell. Seed changes height and bell size.

const PALETTE: Material = preload("res://game/look/mesosphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var height: float = rng.randf_range(3.2, 4.4)
	var width: float = rng.randf_range(1.0, 1.4)
	# Base tower
	_box(pen, Vector3(0.0, height * 0.4, 0.0), Vector3(width, height * 0.8, width), I.BASE)
	# Belfry walls (open front)
	var belfry_h: float = height * 0.25
	var by: float = height * 0.8
	_box(pen, Vector3(0.0, by + belfry_h * 0.5, -width * 0.4), Vector3(width, belfry_h, 0.15), I.TRIM)
	_box(pen, Vector3(-width * 0.4, by + belfry_h * 0.5, 0.0), Vector3(0.15, belfry_h, width), I.TRIM)
	_box(pen, Vector3(width * 0.4, by + belfry_h * 0.5, 0.0), Vector3(0.15, belfry_h, width), I.TRIM)
	# Roof
	_box(pen, Vector3(0.0, height + 0.2, 0.0), Vector3(width + 0.3, 0.25, width + 0.3), I.DARK)
	# Bell
	var bell_r: float = rng.randf_range(0.22, 0.35)
	var bell_y: float = by + belfry_h * 0.4
	_box(pen, Vector3(0.0, bell_y, 0.0), Vector3(bell_r * 1.6, bell_r * 1.4, bell_r * 1.6), I.GLOW)
	# Clapper
	_box(pen, Vector3(0.0, bell_y - bell_r * 0.6, 0.0), Vector3(0.08, 0.3, 0.08), I.DARK)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "BellTower"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, height + 0.4, 0.0)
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
