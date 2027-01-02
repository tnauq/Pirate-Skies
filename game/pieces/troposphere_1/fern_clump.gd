extends RefCounted
## A ground clump of ferns. Soft foliage, not a hook hold.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var pad_r: float = rng.randf_range(0.55, 0.85)
	var pad_h: float = rng.randf_range(0.06, 0.12)
	var sides: int = 6
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var r: float = pad_r * rng.randf_range(0.86, 1.1)
		bottom.append(Vector3(cos(t) * r, 0.0, sin(t) * r))
		top.append(Vector3(cos(t) * r * 0.92, pad_h, sin(t) * r * 0.92))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(bottom, top, I.BASE)
	pen.face(top, I.BASE)
	var fronds: int = 4 + int(seed % 3)
	for n: int in fronds:
		var yaw: float = TAU * float(n) / float(fronds) + rng.randf_range(-0.2, 0.2)
		var reach: float = rng.randf_range(0.7, 1.15)
		var rise: float = rng.randf_range(0.55, 1.05)
		var width: float = rng.randf_range(0.16, 0.28)
		_frond(pen, yaw, reach, rise, width, n % 2 == 0)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "FernClump"
	return body


func _frond(pen: LowPoly, yaw: float, reach: float, rise: float, width: float, bright: bool) -> void:
	var ink: LowPoly.Ink = I.TRIM if bright else I.GLOW
	var tip := Vector3(cos(yaw) * reach, rise, sin(yaw) * reach)
	var left := Vector3(cos(yaw + PI * 0.5) * width, rise * 0.35, sin(yaw + PI * 0.5) * width)
	var right := -left
	pen.face(PackedVector3Array([Vector3.ZERO, left, tip]), ink)
	pen.face(PackedVector3Array([Vector3.ZERO, tip, right]), ink)
	pen.face(PackedVector3Array([left, right, tip]), ink)
