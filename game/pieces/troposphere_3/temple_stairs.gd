extends RefCounted
## Worn temple stairs with cheek walls and a top landing.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var steps: int = 5 + int(seed % 2)
	var width: float = rng.randf_range(1.9, 2.6)
	var tread: float = rng.randf_range(0.42, 0.55)
	var rise: float = rng.randf_range(0.2, 0.28)
	var wall_t: float = 0.18
	for n: int in steps:
		var y0: float = rise * float(n)
		var y1: float = y0 + rise
		var z0: float = tread * float(n)
		var z1: float = z0 + tread
		var flare: float = rng.randf_range(-0.04, 0.05)
		var half: float = width * 0.5 + flare - float(n) * 0.03
		pen.face(PackedVector3Array([
			Vector3(-half, y1, z0), Vector3(-half, y1, z1),
			Vector3(half, y1, z1), Vector3(half, y1, z0),
		]), I.TRIM if n == steps - 1 else I.BASE)
		pen.face(PackedVector3Array([
			Vector3(-half, y0, z0), Vector3(-half, y1, z0),
			Vector3(half, y1, z0), Vector3(half, y0, z0),
		]), I.DARK)
		pen.face(PackedVector3Array([
			Vector3(-half, y0, z0), Vector3(half, y0, z0),
			Vector3(half, y0, z1), Vector3(-half, y0, z1),
		]), I.DARK)
	var top_y: float = rise * float(steps)
	var top_z: float = tread * float(steps)
	var land: float = rng.randf_range(0.7, 1.05)
	pen.face(PackedVector3Array([
		Vector3(-width * 0.5, top_y, top_z),
		Vector3(-width * 0.5, top_y, top_z + land),
		Vector3(width * 0.5, top_y, top_z + land),
		Vector3(width * 0.5, top_y, top_z),
	]), I.BASE)
	pen.face(PackedVector3Array([
		Vector3(-width * 0.5, 0.0, top_z + land),
		Vector3(width * 0.5, 0.0, top_z + land),
		Vector3(width * 0.5, top_y, top_z + land),
		Vector3(-width * 0.5, top_y, top_z + land),
	]), I.DARK)
	_cheek(pen, -width * 0.5 - wall_t * 0.5, top_y, top_z + land, wall_t, I.DARK)
	_cheek(pen, width * 0.5 + wall_t * 0.5, top_y, top_z + land, wall_t, I.DARK)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "TempleStairs"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, top_y + 0.02, top_z + land * 0.4)
	body.add_child(hook)
	return body


func _cheek(pen: LowPoly, x: float, high: float, deep: float, thick: float, ink: LowPoly.Ink) -> void:
	var hx: float = thick * 0.5
	pen.face(PackedVector3Array([
		Vector3(x - hx, 0.0, 0.0), Vector3(x - hx, 0.0, deep),
		Vector3(x - hx, high + 0.16, deep), Vector3(x - hx, 0.16, 0.0),
	]), ink)
	pen.face(PackedVector3Array([
		Vector3(x + hx, 0.0, 0.0), Vector3(x + hx, 0.16, 0.0),
		Vector3(x + hx, high + 0.16, deep), Vector3(x + hx, 0.0, deep),
	]), ink)
	pen.face(PackedVector3Array([
		Vector3(x - hx, high + 0.16, deep), Vector3(x + hx, high + 0.16, deep),
		Vector3(x + hx, 0.16, 0.0), Vector3(x - hx, 0.16, 0.0),
	]), I.TRIM)
