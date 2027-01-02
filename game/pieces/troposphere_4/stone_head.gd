extends RefCounted
## An overgrown stone head: brow, sockets, nose and jaw.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var w: float = rng.randf_range(0.95, 1.25)
	var h: float = rng.randf_range(1.45, 1.9)
	var d: float = rng.randf_range(0.75, 1.0)
	_taper(pen, Vector3.ZERO, w * 0.52, w * 0.42, h, 6, I.BASE)
	pen.face(PackedVector3Array([
		Vector3(-w * 0.42, h * 0.72, d * 0.22),
		Vector3(-w * 0.38, h * 0.82, d * 0.48),
		Vector3(w * 0.38, h * 0.82, d * 0.48),
		Vector3(w * 0.42, h * 0.72, d * 0.22),
	]), I.DARK)
	_socket(pen, Vector3(-w * 0.18, h * 0.62, d * 0.38), w * 0.14)
	_socket(pen, Vector3(w * 0.18, h * 0.62, d * 0.38), w * 0.14)
	pen.face(PackedVector3Array([
		Vector3(0.0, h * 0.66, d * 0.5),
		Vector3(-w * 0.08, h * 0.46, d * 0.42),
		Vector3(w * 0.08, h * 0.46, d * 0.42),
	]), I.TRIM)
	var jaw: float = rng.randf_range(0.12, 0.2)
	pen.face(PackedVector3Array([
		Vector3(-w * 0.22, h * 0.28, d * 0.4),
		Vector3(-w * 0.18, h * 0.28 + jaw, d * 0.48),
		Vector3(w * 0.18, h * 0.28 + jaw, d * 0.48),
		Vector3(w * 0.22, h * 0.28, d * 0.4),
	]), I.GLOW)
	_taper(pen, Vector3(0.0, h * 0.86, 0.0), w * 0.48, w * 0.38, h * 0.16, 6, I.TRIM)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "StoneHead"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, h + 0.04, 0.0)
	body.add_child(hook)
	return body


func _taper(pen: LowPoly, at: Vector3, r0: float, r1: float, height: float, sides: int, ink: LowPoly.Ink) -> void:
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		bottom.append(at + Vector3(cos(t) * r0, 0.0, sin(t) * r0 * 0.85))
		top.append(at + Vector3(cos(t) * r1, height, sin(t) * r1 * 0.85))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(bottom, top, ink)
	pen.face(top, ink)


func _socket(pen: LowPoly, at: Vector3, radius: float) -> void:
	var ring := PackedVector3Array()
	for i: int in 5:
		var t: float = TAU * float(i) / 5.0
		ring.append(at + Vector3(cos(t) * radius, sin(t) * radius * 0.7, 0.02))
	pen.face(ring, I.DARK)
