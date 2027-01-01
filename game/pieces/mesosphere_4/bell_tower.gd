extends RefCounted
## A stone tower with an open belfry and a tapered bell.

const PALETTE: Material = preload("res://game/look/mesosphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var height: float = rng.randf_range(3.0, 4.0)
	var radius: float = rng.randf_range(0.52, 0.7)
	_prism(pen, Vector3.ZERO, radius * 1.15, 0.2, 6, I.DARK)
	_prism(pen, Vector3(0.0, 0.2, 0.0), radius, height * 0.72, 6, I.BASE)
	var belfry_y: float = 0.2 + height * 0.72
	var belfry_h: float = height * 0.22
	_wall(pen, Vector3(0.0, belfry_y, -radius * 0.92), Vector3(radius * 1.7, belfry_h, 0.14), I.TRIM)
	_wall(pen, Vector3(-radius * 0.92, belfry_y, 0.0), Vector3(0.14, belfry_h, radius * 1.5), I.TRIM)
	_wall(pen, Vector3(radius * 0.92, belfry_y, 0.0), Vector3(0.14, belfry_h, radius * 1.5), I.TRIM)
	_prism(pen, Vector3(0.0, belfry_y + belfry_h, 0.0), radius * 1.12, 0.12, 6, I.DARK)
	_cap(pen, Vector3(0.0, belfry_y + belfry_h + 0.12, 0.0), radius * 1.05, rng.randf_range(0.4, 0.6), I.TRIM)
	_bell(pen, Vector3(0.0, belfry_y + belfry_h * 0.35, 0.0), rng.randf_range(0.18, 0.26))
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "BellTower"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, belfry_y + belfry_h + 0.14, 0.0)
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


func _wall(pen: LowPoly, at: Vector3, size: Vector3, ink: LowPoly.Ink) -> void:
	var hx: float = size.x * 0.5
	var hz: float = size.z * 0.5
	var c: Array[Vector3] = [
		at + Vector3(-hx, 0.0, -hz), at + Vector3(hx, 0.0, -hz),
		at + Vector3(hx, 0.0, hz), at + Vector3(-hx, 0.0, hz),
		at + Vector3(-hx, size.y, -hz), at + Vector3(hx, size.y, -hz),
		at + Vector3(hx, size.y, hz), at + Vector3(-hx, size.y, hz),
	]
	pen.face(PackedVector3Array([c[0], c[3], c[2], c[1]]), ink)
	pen.face(PackedVector3Array([c[4], c[5], c[6], c[7]]), ink)
	pen.face(PackedVector3Array([c[0], c[1], c[5], c[4]]), ink)
	pen.face(PackedVector3Array([c[1], c[2], c[6], c[5]]), ink)
	pen.face(PackedVector3Array([c[2], c[3], c[7], c[6]]), ink)
	pen.face(PackedVector3Array([c[3], c[0], c[4], c[7]]), ink)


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


func _bell(pen: LowPoly, at: Vector3, radius: float) -> void:
	var top := PackedVector3Array()
	var mid := PackedVector3Array()
	var lip := PackedVector3Array()
	for i: int in 6:
		var t: float = TAU * float(i) / 6.0
		top.append(at + Vector3(cos(t) * radius * 0.25, 0.22, sin(t) * radius * 0.25))
		mid.append(at + Vector3(cos(t) * radius * 0.7, 0.04, sin(t) * radius * 0.7))
		lip.append(at + Vector3(cos(t) * radius, -0.12, sin(t) * radius))
	pen.face(top, I.DARK)
	pen.band(top, mid, I.GLOW)
	pen.band(mid, lip, I.GLOW)
	var open := lip.duplicate()
	open.reverse()
	pen.face(open, I.DARK)
	pen.face(PackedVector3Array([
		at + Vector3(0.0, 0.22, 0.0),
		at + Vector3(0.02, -0.18, 0.0),
		at + Vector3(-0.02, -0.18, 0.0),
	]), I.DARK)
