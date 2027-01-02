extends RefCounted
## A tall tapered basalt spire. Seed changes height, sides and lean.

const PALETTE: Material = preload("res://game/look/surface.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var sides: int = 6 + int(seed % 3)
	var tall: float = 3.2 + float(seed) * 0.28 + rng.randf_range(-0.08, 0.08)
	var base_r: float = 0.72 + float(seed) * 0.06
	var top_r: float = 0.14 + float(seed) * 0.02
	var lean: float = rng.randf_range(-0.18, 0.18)
	var bottom := PackedVector3Array()
	var mid := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var wobble: float = rng.randf_range(0.88, 1.08)
		var x: float = cos(t)
		var z: float = sin(t)
		bottom.append(Vector3(x * base_r * wobble, 0.0, z * base_r * wobble))
		mid.append(Vector3(x * base_r * 0.62 * wobble + lean * 0.5, tall * 0.55, z * base_r * 0.62 * wobble))
		top.append(Vector3(x * top_r * wobble + lean, tall, z * top_r * wobble))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(bottom, mid, I.BASE)
	pen.band(mid, top, I.TRIM)
	pen.face(top, I.LIGHT)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "BasaltSpire"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(lean, tall + 0.02, 0.0)
	body.add_child(hook)
	return body
