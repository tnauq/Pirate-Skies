extends RefCounted
## A sturdy anchor post with a base and a ring. Seed changes height, thickness and lean.

const PALETTE: Material = preload("res://game/look/space.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var segments: int = 6 + int(seed % 2)
	var height: float = 2.0 + float(seed) * 0.2 + rng.randf_range(-0.2, 0.3)
	var radius: float = 0.18 + rng.randf_range(0.0, 0.06)
	var base_r: float = 0.55 + rng.randf_range(0.0, 0.15)
	var lean: float = rng.randf_range(-0.12, 0.12)
	# base plate
	var base_bottom := PackedVector3Array()
	var base_top := PackedVector3Array()
	for i: int in segments:
		var t: float = TAU * float(i) / float(segments)
		base_bottom.append(Vector3(cos(t) * base_r, 0.0, sin(t) * base_r))
		base_top.append(Vector3(cos(t) * base_r * 0.85, 0.25, sin(t) * base_r * 0.85))
	var under := base_bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(base_bottom, base_top, I.BASE)
	pen.face(base_top, I.TRIM)
	# post
	var post_bottom := PackedVector3Array()
	var post_top := PackedVector3Array()
	for i: int in segments:
		var t: float = TAU * float(i) / float(segments)
		var wobble: float = rng.randf_range(0.9, 1.1)
		post_bottom.append(Vector3(cos(t) * radius * wobble, 0.25, sin(t) * radius * wobble))
		post_top.append(Vector3(cos(t) * radius * wobble + lean, height, sin(t) * radius * wobble))
	pen.band(post_bottom, post_top, I.LIGHT)
	pen.face(post_top, I.GLOW)
	# simple ring at top (two rings)
	var ring_r: float = radius * 2.2
	var ring_bottom := PackedVector3Array()
	var ring_top := PackedVector3Array()
	for i: int in segments:
		var t: float = TAU * float(i) / float(segments)
		var off: Vector3 = Vector3(cos(t) * ring_r, 0.0, sin(t) * ring_r)
		ring_bottom.append(Vector3(lean, height - 0.15, 0.0) + off)
		ring_top.append(Vector3(lean, height + 0.05, 0.0) + off)
	pen.band(ring_bottom, ring_top, I.TRIM)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "AnchorPost"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(lean, height + 0.02, 0.0)
	body.add_child(hook)
	return body
