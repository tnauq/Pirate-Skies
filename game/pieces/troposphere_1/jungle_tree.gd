extends RefCounted
## A short jungle tree. Seed changes height, lean and canopy size.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var sides: int = 6
	var trunk_h: float = rng.randf_range(1.8, 2.8)
	var base_r: float = rng.randf_range(0.22, 0.34)
	var top_r: float = base_r * rng.randf_range(0.55, 0.75)
	var lean: float = rng.randf_range(-0.18, 0.18)
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var wobble: float = rng.randf_range(0.88, 1.12)
		bottom.append(Vector3(cos(t) * base_r * wobble, 0.0, sin(t) * base_r * wobble))
		top.append(Vector3(cos(t) * top_r * wobble + lean, trunk_h, sin(t) * top_r * wobble))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(bottom, top, I.BASE)
	pen.face(top, I.DARK)
	var cap_r: float = rng.randf_range(1.05, 1.55)
	var cap_h: float = rng.randf_range(0.55, 0.95)
	var cap_at := Vector3(lean, trunk_h + cap_h * 0.15, 0.0)
	_canopy(pen, cap_at, cap_r, cap_h, rng)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "JungleTree"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(lean * 0.5, trunk_h * 0.62, 0.0)
	body.add_child(hook)
	return body


func _canopy(pen: LowPoly, at: Vector3, radius: float, height: float, rng: RandomNumberGenerator) -> void:
	var sides: int = 6
	var bottom := PackedVector3Array()
	var mid := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var r: float = radius * rng.randf_range(0.82, 1.08)
		var rim := Vector3(cos(t) * r, 0.0, sin(t) * r)
		bottom.append(at + rim * 0.35 + Vector3(0.0, -height * 0.25, 0.0))
		mid.append(at + rim)
		top.append(at + rim * 0.28 + Vector3(0.0, height, 0.0))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, I.TRIM)
	pen.band(bottom, mid, I.TRIM)
	pen.band(mid, top, I.GLOW)
	pen.face(top, I.LIGHT)
