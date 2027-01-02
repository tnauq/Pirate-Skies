extends RefCounted
## A flat chain dock for mooring. Seed changes length and post height.

const PALETTE: Material = preload("res://game/look/surface.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var length: float = rng.randf_range(4.0, 6.5)
	var width: float = rng.randf_range(1.8, 2.6)
	var thick: float = rng.randf_range(0.25, 0.45)
	var post_h: float = rng.randf_range(0.8, 1.4)
	var half_l: float = length * 0.5
	var half_w: float = width * 0.5
	# Top deck
	pen.face(PackedVector3Array([
		Vector3(-half_l, thick, -half_w),
		Vector3(half_l, thick, -half_w),
		Vector3(half_l, thick, half_w),
		Vector3(-half_l, thick, half_w),
	]), I.BASE)
	# Bottom
	pen.face(PackedVector3Array([
		Vector3(-half_l, 0.0, half_w),
		Vector3(half_l, 0.0, half_w),
		Vector3(half_l, 0.0, -half_w),
		Vector3(-half_l, 0.0, -half_w),
	]), I.DARK)
	# Long sides
	pen.face(PackedVector3Array([
		Vector3(-half_l, 0.0, -half_w),
		Vector3(half_l, 0.0, -half_w),
		Vector3(half_l, thick, -half_w),
		Vector3(-half_l, thick, -half_w),
	]), I.TRIM)
	pen.face(PackedVector3Array([
		Vector3(half_l, 0.0, half_w),
		Vector3(-half_l, 0.0, half_w),
		Vector3(-half_l, thick, half_w),
		Vector3(half_l, thick, half_w),
	]), I.TRIM)
	# Short ends
	pen.face(PackedVector3Array([
		Vector3(-half_l, 0.0, half_w),
		Vector3(-half_l, 0.0, -half_w),
		Vector3(-half_l, thick, -half_w),
		Vector3(-half_l, thick, half_w),
	]), I.LIGHT)
	pen.face(PackedVector3Array([
		Vector3(half_l, 0.0, -half_w),
		Vector3(half_l, 0.0, half_w),
		Vector3(half_l, thick, half_w),
		Vector3(half_l, thick, -half_w),
	]), I.LIGHT)
	# Four corner posts
	var posts: Array[Vector3] = [
		Vector3(-half_l + 0.3, thick, -half_w + 0.3),
		Vector3(half_l - 0.3, thick, -half_w + 0.3),
		Vector3(half_l - 0.3, thick, half_w - 0.3),
		Vector3(-half_l + 0.3, thick, half_w - 0.3),
	]
	for p: Vector3 in posts:
		_post(pen, p, post_h, 0.12)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "ChainDock"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(0.0, thick + 0.05, 0.0)
	body.add_child(hook)
	return body


func _post(pen: LowPoly, base: Vector3, height: float, size: float) -> void:
	var s: float = size
	var top_y: float = base.y + height
	# Front
	pen.face(PackedVector3Array([
		base + Vector3(-s, 0.0, -s),
		base + Vector3(s, 0.0, -s),
		base + Vector3(s, height, -s),
		base + Vector3(-s, height, -s),
	]), I.DARK)
	# Back
	pen.face(PackedVector3Array([
		base + Vector3(s, 0.0, s),
		base + Vector3(-s, 0.0, s),
		base + Vector3(-s, height, s),
		base + Vector3(s, height, s),
	]), I.DARK)
	# Left
	pen.face(PackedVector3Array([
		base + Vector3(-s, 0.0, s),
		base + Vector3(-s, 0.0, -s),
		base + Vector3(-s, height, -s),
		base + Vector3(-s, height, s),
	]), I.BASE)
	# Right
	pen.face(PackedVector3Array([
		base + Vector3(s, 0.0, -s),
		base + Vector3(s, 0.0, s),
		base + Vector3(s, height, s),
		base + Vector3(s, height, -s),
	]), I.BASE)
	# Top
	pen.face(PackedVector3Array([
		base + Vector3(-s, height, -s),
		base + Vector3(s, height, -s),
		base + Vector3(s, height, s),
		base + Vector3(-s, height, s),
	]), I.GLOW)
