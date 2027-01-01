extends RefCounted
## A knotted root with three arms. Seed changes spread and thickness.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var knot_r: float = rng.randf_range(0.38, 0.55)
	_knob(pen, Vector3.ZERO, knot_r, rng, I.DARK)
	var arms: int = 3
	for n: int in arms:
		var yaw: float = TAU * float(n) / float(arms) + rng.randf_range(-0.18, 0.18)
		var reach: float = rng.randf_range(1.5, 2.3)
		var thick: float = rng.randf_range(0.16, 0.26)
		var lift: float = rng.randf_range(0.08, 0.28)
		var tip := Vector3(cos(yaw) * reach, lift, sin(yaw) * reach)
		_arm(pen, Vector3.ZERO, tip, thick, rng)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "GiantRoot"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, knot_r + 0.04, 0.0)
	body.add_child(hook)
	return body


func _knob(pen: LowPoly, at: Vector3, radius: float, rng: RandomNumberGenerator, ink: LowPoly.Ink) -> void:
	var sides: int = 6
	var bottom := PackedVector3Array()
	var mid := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var r: float = radius * rng.randf_range(0.86, 1.12)
		var rim := Vector3(cos(t) * r, 0.0, sin(t) * r)
		bottom.append(at + rim * 0.4 + Vector3(0.0, -radius * 0.35, 0.0))
		mid.append(at + rim)
		top.append(at + rim * 0.35 + Vector3(0.0, radius * 0.7, 0.0))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, ink)
	pen.band(bottom, mid, I.BASE)
	pen.band(mid, top, ink)
	pen.face(top, I.BASE)


func _arm(pen: LowPoly, from: Vector3, to: Vector3, radius: float, rng: RandomNumberGenerator) -> void:
	var sides: int = 5
	var start := PackedVector3Array()
	var finish := PackedVector3Array()
	var along: Vector3 = to - from
	var normal := Vector3.UP.cross(along)
	if normal.length_squared() < 0.001:
		normal = Vector3.RIGHT
	normal = normal.normalized()
	var binormal: Vector3 = along.normalized().cross(normal).normalized()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var offset: Vector3 = (normal * cos(t) + binormal * sin(t)) * radius
		start.append(from + offset * rng.randf_range(0.9, 1.08))
		finish.append(to + offset * 0.45)
	var cap := finish.duplicate()
	pen.band(start, finish, I.BASE)
	pen.face(cap, I.DARK)
