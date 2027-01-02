extends RefCounted
## A parabolic dish with base. Seed changes radius and depth. Solid.

const PALETTE: Material = preload("res://game/look/space.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var sides: int = 8
	var radius: float = 0.7 + float(seed) * 0.05
	var depth: float = 0.3 + rng.randf_range(0.0, 0.2)
	var base_h: float = 0.2
	# Dish rim and bottom
	var rim := PackedVector3Array()
	var bottom := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var x: float = cos(t) * radius
		var z: float = sin(t) * radius
		rim.append(Vector3(x, depth, z))
		bottom.append(Vector3(x * 0.3, 0.0, z * 0.3))
	var under_rim := rim.duplicate()
	under_rim.reverse()
	pen.face(under_rim, I.DARK)
	# Dish sides
	pen.band(bottom, rim, I.BASE)
	# Base box under the dish
	var base_half: float = radius * 0.4
	pen.face(PackedVector3Array([
		Vector3(-base_half, -base_h, -base_half),
		Vector3(base_half, -base_h, -base_half),
		Vector3(base_half, -base_h, base_half),
		Vector3(-base_half, -base_h, base_half),
	]), I.DARK)
	pen.face(PackedVector3Array([
		Vector3(-base_half, 0.0, -base_half),
		Vector3(-base_half, -base_h, -base_half),
		Vector3(base_half, -base_h, -base_half),
		Vector3(base_half, 0.0, -base_half),
	]), I.TRIM)
	pen.face(PackedVector3Array([
		Vector3(base_half, 0.0, -base_half),
		Vector3(base_half, -base_h, -base_half),
		Vector3(base_half, -base_h, base_half),
		Vector3(base_half, 0.0, base_half),
	]), I.TRIM)
	pen.face(PackedVector3Array([
		Vector3(base_half, 0.0, base_half),
		Vector3(base_half, -base_h, base_half),
		Vector3(-base_half, -base_h, base_half),
		Vector3(-base_half, 0.0, base_half),
	]), I.TRIM)
	pen.face(PackedVector3Array([
		Vector3(-base_half, 0.0, base_half),
		Vector3(-base_half, -base_h, base_half),
		Vector3(-base_half, -base_h, -base_half),
		Vector3(-base_half, 0.0, -base_half),
	]), I.TRIM)
	# Connect dish bottom to base top roughly with a few faces
	pen.face(PackedVector3Array([
		bottom[0], bottom[1], Vector3(base_half * 0.5, 0.0, -base_half * 0.5), Vector3(-base_half * 0.5, 0.0, -base_half * 0.5)
	]), I.BASE)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Dish"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, depth + 0.02, 0.0)
	body.add_child(hook)
	return body
