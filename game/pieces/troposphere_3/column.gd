extends RefCounted
## A standing 8-sided column plus a snapped drum lying beside it.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var tall: float = rng.randf_range(2.4, 3.3)
	var radius: float = rng.randf_range(0.22, 0.32)
	_plinth(pen, Vector3(-0.7, 0.0, 0.0), radius * 1.7, 0.18, I.DARK)
	_shaft(pen, Vector3(-0.7, 0.18, 0.0), radius, tall - 0.38, 8, I.BASE)
	_plinth(pen, Vector3(-0.7, tall - 0.2, 0.0), radius * 1.45, 0.2, I.TRIM)
	var stump_h: float = rng.randf_range(0.45, 0.8)
	_shaft(pen, Vector3(0.75, 0.0, 0.1), radius * 0.95, stump_h, 6, I.DARK)
	_jagged(pen, Vector3(0.75, stump_h, 0.1), radius * 0.95, rng)
	_shaft_along_z(pen, Vector3(1.15, radius * 0.7, 0.95), radius * 0.9, rng.randf_range(0.7, 1.1), 6, I.BASE)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Column"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(-0.7, tall + 0.02, 0.0)
	body.add_child(hook)
	return body


func _plinth(pen: LowPoly, at: Vector3, radius: float, height: float, ink: LowPoly.Ink) -> void:
	_shaft(pen, at, radius, height, 4, ink)


func _shaft(pen: LowPoly, at: Vector3, radius: float, height: float, sides: int, ink: LowPoly.Ink) -> void:
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var rim := Vector3(cos(t) * radius, 0.0, sin(t) * radius)
		bottom.append(at + rim)
		top.append(at + rim + Vector3(0.0, height, 0.0))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, ink)
	pen.band(bottom, top, ink)
	pen.face(top, ink)


func _shaft_along_z(pen: LowPoly, at: Vector3, radius: float, length: float, sides: int, ink: LowPoly.Ink) -> void:
	var start := PackedVector3Array()
	var finish := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var rim := Vector3(cos(t) * radius, sin(t) * radius, 0.0)
		start.append(at + rim + Vector3(0.0, 0.0, -length * 0.5))
		finish.append(at + rim + Vector3(0.0, 0.0, length * 0.5))
	var cap := finish.duplicate()
	var back := start.duplicate()
	back.reverse()
	pen.face(back, I.DARK)
	pen.band(start, finish, ink)
	pen.face(cap, I.DARK)


func _jagged(pen: LowPoly, at: Vector3, radius: float, rng: RandomNumberGenerator) -> void:
	var pts := PackedVector3Array()
	for i: int in 6:
		var t: float = TAU * float(i) / 6.0
		var r: float = radius * rng.randf_range(0.55, 1.05)
		pts.append(at + Vector3(cos(t) * r, rng.randf_range(0.0, 0.16), sin(t) * r))
	pen.face(pts, I.TRIM)
