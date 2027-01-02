extends RefCounted
## A three-legged stand that holds a crucible. Seed changes height and spread.

const PALETTE: Material = preload("res://game/look/surface.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var height: float = rng.randf_range(1.4, 2.2)
	var spread: float = rng.randf_range(0.9, 1.3)
	var ring_r: float = rng.randf_range(0.45, 0.65)
	var thick: float = 0.08
	# Three legs
	for i: int in 3:
		var a: float = TAU * float(i) / 3.0
		var foot := Vector3(cos(a) * spread, 0.0, sin(a) * spread)
		var top_leg := Vector3(cos(a) * ring_r * 0.7, height, sin(a) * ring_r * 0.7)
		_leg(pen, foot, top_leg, thick)
	# Ring on top
	var ring_bottom := PackedVector3Array()
	var ring_top := PackedVector3Array()
	var n: int = 8
	for i: int in n:
		var a: float = TAU * float(i) / float(n)
		var p := Vector3(cos(a) * ring_r, height, sin(a) * ring_r)
		ring_bottom.append(p + Vector3(0.0, -0.06, 0.0))
		ring_top.append(p + Vector3(0.0, 0.06, 0.0))
	pen.band(ring_bottom, ring_top, I.LIGHT)
	var under := ring_bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.face(ring_top, I.GLOW)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "CrucibleStand"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, height + 0.08, 0.0)
	body.add_child(hook)
	return body


func _leg(pen: LowPoly, foot: Vector3, top: Vector3, size: float) -> void:
	var dir := (top - foot).normalized()
	var side := dir.cross(Vector3.UP).normalized() * size
	if side.length() < 0.01:
		side = Vector3.RIGHT * size
	var other := dir.cross(side).normalized() * size
	var corners_b: Array[Vector3] = [
		foot + side + other,
		foot + side - other,
		foot - side - other,
		foot - side + other,
	]
	var corners_t: Array[Vector3] = [
		top + side + other,
		top + side - other,
		top - side - other,
		top - side + other,
	]
	for i: int in 4:
		var j: int = (i + 1) % 4
		pen.face(PackedVector3Array([
			corners_b[i],
			corners_b[j],
			corners_t[j],
			corners_t[i],
		]), I.BASE if i % 2 == 0 else I.TRIM)
	pen.face(PackedVector3Array(corners_b), I.DARK)
	pen.face(PackedVector3Array(corners_t), I.LIGHT)
