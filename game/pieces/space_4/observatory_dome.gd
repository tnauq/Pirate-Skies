extends RefCounted
## An observatory dome on a short base. Seed changes radius, height, facet count and lean.

const PALETTE: Material = preload("res://game/look/space.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var segments: int = 8 + int(seed % 4)
	var radius: float = 2.2 + float(seed) * 0.18 + rng.randf_range(-0.1, 0.1)
	var base_h: float = 0.8 + rng.randf_range(0.0, 0.4)
	var dome_h: float = radius * rng.randf_range(0.7, 0.95)
	var lean: float = rng.randf_range(-0.15, 0.15)
	# base cylinder
	var base_bottom := PackedVector3Array()
	var base_top := PackedVector3Array()
	for i: int in segments:
		var t: float = TAU * float(i) / float(segments)
		var wobble: float = rng.randf_range(0.95, 1.05)
		var x: float = cos(t) * radius * wobble
		var z: float = sin(t) * radius * wobble
		base_bottom.append(Vector3(x, 0.0, z))
		base_top.append(Vector3(x + lean * 0.2, base_h, z))
	var under := base_bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(base_bottom, base_top, I.BASE)
	# dome rings
	var rings: int = 4
	var dome_points: Array[PackedVector3Array] = []
	dome_points.append(base_top)
	for r: int in rings:
		var ring := PackedVector3Array()
		var frac: float = float(r + 1) / float(rings)
		var y: float = base_h + dome_h * sin(frac * PI * 0.5)
		var ring_r: float = radius * cos(frac * PI * 0.5) * rng.randf_range(0.92, 1.05)
		for i: int in segments:
			var t: float = TAU * float(i) / float(segments)
			var wobble: float = rng.randf_range(0.94, 1.06)
			ring.append(Vector3(cos(t) * ring_r * wobble + lean * frac, y, sin(t) * ring_r * wobble))
		dome_points.append(ring)
	for r: int in rings:
		pen.band(dome_points[r], dome_points[r + 1], I.TRIM if r % 2 == 0 else I.BASE)
	pen.face(dome_points[rings], I.LIGHT)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "ObservatoryDome"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(lean, base_h + dome_h + 0.02, 0.0)
	body.add_child(hook)
	return body
