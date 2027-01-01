class_name MesoPieces
extends RefCounted

const MAT := preload("res://game/look/mesosphere.tres")
const I := LowPoly.Ink

static func house(rng: RandomNumberGenerator) -> StaticBody3D:
	var pen := LowPoly.new()
	var w := 2.0 + rng.randf_range(-0.3, 0.3)
	var d := 2.2 + rng.randf_range(-0.3, 0.3)
	var h := 1.8 + rng.randf_range(-0.2, 0.2)
	# base
	_box(pen, Vector3.ZERO, Vector3(w, 0.2, d), I.DARK)
	# walls
	_box(pen, Vector3(0, h/2 + 0.1, 0), Vector3(w, h, d), I.BASE)
	# roof
	var roof_h := 0.8 + rng.randf_range(0, 0.3)
	_roof(pen, Vector3(0, h + 0.1, 0), Vector3(w + 0.4, roof_h, d + 0.4), I.TRIM)
	# door
	_box(pen, Vector3(0, 0.6, d/2 + 0.01), Vector3(0.5, 1.2, 0.1), I.DARK)
	# window
	_box(pen, Vector3(w/2 + 0.01, h/2, 0), Vector3(0.1, 0.6, 0.6), I.LIGHT)
	var body := pen.build(MAT)
	body.name = "House"
	var visual: MeshInstance3D = body.get_child(0) as MeshInstance3D
	visual.name = "MeshInstance3D"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0, h + roof_h + 0.1, 0)
	body.add_child(hook)
	return body

static func stall(rng: RandomNumberGenerator) -> StaticBody3D:
	var pen := LowPoly.new()
	var w := 1.6 + rng.randf_range(-0.2, 0.2)
	var d := 1.0 + rng.randf_range(-0.2, 0.2)
	# counter
	_box(pen, Vector3(0, 0.8, 0), Vector3(w, 0.15, d), I.BASE)
	# legs
	for x: float in [-w/2 + 0.1, w/2 - 0.1]:
		for z: float in [-d/2 + 0.1, d/2 - 0.1]:
			_box(pen, Vector3(x, 0.4, z), Vector3(0.1, 0.8, 0.1), I.DARK)
	# awning
	_box(pen, Vector3(0, 1.6, 0), Vector3(w + 0.3, 0.08, d + 0.4), I.TRIM)
	# poles
	for x: float in [-w/2, w/2]:
		_box(pen, Vector3(x, 1.2, 0), Vector3(0.08, 0.8, 0.08), I.DARK)
	var body := pen.build(MAT)
	body.name = "Stall"
	var visual: MeshInstance3D = body.get_child(0) as MeshInstance3D
	visual.name = "MeshInstance3D"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0, 1.7, 0)
	body.add_child(hook)
	return body

static func lamp(rng: RandomNumberGenerator) -> StaticBody3D:
	var pen := LowPoly.new()
	var height := 2.5 + rng.randf_range(-0.3, 0.4)
	# post
	_box(pen, Vector3(0, height/2, 0), Vector3(0.15, height, 0.15), I.DARK)
	# base
	_box(pen, Vector3(0, 0.1, 0), Vector3(0.4, 0.2, 0.4), I.BASE)
	# lamp head
	_box(pen, Vector3(0, height + 0.15, 0), Vector3(0.4, 0.3, 0.4), I.TRIM)
	# glow
	_box(pen, Vector3(0, height + 0.15, 0.21), Vector3(0.25, 0.15, 0.05), I.GLOW)
	var body := pen.build(MAT)
	body.name = "Lamp"
	var visual: MeshInstance3D = body.get_child(0) as MeshInstance3D
	visual.name = "MeshInstance3D"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0, height + 0.4, 0)
	body.add_child(hook)
	return body

static func _box(pen: LowPoly, at: Vector3, size: Vector3, ink: LowPoly.Ink) -> void:
	var hx := size.x / 2.0
	var hy := size.y / 2.0
	var hz := size.z / 2.0
	var corners := [
		Vector3(-hx, -hy, -hz), Vector3(hx, -hy, -hz), Vector3(hx, -hy, hz), Vector3(-hx, -hy, hz),
		Vector3(-hx, hy, -hz), Vector3(hx, hy, -hz), Vector3(hx, hy, hz), Vector3(-hx, hy, hz)
	]
	for i: int in corners.size():
		corners[i] += at
	# bottom, top, sides
	pen.face([corners[0], corners[3], corners[2], corners[1]], ink)
	pen.face([corners[4], corners[5], corners[6], corners[7]], ink)
	pen.face([corners[0], corners[1], corners[5], corners[4]], ink)
	pen.face([corners[1], corners[2], corners[6], corners[5]], ink)
	pen.face([corners[2], corners[3], corners[7], corners[6]], ink)
	pen.face([corners[3], corners[0], corners[4], corners[7]], ink)

static func _roof(pen: LowPoly, at: Vector3, size: Vector3, ink: LowPoly.Ink) -> void:
	var hx := size.x / 2.0
	var hz := size.z / 2.0
	var peak := at + Vector3(0, size.y, 0)
	var base := [
		at + Vector3(-hx, 0, -hz), at + Vector3(hx, 0, -hz),
		at + Vector3(hx, 0, hz), at + Vector3(-hx, 0, hz)
	]
	pen.face([base[0], base[1], peak], ink)
	pen.face([base[1], base[2], peak], ink)
	pen.face([base[2], base[3], peak], ink)
	pen.face([base[3], base[0], peak], ink)
	pen.face([base[0], base[3], base[2], base[1]], ink)
