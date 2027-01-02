extends RefCounted
## A tight cluster of hexagonal basalt columns. Seed changes count and height.

const PALETTE: Material = preload("res://game/look/surface.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var count: int = 3 + seed
	var radius: float = 0.28 + float(seed) * 0.02
	var tallest: float = 0.0
	var hook_at := Vector3.ZERO
	for n: int in count:
		var ang: float = TAU * float(n) / float(count) + rng.randf_range(-0.12, 0.12)
		var dist: float = rng.randf_range(0.38, 0.72)
		var at := Vector3(cos(ang) * dist, 0.0, sin(ang) * dist)
		var tall: float = 1.1 + float((seed + n) % 5) * 0.35 + rng.randf_range(0.0, 0.2)
		_column(pen, at, radius * rng.randf_range(0.82, 1.08), tall, n % 2 == 0)
		if tall > tallest:
			tallest = tall
			hook_at = at + Vector3(0.0, tall + 0.02, 0.0)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "ColumnCluster"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = hook_at
	body.add_child(hook)
	return body


func _column(pen: LowPoly, at: Vector3, radius: float, tall: float, dark: bool) -> void:
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in 6:
		var t: float = TAU * float(i) / 6.0
		var p := Vector3(cos(t) * radius, 0.0, sin(t) * radius)
		bottom.append(at + p)
		top.append(at + p + Vector3(0.0, tall, 0.0))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(bottom, top, I.DARK if dark else I.BASE)
	pen.face(top, I.GLOW if dark else I.LIGHT)
