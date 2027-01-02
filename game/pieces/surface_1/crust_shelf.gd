extends RefCounted
## A cracked lava crust shelf. Seed changes width, thickness and the bite.

const PALETTE: Material = preload("res://game/look/surface.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var half_w: float = 1.4 + float(seed) * 0.18
	var half_d: float = 0.85 + float(seed) * 0.08
	var thick: float = 0.28 + float(seed) * 0.04
	var bite: float = 0.18 + float(seed) * 0.05
	var lift: float = rng.randf_range(0.02, 0.1)
	var top := PackedVector3Array([
		Vector3(-half_w, lift, -half_d),
		Vector3(half_w * 0.35, lift + 0.04, -half_d - bite),
		Vector3(half_w, lift, -half_d * 0.2),
		Vector3(half_w * 0.7, lift + 0.02, half_d),
		Vector3(-half_w * 0.2, lift, half_d + bite * 0.4),
		Vector3(-half_w, lift + 0.03, half_d * 0.25),
	])
	var bottom := PackedVector3Array()
	for p: Vector3 in top:
		bottom.append(Vector3(p.x * 0.92, -thick, p.z * 0.92))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(bottom, top, I.TRIM)
	pen.face(top, I.BASE)
	var lip := PackedVector3Array()
	for p: Vector3 in top:
		lip.append(p + Vector3(0.0, 0.06 + float(seed) * 0.01, 0.0))
	pen.band(top, lip, I.LIGHT)
	pen.face(lip, I.GLOW)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "CrustShelf"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, lift + 0.08 + float(seed) * 0.01, 0.0)
	body.add_child(hook)
	return body
