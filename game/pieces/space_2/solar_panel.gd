extends RefCounted
## A flat solar panel. Seed changes size and slight tilt. Not solid.

const PALETTE: Material = preload("res://game/look/space.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var half_w: float = 1.2 + float(seed) * 0.1
	var half_h: float = 0.6 + float(seed) * 0.05
	var thick: float = 0.04
	var tilt: float = rng.randf_range(-0.15, 0.15)
	# Front face
	pen.face(PackedVector3Array([
		Vector3(-half_w, -half_h, 0.0),
		Vector3(half_w, -half_h, 0.0),
		Vector3(half_w, half_h, tilt),
		Vector3(-half_w, half_h, tilt),
	]), I.BASE)
	# Back face
	pen.face(PackedVector3Array([
		Vector3(-half_w, -half_h, -thick),
		Vector3(-half_w, half_h, -thick + tilt),
		Vector3(half_w, half_h, -thick + tilt),
		Vector3(half_w, -half_h, -thick),
	]), I.DARK)
	# Edges
	pen.face(PackedVector3Array([
		Vector3(-half_w, -half_h, -thick),
		Vector3(-half_w, -half_h, 0.0),
		Vector3(half_w, -half_h, 0.0),
		Vector3(half_w, -half_h, -thick),
	]), I.TRIM)
	pen.face(PackedVector3Array([
		Vector3(half_w, -half_h, -thick),
		Vector3(half_w, -half_h, 0.0),
		Vector3(half_w, half_h, tilt),
		Vector3(half_w, half_h, -thick + tilt),
	]), I.TRIM)
	pen.face(PackedVector3Array([
		Vector3(half_w, half_h, -thick + tilt),
		Vector3(half_w, half_h, tilt),
		Vector3(-half_w, half_h, tilt),
		Vector3(-half_w, half_h, -thick + tilt),
	]), I.TRIM)
	pen.face(PackedVector3Array([
		Vector3(-half_w, half_h, -thick + tilt),
		Vector3(-half_w, half_h, tilt),
		Vector3(-half_w, -half_h, 0.0),
		Vector3(-half_w, -half_h, -thick),
	]), I.TRIM)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "SolarPanel"
	return body
