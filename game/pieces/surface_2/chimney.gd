extends RefCounted
## A foundry chimney stack. Seed changes height, taper and band count.

const PALETTE: Material = preload("res://game/look/surface.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var sides: int = 6 + int(seed % 2)
	var base_r: float = rng.randf_range(0.55, 0.85)
	var top_r: float = base_r * rng.randf_range(0.65, 0.85)
	var height: float = rng.randf_range(3.2, 4.8)
	var bands: int = 2 + int(seed % 3)
	var step: float = height / float(bands)
	for b: int in bands:
		var y0: float = step * float(b)
		var y1: float = step * float(b + 1)
		var r0: float = lerp(base_r, top_r, float(b) / float(bands))
		var r1: float = lerp(base_r, top_r, float(b + 1) / float(bands))
		var ink: LowPoly.Ink = I.BASE if b % 2 == 0 else I.DARK
		_tapered_prism(pen, r0, r1, y0, y1, sides, ink)
	var cap_r: float = top_r * 1.15
	_tapered_prism(pen, top_r, cap_r, height, height + 0.18, sides, I.TRIM)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Chimney"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, height + 0.1, 0.0)
	body.add_child(hook)
	return body


func _tapered_prism(pen: LowPoly, r0: float, r1: float, y0: float, y1: float, sides: int, ink: LowPoly.Ink) -> void:
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		bottom.append(Vector3(cos(t) * r0, y0, sin(t) * r0))
		top.append(Vector3(cos(t) * r1, y1, sin(t) * r1))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, ink)
	pen.band(bottom, top, ink)
	pen.face(top, ink)
