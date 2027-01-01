extends RefCounted
## A jungle altar: tapered base, offering slab and a shallow bowl.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var foot: float = rng.randf_range(0.85, 1.15)
	var high: float = rng.randf_range(0.75, 1.05)
	var top_r: float = foot * rng.randf_range(0.62, 0.75)
	_taper(pen, Vector3.ZERO, foot, top_r, high, 6, I.BASE)
	_taper(pen, Vector3(0.0, high, 0.0), top_r * 1.35, top_r * 1.28, 0.12, 6, I.TRIM)
	var step_h: float = rng.randf_range(0.16, 0.24)
	pen.face(PackedVector3Array([
		Vector3(-0.35, step_h, foot * 0.7), Vector3(-0.35, step_h, foot * 1.05),
		Vector3(0.35, step_h, foot * 1.05), Vector3(0.35, step_h, foot * 0.7),
	]), I.DARK)
	pen.face(PackedVector3Array([
		Vector3(-0.35, 0.0, foot * 1.05), Vector3(0.35, 0.0, foot * 1.05),
		Vector3(0.35, step_h, foot * 1.05), Vector3(-0.35, step_h, foot * 1.05),
	]), I.DARK)
	_bowl(pen, Vector3(0.0, high + 0.14, 0.0), rng.randf_range(0.22, 0.32))
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Altar"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, high + 0.16, 0.0)
	body.add_child(hook)
	return body


func _taper(pen: LowPoly, at: Vector3, r0: float, r1: float, height: float, sides: int, ink: LowPoly.Ink) -> void:
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		bottom.append(at + Vector3(cos(t) * r0, 0.0, sin(t) * r0))
		top.append(at + Vector3(cos(t) * r1, height, sin(t) * r1))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(bottom, top, ink)
	pen.face(top, ink)


func _bowl(pen: LowPoly, at: Vector3, radius: float) -> void:
	var rim := PackedVector3Array()
	var well := PackedVector3Array()
	for i: int in 6:
		var t: float = TAU * float(i) / 6.0
		rim.append(at + Vector3(cos(t) * radius, 0.08, sin(t) * radius))
		well.append(at + Vector3(cos(t) * radius * 0.45, 0.0, sin(t) * radius * 0.45))
	pen.face(well, I.GLOW)
	pen.band(well, rim, I.TRIM)
	pen.face(rim, I.LIGHT)
