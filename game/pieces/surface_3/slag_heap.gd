extends RefCounted
## A heap of cooled slag. Seed changes the mound shape and height.

const PALETTE: Material = preload("res://game/look/surface.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var sides: int = 7 + int(seed % 2)
	var radius: float = rng.randf_range(1.6, 2.4)
	var height: float = rng.randf_range(0.9, 1.6)
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var r: float = radius * rng.randf_range(0.75, 1.15)
		var h: float = height * rng.randf_range(0.6, 1.0)
		var p := Vector3(cos(t) * r, 0.0, sin(t) * r)
		bottom.append(p)
		top.append(p * 0.35 + Vector3(0.0, h, 0.0))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(bottom, top, I.BASE)
	pen.face(top, I.TRIM)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "SlagHeap"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, height * 0.4, 0.0)
	body.add_child(hook)
	return body
