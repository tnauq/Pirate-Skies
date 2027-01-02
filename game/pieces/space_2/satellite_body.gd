extends RefCounted
## A boxy satellite body with an antenna. Seed changes size and antenna angle.

const PALETTE: Material = preload("res://game/look/space.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var half: float = 0.8 + float(seed) * 0.05
	var height: float = 0.6 + float(seed) * 0.04
	var ant_len: float = 0.4 + rng.randf_range(0.0, 0.3)
	var ant_ang: float = rng.randf_range(-0.3, 0.3)
	# Main box top
	pen.face(PackedVector3Array([
		Vector3(-half, height, -half),
		Vector3(half, height, -half),
		Vector3(half, height, half),
		Vector3(-half, height, half),
	]), I.BASE)
	# Bottom
	pen.face(PackedVector3Array([
		Vector3(-half, 0.0, -half),
		Vector3(-half, 0.0, half),
		Vector3(half, 0.0, half),
		Vector3(half, 0.0, -half),
	]), I.DARK)
	# Sides
	pen.face(PackedVector3Array([
		Vector3(-half, 0.0, -half),
		Vector3(-half, height, -half),
		Vector3(half, height, -half),
		Vector3(half, 0.0, -half),
	]), I.TRIM)
	pen.face(PackedVector3Array([
		Vector3(half, 0.0, -half),
		Vector3(half, height, -half),
		Vector3(half, height, half),
		Vector3(half, 0.0, half),
	]), I.TRIM)
	pen.face(PackedVector3Array([
		Vector3(half, 0.0, half),
		Vector3(half, height, half),
		Vector3(-half, height, half),
		Vector3(-half, 0.0, half),
	]), I.TRIM)
	pen.face(PackedVector3Array([
		Vector3(-half, 0.0, half),
		Vector3(-half, height, half),
		Vector3(-half, height, -half),
		Vector3(-half, 0.0, -half),
	]), I.TRIM)
	# Antenna
	var base := Vector3(0.0, height, 0.0)
	var tip := base + Vector3(sin(ant_ang) * ant_len, ant_len * 0.3, cos(ant_ang) * ant_len)
	pen.face(PackedVector3Array([
		base + Vector3(-0.05, 0.0, -0.05),
		base + Vector3(0.05, 0.0, -0.05),
		tip,
	]), I.GLOW)
	pen.face(PackedVector3Array([
		base + Vector3(0.05, 0.0, -0.05),
		base + Vector3(0.05, 0.0, 0.05),
		tip,
	]), I.GLOW)
	pen.face(PackedVector3Array([
		base + Vector3(0.05, 0.0, 0.05),
		base + Vector3(-0.05, 0.0, 0.05),
		tip,
	]), I.GLOW)
	pen.face(PackedVector3Array([
		base + Vector3(-0.05, 0.0, 0.05),
		base + Vector3(-0.05, 0.0, -0.05),
		tip,
	]), I.GLOW)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "SatelliteBody"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, height + 0.02, 0.0)
	body.add_child(hook)
	return body
