extends RefCounted
## A small rounded mini-moon. Seed changes radius and facet count.

const PALETTE: Material = preload("res://game/look/space.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var rings: int = 4 + int(seed % 2)
	var segments: int = 8 + int(seed % 3)
	var radius: float = 1.8 + float(seed) * 0.12 + rng.randf_range(-0.05, 0.05)
	var squash: float = rng.randf_range(0.85, 1.05)
	var points: Array[PackedVector3Array] = []
	for r: int in rings + 1:
		var ring := PackedVector3Array()
		var y: float = -1.0 + 2.0 * float(r) / float(rings)
		var ring_r: float = radius * sqrt(max(0.0, 1.0 - y * y)) * squash
		for s: int in segments:
			var t: float = TAU * float(s) / float(segments)
			var wobble: float = rng.randf_range(0.92, 1.06)
			ring.append(Vector3(cos(t) * ring_r * wobble, y * radius, sin(t) * ring_r * wobble))
		points.append(ring)
	# bottom cap
	var bottom := points[0].duplicate()
	bottom.reverse()
	pen.face(bottom, I.DARK)
	for r: int in rings:
		pen.band(points[r], points[r + 1], I.BASE if r % 2 == 0 else I.TRIM)
	# top cap
	pen.face(points[rings], I.LIGHT)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "MiniMoon"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, radius + 0.02, 0.0)
	body.add_child(hook)
	return body
