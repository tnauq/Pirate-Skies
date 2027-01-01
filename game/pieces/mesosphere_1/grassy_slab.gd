extends RefCounted
## A flat grassy island top. Seed changes size and the edge wobble.

const PALETTE: Material = preload("res://game/look/mesosphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var sides: int = 6 + int(seed % 3)
	var radius: float = rng.randf_range(2.1, 3.2)
	var thick: float = rng.randf_range(0.32, 0.62)
	var lift: float = rng.randf_range(0.04, 0.18)
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var r: float = radius * rng.randf_range(0.82, 1.08)
		var p := Vector3(cos(t) * r, 0.0, sin(t) * r)
		bottom.append(p + Vector3(0.0, -thick, 0.0))
		top.append(p + Vector3(0.0, lift * rng.randf_range(0.4, 1.0), 0.0))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(bottom, top, I.BASE)
	pen.face(top, I.GLOW)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "GrassySlab"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, lift + 0.02, 0.0)
	body.add_child(hook)
	return body
