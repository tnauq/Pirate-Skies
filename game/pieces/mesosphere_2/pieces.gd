class_name MesoPieces
extends RefCounted

const MAT := preload("res://game/look/mesosphere.tres")
const I := LowPoly.Ink


static func house(rng: RandomNumberGenerator) -> StaticBody3D:
	var pen := LowPoly.new()
	var w: float = 2.0 + rng.randf_range(-0.3, 0.3)
	var d: float = 2.2 + rng.randf_range(-0.3, 0.3)
	var h: float = 1.7 + rng.randf_range(-0.15, 0.2)
	_box(pen, Vector3(0.0, 0.08, 0.0), Vector3(w + 0.16, 0.16, d + 0.16), I.DARK)
	_box(pen, Vector3(0.0, h * 0.5 + 0.16, 0.0), Vector3(w, h, d), I.BASE)
	var roof_h: float = 0.7 + rng.randf_range(0.0, 0.25)
	_pitch(pen, Vector3(0.0, h + 0.16, 0.0), w + 0.28, d + 0.28, roof_h, I.TRIM)
	_box(pen, Vector3(0.0, 0.7, d * 0.5 + 0.01), Vector3(0.48, 1.1, 0.08), I.DARK)
	_box(pen, Vector3(w * 0.5 + 0.01, h * 0.55, 0.0), Vector3(0.08, 0.42, 0.5), I.LIGHT)
	var chim_h: float = 0.45 + rng.randf_range(0.0, 0.2)
	_box(pen, Vector3(-w * 0.28, h + 0.16 + roof_h * 0.35 + chim_h * 0.5, -d * 0.22), Vector3(0.28, chim_h, 0.28), I.DARK)
	var body := pen.build(MAT)
	body.name = "House"
	(body.get_child(0) as MeshInstance3D).name = "MeshInstance3D"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, h + 0.16 + roof_h, 0.0)
	body.add_child(hook)
	return body


static func stall(rng: RandomNumberGenerator) -> StaticBody3D:
	var pen := LowPoly.new()
	var w: float = 1.7 + rng.randf_range(-0.2, 0.2)
	var d: float = 1.05 + rng.randf_range(-0.15, 0.2)
	for x: float in [-w * 0.45, w * 0.45]:
		for z: float in [-d * 0.4, d * 0.4]:
			_box(pen, Vector3(x, 0.38, z), Vector3(0.08, 0.76, 0.08), I.DARK)
	_box(pen, Vector3(0.0, 0.82, 0.0), Vector3(w, 0.12, d), I.BASE)
	_box(pen, Vector3(-w * 0.22, 0.98, 0.0), Vector3(0.28, 0.2, 0.22), I.GLOW)
	_box(pen, Vector3(w * 0.18, 0.96, 0.05), Vector3(0.34, 0.16, 0.26), I.LIGHT)
	var back: float = 1.85 + rng.randf_range(-0.1, 0.15)
	var front: float = back - 0.45
	_box(pen, Vector3(-w * 0.48, back * 0.5, -d * 0.42), Vector3(0.07, back, 0.07), I.DARK)
	_box(pen, Vector3(w * 0.48, back * 0.5, -d * 0.42), Vector3(0.07, back, 0.07), I.DARK)
	_box(pen, Vector3(-w * 0.48, front * 0.5, d * 0.48), Vector3(0.07, front, 0.07), I.DARK)
	_box(pen, Vector3(w * 0.48, front * 0.5, d * 0.48), Vector3(0.07, front, 0.07), I.DARK)
	pen.face(PackedVector3Array([
		Vector3(-w * 0.58, back, -d * 0.55), Vector3(w * 0.58, back, -d * 0.55),
		Vector3(w * 0.58, front, d * 0.58), Vector3(-w * 0.58, front, d * 0.58),
	]), I.TRIM)
	pen.face(PackedVector3Array([
		Vector3(-w * 0.58, back - 0.06, -d * 0.55), Vector3(-w * 0.58, front - 0.06, d * 0.58),
		Vector3(w * 0.58, front - 0.06, d * 0.58), Vector3(w * 0.58, back - 0.06, -d * 0.55),
	]), I.DARK)
	var body := pen.build(MAT)
	body.name = "Stall"
	(body.get_child(0) as MeshInstance3D).name = "MeshInstance3D"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, back + 0.02, -d * 0.2)
	body.add_child(hook)
	return body


static func lamp(rng: RandomNumberGenerator) -> StaticBody3D:
	var pen := LowPoly.new()
	var height: float = 2.5 + rng.randf_range(-0.25, 0.35)
	_prism(pen, Vector3.ZERO, 0.22, 0.16, 6, I.BASE)
	_prism(pen, Vector3(0.0, 0.16, 0.0), 0.07, height - 0.16, 6, I.DARK)
	pen.face(PackedVector3Array([
		Vector3(-0.04, height - 0.08, 0.0), Vector3(0.04, height - 0.08, 0.0),
		Vector3(0.04, height - 0.02, 0.42), Vector3(-0.04, height - 0.02, 0.42),
	]), I.TRIM)
	pen.face(PackedVector3Array([
		Vector3(-0.04, height - 0.14, 0.0), Vector3(-0.04, height - 0.08, 0.42),
		Vector3(0.04, height - 0.08, 0.42), Vector3(0.04, height - 0.14, 0.0),
	]), I.TRIM)
	var lantern := Vector3(0.0, height - 0.38, 0.48)
	_box(pen, lantern, Vector3(0.22, 0.28, 0.22), I.TRIM)
	_box(pen, lantern, Vector3(0.16, 0.2, 0.16), I.GLOW)
	var body := pen.build(MAT)
	body.name = "Lamp"
	(body.get_child(0) as MeshInstance3D).name = "MeshInstance3D"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, height + 0.02, 0.0)
	body.add_child(hook)
	return body


static func _box(pen: LowPoly, at: Vector3, size: Vector3, ink: LowPoly.Ink) -> void:
	var hx: float = size.x * 0.5
	var hy: float = size.y * 0.5
	var hz: float = size.z * 0.5
	var c: Array[Vector3] = [
		at + Vector3(-hx, -hy, -hz), at + Vector3(hx, -hy, -hz),
		at + Vector3(hx, -hy, hz), at + Vector3(-hx, -hy, hz),
		at + Vector3(-hx, hy, -hz), at + Vector3(hx, hy, -hz),
		at + Vector3(hx, hy, hz), at + Vector3(-hx, hy, hz),
	]
	pen.face(PackedVector3Array([c[0], c[3], c[2], c[1]]), ink)
	pen.face(PackedVector3Array([c[4], c[5], c[6], c[7]]), ink)
	pen.face(PackedVector3Array([c[0], c[1], c[5], c[4]]), ink)
	pen.face(PackedVector3Array([c[1], c[2], c[6], c[5]]), ink)
	pen.face(PackedVector3Array([c[2], c[3], c[7], c[6]]), ink)
	pen.face(PackedVector3Array([c[3], c[0], c[4], c[7]]), ink)


static func _pitch(pen: LowPoly, at: Vector3, w: float, d: float, high: float, ink: LowPoly.Ink) -> void:
	var hx: float = w * 0.5
	var hz: float = d * 0.5
	var a := at + Vector3(-hx, 0.0, -hz)
	var b := at + Vector3(hx, 0.0, -hz)
	var c := at + Vector3(hx, 0.0, hz)
	var d0 := at + Vector3(-hx, 0.0, hz)
	var e := at + Vector3(0.0, high, -hz)
	var f := at + Vector3(0.0, high, hz)
	pen.face(PackedVector3Array([a, e, f, d0]), ink)
	pen.face(PackedVector3Array([b, c, f, e]), ink)
	pen.face(PackedVector3Array([a, b, e]), ink)
	pen.face(PackedVector3Array([d0, f, c]), ink)
	pen.face(PackedVector3Array([a, d0, c, b]), I.DARK)


static func _prism(pen: LowPoly, at: Vector3, radius: float, height: float, sides: int, ink: LowPoly.Ink) -> void:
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
