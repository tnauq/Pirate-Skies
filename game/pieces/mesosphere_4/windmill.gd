extends RefCounted
## A hexagonal mill with four blades that actually fan. Seed changes height and pitch.

const PALETTE: Material = preload("res://game/look/mesosphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var height: float = rng.randf_range(2.5, 3.5)
	var radius: float = rng.randf_range(0.48, 0.68)
	_prism(pen, Vector3.ZERO, radius * 1.12, 0.22, 6, I.DARK)
	_prism(pen, Vector3(0.0, 0.22, 0.0), radius, height - 0.22, 6, I.BASE)
	_prism(pen, Vector3(0.0, height, 0.0), radius * 1.18, 0.16, 6, I.TRIM)
	_cap(pen, Vector3(0.0, height + 0.16, 0.0), radius * 1.05, rng.randf_range(0.45, 0.7), I.DARK)
	var hub := Vector3(0.0, height * 0.62, radius + 0.12)
	_prism(pen, hub + Vector3(0.0, -0.12, -0.06), 0.16, 0.24, 6, I.DARK)
	var blade_len: float = rng.randf_range(1.35, 1.85)
	var pitch: float = rng.randf_range(-0.35, 0.35)
	for i: int in 4:
		_blade(pen, hub, TAU * float(i) / 4.0 + pitch, blade_len, 0.28, 0.05)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Windmill"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, height + 0.18, 0.0)
	body.add_child(hook)
	return body


func _prism(pen: LowPoly, at: Vector3, radius: float, height: float, sides: int, ink: LowPoly.Ink) -> void:
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in sides:
		var t: float = TAU * float(i) / float(sides)
		var rim := Vector3(cos(t) * radius, 0.0, sin(t) * radius)
		bottom.append(at + rim)
		top.append(at + rim + Vector3(0.0, height, 0.0))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, ink)
	pen.band(bottom, top, ink)
	pen.face(top, ink)


func _cap(pen: LowPoly, at: Vector3, radius: float, height: float, ink: LowPoly.Ink) -> void:
	var ring := PackedVector3Array()
	for i: int in 6:
		var t: float = TAU * float(i) / 6.0
		ring.append(at + Vector3(cos(t) * radius, 0.0, sin(t) * radius))
	var tip := at + Vector3(0.0, height, 0.0)
	for i: int in 6:
		pen.face(PackedVector3Array([ring[i], ring[(i + 1) % 6], tip]), ink)
	var under := ring.duplicate()
	under.reverse()
	pen.face(under, ink)


func _blade(pen: LowPoly, hub: Vector3, angle: float, length: float, width: float, thick: float) -> void:
	var along := Vector3(cos(angle), sin(angle), 0.0)
	var across := Vector3(-sin(angle), cos(angle), 0.0)
	var face := Vector3(0.0, 0.0, 1.0)
	var inner: float = 0.18
	var a := hub + along * inner - across * width * 0.5 - face * thick
	var b := hub + along * inner + across * width * 0.5 - face * thick
	var c := hub + along * (inner + length) + across * width * 0.22 - face * thick
	var d := hub + along * (inner + length) - across * width * 0.22 - face * thick
	var e := a + face * thick * 2.0
	var f := b + face * thick * 2.0
	var g := c + face * thick * 2.0
	var h := d + face * thick * 2.0
	pen.face(PackedVector3Array([a, d, c, b]), I.LIGHT)
	pen.face(PackedVector3Array([e, f, g, h]), I.LIGHT)
	pen.face(PackedVector3Array([a, b, f, e]), I.TRIM)
	pen.face(PackedVector3Array([d, h, g, c]), I.TRIM)
