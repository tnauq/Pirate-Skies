extends RefCounted
## A basalt flue with a hooded cap. Seed changes height, girth and hood.

const PALETTE: Material = preload("res://game/look/surface.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var sides: int = 6
	var radius: float = 0.38 + float(seed) * 0.05
	var tall: float = 1.8 + float(seed) * 0.22
	var hood_r: float = radius + 0.22 + float(seed) * 0.03
	var hood_h: float = 0.34 + float(seed) * 0.04
	var lean: float = rng.randf_range(-0.06, 0.06)
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var wobble: float = rng.randf_range(0.94, 1.06)
		var x: float = cos(t) * radius * wobble
		var z: float = sin(t) * radius * wobble
		bottom.append(Vector3(x, 0.0, z))
		top.append(Vector3(x + lean, tall, z))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(bottom, top, I.BASE)
	pen.face(top, I.DARK)
	var brim := PackedVector3Array()
	var peak := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var x: float = cos(t) * hood_r
		var z: float = sin(t) * hood_r
		brim.append(Vector3(x + lean, tall + 0.06, z))
		peak.append(Vector3(x * 0.18 + lean, tall + hood_h, z * 0.18))
	pen.band(top, brim, I.TRIM)
	pen.band(brim, peak, I.LIGHT)
	pen.face(peak, I.GLOW)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "CoveredFlue"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(lean, tall + hood_h + 0.02, 0.0)
	body.add_child(hook)
	return body
