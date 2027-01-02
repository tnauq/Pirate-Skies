extends RefCounted
## A foundry shed with a pitched roof and open front. Seed changes width and roof pitch.

const PALETTE: Material = preload("res://game/look/surface.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var width: float = rng.randf_range(2.4, 3.6)
	var depth: float = rng.randf_range(1.8, 2.6)
	var wall_h: float = rng.randf_range(1.6, 2.2)
	var roof_h: float = rng.randf_range(0.6, 1.1)
	var half_w: float = width * 0.5
	var half_d: float = depth * 0.5
	# Floor
	pen.face([
		Vector3(-half_w, 0.0, -half_d), Vector3(half_w, 0.0, -half_d),
		Vector3(half_w, 0.0, half_d), Vector3(-half_w, 0.0, half_d)
	], I.DARK)
	# Back wall
	pen.face([
		Vector3(-half_w, 0.0, -half_d), Vector3(-half_w, wall_h, -half_d),
		Vector3(half_w, wall_h, -half_d), Vector3(half_w, 0.0, -half_d)
	], I.BASE)
	# Left wall
	pen.face([
		Vector3(-half_w, 0.0, -half_d), Vector3(-half_w, 0.0, half_d),
		Vector3(-half_w, wall_h, half_d), Vector3(-half_w, wall_h, -half_d)
	], I.BASE)
	# Right wall
	pen.face([
		Vector3(half_w, 0.0, half_d), Vector3(half_w, 0.0, -half_d),
		Vector3(half_w, wall_h, -half_d), Vector3(half_w, wall_h, half_d)
	], I.BASE)
	# Roof left
	pen.face([
		Vector3(-half_w, wall_h, -half_d), Vector3(-half_w, wall_h, half_d),
		Vector3(0.0, wall_h + roof_h, half_d), Vector3(0.0, wall_h + roof_h, -half_d)
	], I.TRIM)
	# Roof right
	pen.face([
		Vector3(half_w, wall_h, half_d), Vector3(half_w, wall_h, -half_d),
		Vector3(0.0, wall_h + roof_h, -half_d), Vector3(0.0, wall_h + roof_h, half_d)
	], I.TRIM)
	# Front gable
	pen.face([
		Vector3(-half_w, wall_h, half_d), Vector3(half_w, wall_h, half_d),
		Vector3(0.0, wall_h + roof_h, half_d)
	], I.BASE)
	# Back gable
	pen.face([
		Vector3(half_w, wall_h, -half_d), Vector3(-half_w, wall_h, -half_d),
		Vector3(0.0, wall_h + roof_h, -half_d)
	], I.BASE)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "FoundryShed"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, wall_h + roof_h * 0.5, 0.0)
	body.add_child(hook)
	return body
