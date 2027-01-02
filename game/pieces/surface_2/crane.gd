extends RefCounted
## A foundry crane with base, mast and jib. Seed changes jib angle and length.

const PALETTE: Material = preload("res://game/look/surface.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var base_w: float = rng.randf_range(1.2, 1.8)
	var mast_h: float = rng.randf_range(2.4, 3.4)
	var jib_len: float = rng.randf_range(2.0, 3.2)
	var jib_angle: float = rng.randf_range(-25.0, 15.0)
	# Base platform
	var half: float = base_w * 0.5
	pen.face([
		Vector3(-half, 0.0, -half), Vector3(half, 0.0, -half),
		Vector3(half, 0.0, half), Vector3(-half, 0.0, half)
	], I.DARK)
	pen.face([
		Vector3(-half, 0.18, half), Vector3(half, 0.18, half),
		Vector3(half, 0.18, -half), Vector3(-half, 0.18, -half)
	], I.BASE)
	# Mast
	_box(pen, Vector3(0.0, mast_h * 0.5, 0.0), Vector3(0.28, mast_h, 0.28), I.BASE)
	# Jib
	var jib_dir := Vector3(cos(deg_to_rad(jib_angle)), sin(deg_to_rad(jib_angle)), 0.0).normalized()
	var jib_start := Vector3(0.0, mast_h, 0.0)
	var jib_end := jib_start + jib_dir * jib_len
	_cylinder_along(pen, jib_start, jib_end, 0.12, I.TRIM)
	# Counterweight
	_box(pen, Vector3(-0.6, mast_h * 0.3, 0.0), Vector3(0.4, 0.35, 0.35), I.DARK)
	# Hook cable drop
	var drop_len: float = rng.randf_range(0.8, 1.4)
	_box(pen, jib_end + Vector3(0.0, -drop_len * 0.5, 0.0), Vector3(0.06, drop_len, 0.06), I.LIGHT)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Crane"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = jib_end + Vector3(0.0, -drop_len, 0.0)
	body.add_child(hook)
	return body


func _box(pen: LowPoly, at: Vector3, size: Vector3, ink: LowPoly.Ink) -> void:
	var hx: float = size.x * 0.5
	var hy: float = size.y * 0.5
	var hz: float = size.z * 0.5
	var corners: Array[Vector3] = [
		at + Vector3(-hx, -hy, -hz), at + Vector3(hx, -hy, -hz),
		at + Vector3(hx, -hy, hz), at + Vector3(-hx, -hy, hz),
		at + Vector3(-hx, hy, -hz), at + Vector3(hx, hy, -hz),
		at + Vector3(hx, hy, hz), at + Vector3(-hx, hy, hz),
	]
	# Bottom, top, four sides
	pen.face([corners[0], corners[3], corners[2], corners[1]], ink)
	pen.face([corners[4], corners[5], corners[6], corners[7]], ink)
	pen.face([corners[0], corners[1], corners[5], corners[4]], ink)
	pen.face([corners[1], corners[2], corners[6], corners[5]], ink)
	pen.face([corners[2], corners[3], corners[7], corners[6]], ink)
	pen.face([corners[3], corners[0], corners[4], corners[7]], ink)


func _cylinder_along(pen: LowPoly, a: Vector3, b: Vector3, radius: float, ink: LowPoly.Ink) -> void:
	var axis := (b - a).normalized()
	var up := Vector3.UP if abs(axis.dot(Vector3.UP)) < 0.9 else Vector3.RIGHT
	var side := axis.cross(up).normalized()
	var other := axis.cross(side).normalized()
	var sides: int = 6
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var offset := side * cos(t) * radius + other * sin(t) * radius
		bottom.append(a + offset)
		top.append(b + offset)
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, ink)
	pen.band(bottom, top, ink)
	pen.face(top, ink)
