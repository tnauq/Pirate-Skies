extends RefCounted
## A short trail of stepping stones. Seed changes count and spacing.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var count: int = 3 + int(seed % 3)
	var gap: float = rng.randf_range(0.55, 0.85)
	var start: float = -gap * float(count - 1) * 0.5
	var last_top := Vector3.ZERO
	for n: int in count:
		var at := Vector3(start + gap * float(n), 0.0, rng.randf_range(-0.18, 0.18))
		var radius: float = rng.randf_range(0.28, 0.42)
		var thick: float = rng.randf_range(0.08, 0.16)
		last_top = _stone(pen, at, radius, thick, rng)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "SteppingStones"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = last_top + Vector3(0.0, 0.02, 0.0)
	body.add_child(hook)
	return body


func _stone(pen: LowPoly, at: Vector3, radius: float, thick: float, rng: RandomNumberGenerator) -> Vector3:
	var sides: int = 5 + int(rng.randi() % 2)
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var r: float = radius * rng.randf_range(0.78, 1.12)
		bottom.append(at + Vector3(cos(t) * r, 0.0, sin(t) * r))
		top.append(at + Vector3(cos(t) * r * 0.92, thick, sin(t) * r * 0.92))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(bottom, top, I.BASE)
	pen.face(top, I.TRIM)
	return at + Vector3(0.0, thick, 0.0)
