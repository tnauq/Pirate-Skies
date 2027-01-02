extends RefCounted
## A steampunk telescope on a pedestal. Seed changes length, angle, thickness and mount height.

const PALETTE: Material = preload("res://game/look/space.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var segments: int = 6 + int(seed % 3)
	var mount_h: float = 1.2 + float(seed) * 0.15 + rng.randf_range(-0.1, 0.2)
	var tube_len: float = 2.4 + rng.randf_range(0.0, 0.8)
	var tube_r: float = 0.28 + rng.randf_range(-0.04, 0.06)
	var angle: float = rng.randf_range(15.0, 55.0) # degrees from horizontal
	var lean: float = rng.randf_range(-0.1, 0.1)
	# pedestal base
	var base_r: float = 0.6 + rng.randf_range(0.0, 0.2)
	var base_bottom := PackedVector3Array()
	var base_top := PackedVector3Array()
	for i: int in segments:
		var t: float = TAU * float(i) / float(segments)
		base_bottom.append(Vector3(cos(t) * base_r, 0.0, sin(t) * base_r))
		base_top.append(Vector3(cos(t) * base_r * 0.7 + lean, mount_h, sin(t) * base_r * 0.7))
	var under := base_bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(base_bottom, base_top, I.BASE)
	pen.face(base_top, I.TRIM)
	# tube
	var rad := deg_to_rad(angle)
	var dir := Vector3(sin(rad), cos(rad), 0.0).normalized()
	var start := Vector3(lean, mount_h, 0.0)
	var tube_start := PackedVector3Array()
	var tube_end := PackedVector3Array()
	var ortho := dir.cross(Vector3.UP).normalized()
	if ortho.is_zero_approx():
		ortho = Vector3.RIGHT
	var up := dir.cross(ortho).normalized()
	for i: int in segments:
		var t: float = TAU * float(i) / float(segments)
		var off: Vector3 = (ortho * cos(t) + up * sin(t)) * tube_r
		tube_start.append(start + off)
		tube_end.append(start + dir * tube_len + off * rng.randf_range(0.85, 1.1))
	pen.band(tube_start, tube_end, I.LIGHT)
	# end caps
	var end_cap := tube_end.duplicate()
	end_cap.reverse()
	pen.face(end_cap, I.GLOW)
	var start_cap := tube_start.duplicate()
	start_cap.reverse()
	pen.face(start_cap, I.DARK)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "Telescope"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = start + dir * tube_len * 0.5
	body.add_child(hook)
	return body
