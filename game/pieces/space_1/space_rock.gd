extends RefCounted
## An irregular space rock. Seed changes size, facets and lean.

const PALETTE: Material = preload("res://game/look/space.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var sides: int = 7 + int(seed % 4)
	var radius: float = 1.4 + float(seed) * 0.15 + rng.randf_range(-0.1, 0.1)
	var height: float = radius * rng.randf_range(0.7, 1.3)
	var lean: float = rng.randf_range(-0.25, 0.25)
	var bottom := PackedVector3Array()
	var mid := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var wobble: float = rng.randf_range(0.75, 1.15)
		var x: float = cos(t)
		var z: float = sin(t)
		bottom.append(Vector3(x * radius * wobble, 0.0, z * radius * wobble))
		mid.append(Vector3(x * radius * 0.85 * wobble + lean * 0.4, height * 0.5, z * radius * 0.85 * wobble))
		top.append(Vector3(x * radius * 0.55 * wobble + lean, height, z * radius * 0.55 * wobble))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(bottom, mid, I.BASE)
	pen.band(mid, top, I.TRIM)
	pen.face(top, I.LIGHT)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "SpaceRock"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(lean, height + 0.02, 0.0)
	body.add_child(hook)
	return body
