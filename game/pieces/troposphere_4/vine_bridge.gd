extends RefCounted
## A sagging vine bridge between two living posts.

const PALETTE: Material = preload("res://game/look/troposphere.tres")
const I := LowPoly.Ink


func build(seed: int) -> StaticBody3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pen := LowPoly.new()
	var span: float = rng.randf_range(2.6, 3.6)
	var post_h: float = rng.randf_range(1.35, 1.85)
	var sag: float = rng.randf_range(0.18, 0.38)
	_post(pen, Vector3(-span * 0.5, 0.0, 0.0), post_h, rng)
	_post(pen, Vector3(span * 0.5, 0.0, 0.0), post_h, rng)
	var planks: int = 5 + int(seed % 2)
	for n: int in planks:
		var t: float = float(n) / float(planks - 1)
		var x: float = lerpf(-span * 0.5 + 0.18, span * 0.5 - 0.18, t)
		var y: float = post_h * 0.55 - sin(t * PI) * sag
		var wobble: float = rng.randf_range(-0.06, 0.06)
		_plank(pen, Vector3(x, y, wobble), rng.randf_range(0.42, 0.55), rng.randf_range(0.16, 0.24))
	_vine(pen, -span * 0.5, span * 0.5, post_h * 0.92, sag * 0.7, -0.28)
	_vine(pen, -span * 0.5, span * 0.5, post_h * 0.92, sag * 0.7, 0.28)
	var body: StaticBody3D = pen.build(PALETTE)
	body.name = "VineBridge"
	var hook := Marker3D.new()
	hook.name = "Hook"
	hook.position = Vector3(span * 0.5, post_h + 0.08, 0.0)
	body.add_child(hook)
	return body


func _post(pen: LowPoly, at: Vector3, height: float, rng: RandomNumberGenerator) -> void:
	var sides: int = 6
	var r0: float = rng.randf_range(0.14, 0.2)
	var r1: float = r0 * rng.randf_range(0.7, 0.85)
	var bottom := PackedVector3Array()
	var top := PackedVector3Array()
	for i: int in sides:
		var a: float = TAU * float(i) / float(sides)
		var wobble: float = rng.randf_range(0.88, 1.1)
		bottom.append(at + Vector3(cos(a) * r0 * wobble, 0.0, sin(a) * r0 * wobble))
		top.append(at + Vector3(cos(a) * r1 * wobble, height, sin(a) * r1 * wobble))
	var under := bottom.duplicate()
	under.reverse()
	pen.face(under, I.DARK)
	pen.band(bottom, top, I.BASE)
	pen.face(top, I.DARK)
	var leaf_r: float = rng.randf_range(0.28, 0.42)
	var crown := PackedVector3Array()
	for i: int in 6:
		var a: float = TAU * float(i) / 6.0
		crown.append(at + Vector3(cos(a) * leaf_r, height + 0.06, sin(a) * leaf_r))
	pen.face(crown, I.TRIM)


func _plank(pen: LowPoly, at: Vector3, width: float, depth: float) -> void:
	var hx: float = depth * 0.5
	var hz: float = width * 0.5
	var y0: float = at.y
	var y1: float = at.y + 0.07
	pen.face(PackedVector3Array([
		Vector3(at.x - hx, y1, at.z - hz), Vector3(at.x - hx, y1, at.z + hz),
		Vector3(at.x + hx, y1, at.z + hz), Vector3(at.x + hx, y1, at.z - hz),
	]), I.BASE)
	pen.face(PackedVector3Array([
		Vector3(at.x - hx, y0, at.z - hz), Vector3(at.x + hx, y0, at.z - hz),
		Vector3(at.x + hx, y0, at.z + hz), Vector3(at.x - hx, y0, at.z + hz),
	]), I.DARK)


func _vine(pen: LowPoly, x0: float, x1: float, y: float, sag: float, z: float) -> void:
	var segs: int = 5
	var prev := Vector3(x0, y, z)
	for n: int in range(1, segs + 1):
		var t: float = float(n) / float(segs)
		var nxt := Vector3(lerpf(x0, x1, t), y - sin(t * PI) * sag, z)
		pen.face(PackedVector3Array([
			prev + Vector3(0.0, 0.03, 0.03), nxt + Vector3(0.0, 0.03, 0.03),
			nxt + Vector3(0.0, -0.03, -0.03), prev + Vector3(0.0, -0.03, -0.03),
		]), I.GLOW)
		prev = nxt
