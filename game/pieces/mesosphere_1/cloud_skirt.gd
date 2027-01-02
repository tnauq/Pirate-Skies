extends RefCounted
## Soft cloud puffs that wrap an island rim. Not a hook hold.

const PALETTE: Material = preload("res://game/look/mesosphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var puffs: int = 5 + int(seed % 3)
	var ring: float = rng.randf_range(2.4, 3.3)
	for n: int in puffs:
		var t: float = TAU * float(n) / float(puffs) + rng.randf_range(-0.12, 0.12)
		var at := Vector3(cos(t) * ring, rng.randf_range(-0.35, 0.15), sin(t) * ring)
		var rx: float = rng.randf_range(0.55, 0.95)
		var ry: float = rng.randf_range(0.28, 0.48)
		var rz: float = rng.randf_range(0.55, 0.95)
		_puff(pen, at, Vector3(rx, ry, rz), I.LIGHT if n % 2 == 0 else I.BASE)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "CloudSkirt"
	return body


func _puff(pen: LowPoly, at: Vector3, size: Vector3, ink: LowPoly.Ink) -> void:
	var sides: int = 6
	var bottom := PackedVector3Array()
	var mid := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in sides:
		var a: float = TAU * (float(i) + 0.5) / float(sides)
		var rim := Vector3(cos(a) * size.x, 0.0, sin(a) * size.z)
		bottom.append(at + rim * 0.35 + Vector3(0.0, -size.y, 0.0))
		mid.append(at + rim)
		top.append(at + rim * 0.4 + Vector3(0.0, size.y, 0.0))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, ink)
	pen.band(bottom, mid, ink)
	pen.band(mid, top, ink)
	pen.face(top, ink)
