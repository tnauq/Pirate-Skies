extends RefCounted
## A stone-rimmed jungle pool with a raised lip and inset water.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var sides: int = 8
	var radius: float = rng.randf_range(1.2, 1.7)
	var wall: float = rng.randf_range(0.22, 0.34)
	var water: float = rng.randf_range(0.08, 0.14)
	var inner := PackedVector3Array()
	var outer_bottom := PackedVector3Array()
	var outer_top := PackedVector3Array()
	var inner_bottom := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var r: float = radius * rng.randf_range(0.86, 1.12)
		var ir: float = r * 0.68
		inner.append(Vector3(cos(t) * ir, water, sin(t) * ir))
		inner_bottom.append(Vector3(cos(t) * ir, 0.04, sin(t) * ir))
		outer_bottom.append(Vector3(cos(t) * r, 0.0, sin(t) * r))
		outer_top.append(Vector3(cos(t) * r * 0.98, wall, sin(t) * r * 0.98))
	pen.face(inner, I.GLOW)
	var under := outer_bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(outer_bottom, outer_top, I.BASE)
	pen.band(inner, outer_top, I.TRIM)
	pen.band(inner_bottom, inner, I.DARK)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Pool"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = outer_top[0] + Vector3(0.0, 0.02, 0.0)
	body.add_child(hook)
	return body
