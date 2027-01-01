extends RefCounted
## A grassy top that drops to a rock face on +Z.

const PALETTE: Material = preload("res://game/look/mesosphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var half_w: float = rng.randf_range(1.6, 2.4)
	var half_d: float = rng.randf_range(1.1, 1.7)
	var drop: float = rng.randf_range(1.4, 2.2)
	var lip: float = rng.randf_range(0.18, 0.38)
	var back: float = -half_d
	var rim: float = half_d * 0.15
	var face_z: float = half_d
	# Top deck, clockwise from +Y.
	pen.face(PackedVector3Array([
		Vector3(-half_w, lip, back),
		Vector3(-half_w, lip, rim),
		Vector3(half_w, lip, rim),
		Vector3(half_w, lip, back),
	]), I.GLOW)
	# Underside of the deck.
	pen.face(PackedVector3Array([
		Vector3(-half_w, 0.0, back),
		Vector3(half_w, 0.0, back),
		Vector3(half_w, 0.0, rim),
		Vector3(-half_w, 0.0, rim),
	]), I.DARK)
	# Back and sides of the deck.
	pen.face(PackedVector3Array([
		Vector3(-half_w, 0.0, back),
		Vector3(-half_w, lip, back),
		Vector3(half_w, lip, back),
		Vector3(half_w, 0.0, back),
	]), I.BASE)
	pen.face(PackedVector3Array([
		Vector3(-half_w, 0.0, back),
		Vector3(-half_w, 0.0, rim),
		Vector3(-half_w, lip, rim),
		Vector3(-half_w, lip, back),
	]), I.BASE)
	pen.face(PackedVector3Array([
		Vector3(half_w, 0.0, back),
		Vector3(half_w, lip, back),
		Vector3(half_w, lip, rim),
		Vector3(half_w, 0.0, rim),
	]), I.BASE)
	# Cliff face dropping toward +Z.
	pen.face(PackedVector3Array([
		Vector3(-half_w, lip, rim),
		Vector3(-half_w, -drop, face_z),
		Vector3(half_w, -drop, face_z),
		Vector3(half_w, lip, rim),
	]), I.DARK)
	pen.face(PackedVector3Array([
		Vector3(-half_w, 0.0, rim),
		Vector3(half_w, 0.0, rim),
		Vector3(half_w, -drop, face_z),
		Vector3(-half_w, -drop, face_z),
	]), I.BASE)
	# Cliff sides.
	pen.face(PackedVector3Array([
		Vector3(-half_w, lip, rim),
		Vector3(-half_w, 0.0, rim),
		Vector3(-half_w, -drop, face_z),
	]), I.BASE)
	pen.face(PackedVector3Array([
		Vector3(half_w, lip, rim),
		Vector3(half_w, -drop, face_z),
		Vector3(half_w, 0.0, rim),
	]), I.BASE)
	# Foot of the cliff.
	pen.face(PackedVector3Array([
		Vector3(-half_w, -drop, face_z),
		Vector3(-half_w, -drop, face_z + 0.35),
		Vector3(half_w, -drop, face_z + 0.35),
		Vector3(half_w, -drop, face_z),
	]), I.TRIM)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "CliffEdge"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, lip + 0.02, rim * 0.4)
	body.add_child(hook)
	return body
