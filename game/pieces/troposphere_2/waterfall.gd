extends RefCounted
## A short cliff with a water sheet. Seed changes width and drop.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var half_w: float = rng.randf_range(0.9, 1.4)
	var deep: float = rng.randf_range(0.7, 1.1)
	var drop: float = rng.randf_range(1.6, 2.4)
	var lip: float = rng.randf_range(0.16, 0.28)
	pen.face(PackedVector3Array([
		Vector3(-half_w, lip, -deep),
		Vector3(-half_w, lip, 0.1),
		Vector3(half_w, lip, 0.1),
		Vector3(half_w, lip, -deep),
	]), I.BASE)
	pen.face(PackedVector3Array([
		Vector3(-half_w, 0.0, -deep),
		Vector3(half_w, 0.0, -deep),
		Vector3(half_w, 0.0, 0.1),
		Vector3(-half_w, 0.0, 0.1),
	]), I.DARK)
	pen.face(PackedVector3Array([
		Vector3(-half_w, 0.0, -deep),
		Vector3(-half_w, lip, -deep),
		Vector3(half_w, lip, -deep),
		Vector3(half_w, 0.0, -deep),
	]), I.BASE)
	pen.face(PackedVector3Array([
		Vector3(-half_w, lip, 0.1),
		Vector3(-half_w, -drop, 0.35),
		Vector3(half_w, -drop, 0.35),
		Vector3(half_w, lip, 0.1),
	]), I.DARK)
	pen.face(PackedVector3Array([
		Vector3(-half_w, 0.0, 0.1),
		Vector3(half_w, 0.0, 0.1),
		Vector3(half_w, -drop, 0.35),
		Vector3(-half_w, -drop, 0.35),
	]), I.BASE)
	var inset: float = rng.randf_range(0.18, 0.32)
	pen.face(PackedVector3Array([
		Vector3(-half_w + inset, lip - 0.02, 0.12),
		Vector3(-half_w + inset, -drop + 0.08, 0.38),
		Vector3(half_w - inset, -drop + 0.08, 0.38),
		Vector3(half_w - inset, lip - 0.02, 0.12),
	]), I.GLOW)
	pen.face(PackedVector3Array([
		Vector3(-half_w, -drop, 0.35),
		Vector3(-half_w, -drop, 0.35 + 0.7),
		Vector3(half_w, -drop, 0.35 + 0.7),
		Vector3(half_w, -drop, 0.35),
	]), I.LIGHT)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Waterfall"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, lip + 0.02, -deep * 0.3)
	body.add_child(hook)
	return body
