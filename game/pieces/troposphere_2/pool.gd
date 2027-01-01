extends RefCounted
## A stone-rimmed jungle pool. Seed changes width and water height.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var sides: int = 7 + int(seed % 2)
	var radius: float = rng.randf_range(1.15, 1.7)
	var wall: float = rng.randf_range(0.18, 0.32)
	var water: float = rng.randf_range(0.06, 0.14)
	var inner := PackedVector3Array()
	var outer_bottom := PackedVector3Array()
	var outer_top := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var r: float = radius * rng.randf_range(0.88, 1.1)
		inner.append(Vector3(cos(t) * r * 0.72, water, sin(t) * r * 0.72))
		outer_bottom.append(Vector3(cos(t) * r, 0.0, sin(t) * r))
		outer_top.append(Vector3(cos(t) * r, wall, sin(t) * r))
	var water_face := inner.duplicate()
	pen.face(water_face, I.GLOW)
	var under := outer_bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(outer_bottom, outer_top, I.BASE)
	pen.band(inner, outer_top, I.TRIM)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Pool"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = outer_top[0] + Vector3(0.0, 0.02, 0.0)
	body.add_child(hook)
	return body
