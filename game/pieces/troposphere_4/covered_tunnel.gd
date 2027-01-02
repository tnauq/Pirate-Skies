extends RefCounted
## A short barrel-vault tunnel you can walk through.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var length: float = rng.randf_range(2.2, 3.1)
	var radius: float = rng.randf_range(0.85, 1.15)
	var thick: float = rng.randf_range(0.16, 0.24)
	var segs: int = 6
	_vault(pen, -length * 0.5, length * 0.5, radius, thick, segs)
	pen.face(PackedVector3Array([
		Vector3(-radius, 0.0, -length * 0.5),
		Vector3(-radius, 0.0, length * 0.5),
		Vector3(radius, 0.0, length * 0.5),
		Vector3(radius, 0.0, -length * 0.5),
	]), I.DARK)
	_lip(pen, -length * 0.5, radius, thick, true)
	_lip(pen, length * 0.5, radius, thick, false)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "CoveredTunnel"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, radius + thick + 0.04, 0.0)
	body.add_child(hook)
	return body


func _vault(pen: LowPoly, z0: float, z1: float, radius: float, thick: float, segs: int) -> void:
	var inner0 := PackedVector3Array()
	var inner1 := PackedVector3Array()
	var outer0 := PackedVector3Array()
	var outer1 := PackedVector3Array()
	for i: int in segs + 1:
		var t: float = PI * float(i) / float(segs)
		var x: float = cos(t)
		var y: float = sin(t)
		inner0.append(Vector3(x * radius, y * radius, z0))
		inner1.append(Vector3(x * radius, y * radius, z1))
		outer0.append(Vector3(x * (radius + thick), y * (radius + thick), z0))
		outer1.append(Vector3(x * (radius + thick), y * (radius + thick), z1))
	for i: int in segs:
		pen.face(PackedVector3Array([inner0[i], inner1[i], inner1[i + 1], inner0[i + 1]]), I.BASE)
		pen.face(PackedVector3Array([outer0[i], outer0[i + 1], outer1[i + 1], outer1[i]]), I.TRIM)
	pen.face(PackedVector3Array([
		Vector3(-radius - thick, 0.0, z0), Vector3(-radius, 0.0, z0),
		Vector3(-radius, 0.0, z1), Vector3(-radius - thick, 0.0, z1),
	]), I.DARK)
	pen.face(PackedVector3Array([
		Vector3(radius, 0.0, z0), Vector3(radius + thick, 0.0, z0),
		Vector3(radius + thick, 0.0, z1), Vector3(radius, 0.0, z1),
	]), I.DARK)


func _lip(pen: LowPoly, z: float, radius: float, thick: float, front: bool) -> void:
	var segs: int = 6
	for i: int in segs:
		var t0: float = PI * float(i) / float(segs)
		var t1: float = PI * float(i + 1) / float(segs)
		var a := Vector3(cos(t0) * radius, sin(t0) * radius, z)
		var b := Vector3(cos(t1) * radius, sin(t1) * radius, z)
		var c := Vector3(cos(t1) * (radius + thick), sin(t1) * (radius + thick), z)
		var d := Vector3(cos(t0) * (radius + thick), sin(t0) * (radius + thick), z)
		if front:
			pen.face(PackedVector3Array([a, b, c, d]), I.LIGHT)
		else:
			pen.face(PackedVector3Array([a, d, c, b]), I.LIGHT)
