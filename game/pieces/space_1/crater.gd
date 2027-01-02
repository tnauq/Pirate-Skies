extends RefCounted
## A cratered rock surface. Seed changes size, depth and rim.

const PALETTE: Material = preload("res://game/look/space.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var sides: int = 8 + int(seed % 4)
	var outer: float = 2.2 + float(seed) * 0.18 + rng.randf_range(-0.1, 0.1)
	var inner: float = outer * rng.randf_range(0.35, 0.55)
	var depth: float = rng.randf_range(0.4, 0.8)
	var rim: float = rng.randf_range(0.15, 0.35)
	var bottom := PackedVector3Array()
	var rim_outer := PackedVector3Array()
	var rim_inner := PackedVector3Array()
	var floor := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var wobble: float = rng.randf_range(0.88, 1.08)
		var x: float = cos(t)
		var z: float = sin(t)
		bottom.append(Vector3(x * outer * wobble, 0.0, z * outer * wobble))
		rim_outer.append(Vector3(x * outer * wobble, rim, z * outer * wobble))
		rim_inner.append(Vector3(x * inner * wobble, rim, z * inner * wobble))
		floor.append(Vector3(x * inner * 0.7 * wobble, -depth, z * inner * 0.7 * wobble))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(bottom, rim_outer, I.BASE)
	pen.band(rim_outer, rim_inner, I.TRIM)
	pen.band(rim_inner, floor, I.DARK)
	var floor_rev := floor.duplicate()
	floor_rev.reverse()
	pen.face(floor_rev, I.LIGHT)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Crater"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, rim + 0.02, outer * 0.3)
	body.add_child(hook)
	return body
