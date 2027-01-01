class_name MeteorShower
extends Node3D
## Where and when each meteor falls, the glowing trail, and metal from a fresh impact.

const GLOW_SECONDS := 2.0
const FRESH_SECONDS := 20.0
const COUNT := 8
const TRAIL_METERS := 420.0
const TRAIL_WIDTH := 12.0
const GLOW_RADIUS := 16.0
const SKY := Color("0b1020")
const TRAIL_INK := Color("fff4a8")
const HEAD_INK := Color("ffe07a")
const GLOW_INK := Color("ffb347")
const METAL_INK := Color("c9d6e4")

class Strike:
	var origin: Vector3 = Vector3.ZERO
	var impact: Vector3 = Vector3.ZERO
	var glow_at: float = 0.0
	var hit_at: float = 0.0
	var metal: int = 1
	var taken: bool = false


var strikes: Array[Strike] = []
var clock: float = 0.0

var _trail: MeshInstance3D
var _marks: MeshInstance3D
var _paint := StandardMaterial3D.new()
var _planned: int = 0


func _ready() -> void:
	_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	_paint.vertex_color_use_as_albedo = true
	_paint.vertex_color_is_srgb = true
	_trail = MeshInstance3D.new()
	_trail.name = "Trail"
	_trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_trail.material_override = _paint
	add_child(_trail)
	_marks = MeshInstance3D.new()
	_marks.name = "Marks"
	_marks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_marks.material_override = _paint
	add_child(_marks)
	if strikes.is_empty():
		plan(17)
	_redraw()


func plan(seed: int) -> void:
	strikes.clear()
	clock = 0.0
	_planned = seed
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var mid := Vector3(rng.randf_range(-40.0, 40.0), 0.0, rng.randf_range(-40.0, 40.0))
	var incoming := Vector3(rng.randf_range(-0.35, 0.35), -1.0, rng.randf_range(-0.55, -0.15)).normalized()
	for i: int in COUNT:
		var strike := Strike.new()
		var scatter := Vector3(rng.randf_range(-90.0, 90.0), 0.0, rng.randf_range(-70.0, 70.0))
		strike.impact = mid + scatter
		strike.impact.y = rng.randf_range(0.0, 18.0)
		strike.origin = strike.impact - incoming * TRAIL_METERS
		strike.glow_at = rng.randf_range(0.2, 6.0)
		strike.hit_at = strike.glow_at + GLOW_SECONDS + rng.randf_range(0.25, 1.8)
		strike.metal = rng.randi_range(1, 4)
		strikes.append(strike)
	if is_inside_tree():
		_redraw()


func advance(dt: float) -> void:
	if dt <= 0.0:
		return
	clock += dt
	if is_inside_tree():
		_redraw()


func _physics_process(delta: float) -> void:
	advance(delta)


func glowing(index: int) -> bool:
	if index < 0 or index >= strikes.size():
		return false
	var strike: Strike = strikes[index]
	return clock + 0.0001 >= strike.glow_at and clock < strike.hit_at


func fallen(index: int) -> bool:
	if index < 0 or index >= strikes.size():
		return false
	return clock + 0.0001 >= strikes[index].hit_at


func all_fallen() -> bool:
	for i: int in strikes.size():
		if not fallen(i):
			return false
	return strikes.size() > 0


func metal_left(index: int) -> int:
	if index < 0 or index >= strikes.size():
		return 0
	var strike: Strike = strikes[index]
	if strike.taken or not fallen(index):
		return 0
	if clock > strike.hit_at + FRESH_SECONDS:
		return 0
	return strike.metal


func salvage(index: int) -> int:
	var chunk: int = metal_left(index)
	if chunk > 0:
		strikes[index].taken = true
	return chunk


func center() -> Vector3:
	if strikes.is_empty():
		return Vector3.ZERO
	var sum := Vector3.ZERO
	for strike: Strike in strikes:
		sum += strike.impact
	return sum / float(strikes.size())


func head(index: int) -> Vector3:
	var strike: Strike = strikes[index]
	if clock < strike.glow_at:
		return strike.origin
	if clock >= strike.hit_at:
		return strike.impact
	var span: float = strike.hit_at - strike.glow_at
	var t: float = clampf((clock - strike.glow_at) / span, 0.0, 1.0)
	return strike.origin.lerp(strike.impact, t)


func fingerprint() -> String:
	var parts: PackedStringArray = PackedStringArray()
	parts.append("%d:%d" % [_planned, strikes.size()])
	for strike: Strike in strikes:
		parts.append("%.4f,%.4f,%.4f|%.4f,%.4f,%.4f|%.4f|%.4f|%d" % [
			strike.origin.x, strike.origin.y, strike.origin.z,
			strike.impact.x, strike.impact.y, strike.impact.z,
			strike.glow_at, strike.hit_at, strike.metal,
		])
	return ",".join(parts)


func picture(eye: Vector3, look: Vector3, width: int, height: int, fov_deg: float = 40.0) -> Image:
	var img := Image.create(width, height, false, Image.FORMAT_RGBA8)
	img.fill(SKY)
	var forward: Vector3 = (look - eye).normalized()
	var right: Vector3 = forward.cross(Vector3.UP)
	if right.length_squared() < 0.0001:
		right = forward.cross(Vector3.FORWARD)
	right = right.normalized()
	var up: Vector3 = right.cross(forward).normalized()
	var focus: float = (float(height) * 0.5) / tan(deg_to_rad(fov_deg) * 0.5)
	for i: int in strikes.size():
		if not glowing(i) and not fallen(i):
			continue
		var tip: Vector3 = head(i)
		if glowing(i) or clock <= strikes[i].hit_at + 0.35:
			_stroke(img, eye, forward, right, up, focus, strikes[i].origin, tip, TRAIL_WIDTH, TRAIL_INK)
			_blob(img, eye, forward, right, up, focus, tip, TRAIL_WIDTH * 0.7, HEAD_INK)
		if glowing(i) or metal_left(i) > 0:
			_blob(img, eye, forward, right, up, focus, strikes[i].impact, GLOW_RADIUS, GLOW_INK)
		if metal_left(i) > 0:
			_blob(img, eye, forward, right, up, focus, strikes[i].impact + Vector3.UP * 2.0, 4.0, METAL_INK)
	return img


func _redraw() -> void:
	if _trail == null:
		return
	var ribbons := SurfaceTool.new()
	ribbons.begin(Mesh.PRIMITIVE_TRIANGLES)
	var marks := SurfaceTool.new()
	marks.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in strikes.size():
		if glowing(i) or (fallen(i) and clock <= strikes[i].hit_at + 0.35):
			_ribbon(ribbons, strikes[i].origin, head(i), TRAIL_WIDTH, TRAIL_INK)
			_disc(ribbons, head(i), TRAIL_WIDTH * 0.55, HEAD_INK)
		if glowing(i) or metal_left(i) > 0:
			_disc(marks, strikes[i].impact + Vector3.UP * 0.4, GLOW_RADIUS, GLOW_INK)
		if metal_left(i) > 0:
			_disc(marks, strikes[i].impact + Vector3.UP * 2.2, 3.4, METAL_INK)
	_trail.mesh = ribbons.commit()
	_marks.mesh = marks.commit()
	_trail.visible = true
	_marks.visible = true


func _ribbon(st: SurfaceTool, a: Vector3, b: Vector3, width: float, ink: Color) -> void:
	var along: Vector3 = b - a
	if along.length_squared() < 0.01:
		return
	var side: Vector3 = along.cross(Vector3.UP)
	if side.length_squared() < 0.01:
		side = along.cross(Vector3.RIGHT)
	side = side.normalized() * (width * 0.5)
	_tri(st, a - side, a + side, b + side, ink)
	_tri(st, b + side, b - side, a - side, ink)
	var lift: Vector3 = Vector3.UP * (width * 0.35)
	_tri(st, a + lift, b + lift, b + side, Color(ink.r, ink.g * 0.82, ink.b * 0.35, 1.0))
	_tri(st, a + lift, b + side, a + side, Color(ink.r, ink.g * 0.82, ink.b * 0.35, 1.0))


func _disc(st: SurfaceTool, at: Vector3, radius: float, ink: Color) -> void:
	var last: Vector3 = at + Vector3.RIGHT * radius
	for i: int in 12:
		var next: Vector3 = at + Vector3.RIGHT.rotated(Vector3.UP, TAU * float(i + 1) / 12.0) * radius
		_tri(st, at + Vector3.UP * 0.2, last, next, ink)
		last = next


func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ink: Color) -> void:
	st.set_color(ink)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)


func _stroke(img: Image, eye: Vector3, forward: Vector3, right: Vector3, up: Vector3, focus: float, a: Vector3, b: Vector3, width: float, ink: Color) -> void:
	var span: float = a.distance_to(b)
	var steps: int = maxi(8, ceili(span / 6.0))
	for i: int in steps + 1:
		var p: Vector3 = a.lerp(b, float(i) / float(steps))
		_blob(img, eye, forward, right, up, focus, p, width * 0.5, ink)


func _blob(img: Image, eye: Vector3, forward: Vector3, right: Vector3, up: Vector3, focus: float, at: Vector3, radius: float, ink: Color) -> void:
	var local: Vector3 = at - eye
	var depth: float = local.dot(forward)
	if depth < 2.0:
		return
	var px: float = float(img.get_width()) * 0.5 + local.dot(right) / depth * focus
	var py: float = float(img.get_height()) * 0.5 - local.dot(up) / depth * focus
	var pr: float = maxf(1.6, radius / depth * focus)
	var x0: int = clampi(int(floor(px - pr)), 0, img.get_width() - 1)
	var x1: int = clampi(int(ceil(px + pr)), 0, img.get_width() - 1)
	var y0: int = clampi(int(floor(py - pr)), 0, img.get_height() - 1)
	var y1: int = clampi(int(ceil(py + pr)), 0, img.get_height() - 1)
	var r2: float = pr * pr
	for y: int in range(y0, y1 + 1):
		for x: int in range(x0, x1 + 1):
			var dx: float = float(x) + 0.5 - px
			var dy: float = float(y) + 0.5 - py
			if dx * dx + dy * dy <= r2:
				img.set_pixel(x, y, ink)
