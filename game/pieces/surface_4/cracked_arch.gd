extends RefCounted
## A basalt arch split by a crack down the keystone. Seed changes span and height.

const PALETTE: Material = preload("res://game/look/surface.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var half: float = 1.15 + float(seed) * 0.16
	var thick: float = 0.28 + float(seed) * 0.03
	var tall: float = 1.7 + float(seed) * 0.18
	var rise: float = 0.55 + float(seed) * 0.06
	var crack: float = 0.08 + float(seed) * 0.015
	var lean: float = rng.randf_range(-0.04, 0.04)
	_leg(pen, -half, thick, tall, lean)
	_leg(pen, half, thick, tall, -lean)
	_half_span(pen, -half, -crack, thick, tall, rise, true)
	_half_span(pen, crack, half, thick, tall, rise, false)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "CrackedArch"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(-crack - thick * 0.2, tall + rise + 0.02, 0.0)
	body.add_child(hook)
	return body


func _leg(pen: LowPoly, x: float, thick: float, tall: float, lean: float) -> void:
	var hx: float = thick
	var hz: float = thick * 0.85
	var bottom := PackedVector3Array([
		Vector3(x - hx, 0.0, -hz),
		Vector3(x + hx, 0.0, -hz),
		Vector3(x + hx, 0.0, hz),
		Vector3(x - hx, 0.0, hz),
	])
	var top := PackedVector3Array([
		Vector3(x - hx + lean, tall, -hz),
		Vector3(x + hx + lean, tall, -hz),
		Vector3(x + hx + lean, tall, hz),
		Vector3(x - hx + lean, tall, hz),
	])
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(bottom, top, I.BASE)


func _half_span(pen: LowPoly, x0: float, x1: float, thick: float, tall: float, rise: float, left: bool) -> void:
	var hz: float = thick * 0.85
	var mid_x: float = (x0 + x1) * 0.5
	var ink: LowPoly.Ink = I.TRIM if left else I.LIGHT
	var soffit := PackedVector3Array([
		Vector3(x0, tall, -hz),
		Vector3(x1, tall, -hz),
		Vector3(x1, tall, hz),
		Vector3(x0, tall, hz),
	])
	var crown := PackedVector3Array([
		Vector3(x0, tall + rise * 0.55, -hz),
		Vector3(mid_x, tall + rise, -hz),
		Vector3(x1, tall + rise * (0.7 if left else 0.45), -hz),
		Vector3(x1, tall + rise * (0.7 if left else 0.45), hz),
		Vector3(mid_x, tall + rise, hz),
		Vector3(x0, tall + rise * 0.55, hz),
	])
	pen.face(soffit, I.DARK)
	pen.band(
		PackedVector3Array([soffit[0], soffit[1], soffit[2], soffit[3]]),
		PackedVector3Array([crown[0], crown[2], crown[3], crown[5]]),
		ink
	)
	pen.face(PackedVector3Array([crown[0], crown[1], crown[2], crown[3], crown[4], crown[5]]), I.BASE)
	# Crack face on the inner end.
	var end_x: float = x1 if left else x0
	var end_y: float = tall + rise * (0.7 if left else 0.45)
	if left:
		pen.face(PackedVector3Array([
			Vector3(end_x, tall, -hz),
			Vector3(end_x, end_y, -hz),
			Vector3(end_x, end_y, hz),
			Vector3(end_x, tall, hz),
		]), I.GLOW)
	else:
		pen.face(PackedVector3Array([
			Vector3(end_x, tall, -hz),
			Vector3(end_x, tall, hz),
			Vector3(end_x, end_y, hz),
			Vector3(end_x, end_y, -hz),
		]), I.GLOW)
