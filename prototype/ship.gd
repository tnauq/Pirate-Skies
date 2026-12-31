class_name Ship
extends Node3D
# The solo sloop. -Z is forward. Tuning numbers sit together here.
const TOP_SPEED := 14.0; const CLIMB := 4.0; const BOOST := 6.0; const DROP := 25.0; const TURN := 0.32
const SPACE := 800.0  # above this, gravity starts to pull outward
var yaw := 0.0; var speed := 0.0; var vel := Vector3.ZERO
var wheel := 0.0; var planes := 0.0; var sail := 0.0      # what the crew has set
var fuel := 1.0; var heat := 0.0; var boosting := false; var power := true
var wind := Vector2(0.35, -0.94)                          # direction the wind blows toward (x, z)
var anchor = null; var rope := 0.0; var bump := 0.0
var body_mat := Build.mat(); var fin: Node3D; var tail: Node3D; var prop: Node3D; var wheel_n: Node3D; var lever: Node3D; var gun: Node3D; var sails: Array = []; var flame: MeshInstance3D
const STATIONS := {
	"wheel": [Vector3(0, 0, 5.4), Vector3(0, 0, 7.0), "Wheel"],
	"height": [Vector3(1.7, 0, 5.2), Vector3(1.5, 0, 6.3), "Height"],
	"sails": [Vector3(-1.9, 0, 0.6), Vector3(-1.1, 0, 1.5), "Sails"],
	"boiler": [Vector3(1.8, 0, 0.8), Vector3(1.0, 0, 1.9), "Boiler"],
	"hook": [Vector3(0, 0, -6.6), Vector3(0, 0, -5.4), "Hook"]}

static func half_width(z: float) -> float:
	return 2.9 * sqrt(clampf((z + 9.6) / 7.0, 0.0, 1.0)) if z < -2.6 else 2.9 - 0.5 * clampf((z - 3.0) / 6.0, 0.0, 1.0)
func forward() -> Vector3: return Vector3(-sin(yaw), 0, -cos(yaw))
func wind_factor() -> float:
	var f := forward(); return 0.72 + 0.28 * (f.x * wind.x + f.z * wind.y)

func _node(mesh: Mesh, pos: Vector3) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = mesh; m.position = pos; add_child(m); return m
func _ready() -> void:
	var st := Build.begin(); var wood := Color("9a6a3e"); var dark := Color("6b4528"); var brass := Color("d9a441"); var iron := Color("4b4f58")
	var sec := func(z: float) -> Array:
		var w := half_width(z); var d := 2.9 * clampf((z + 9.6) / 6.0, 0.15, 1.0)
		return [Vector3(-w * 1.04, 0.95, z), Vector3(-w, 0, z), Vector3(-w * 0.78, -d * 0.6, z), Vector3(0, -d, z), Vector3(w * 0.78, -d * 0.6, z), Vector3(w, 0, z), Vector3(w * 1.04, 0.95, z)]
	var n := 16
	for i in n:
		var a: Array = sec.call(-9.4 + 18.4 * i / n); var b: Array = sec.call(-9.4 + 18.4 * (i + 1) / n)
		for k in 6: Build.quad(st, a[k], a[k + 1], b[k + 1], b[k], [wood.lightened(0.08), wood, dark, dark, wood, wood.lightened(0.08)][k])
		Build.quad(st, a[1], a[5], b[5], b[1], Color("c79a63") if i % 2 else Color("bd9059"))
		for s in [0, 6]: Build.rod(st, a[s], b[s], 0.1, brass)
	var e: Array = sec.call(9.0)
	for k in range(1, 5): Build.quad(st, e[0], e[k], e[k + 1], e[6], dark)
	Build.rod(st, Vector3(0, 0.6, -9), Vector3(0, 1.8, -13), 0.16, dark)
	# Balloon, ribs and rigging
	var c := Vector3(0, 13.2, 0); var rad := Vector3(5.0, 4.6, 12.5); var cloth := Color("e8dcc0"); var red := Color("b8463a")
	var bp := func(i: int, j: int) -> Vector3:
		var v := PI * i / 14.0; var u := TAU * (j % 16) / 16.0
		return c + Vector3(sin(v) * cos(u) * rad.x, sin(v) * sin(u) * rad.y, -cos(v) * rad.z)
	for i in 14:
		for j in 16: Build.quad(st, bp.call(i, j), bp.call(i, j + 1), bp.call(i + 1, j + 1), bp.call(i + 1, j), red if i in [3, 4, 9, 10] else cloth)
	for i in [3, 5, 9, 11]:
		for j in 16: Build.rod(st, bp.call(i, j), bp.call(i, j + 1), 0.13, brass, 4)
	for z in [-6.0, -2.0, 3.0, 7.5]:
		for s: float in [-1.0, 1.0]: Build.rod(st, Vector3(s * half_width(z), 0.95, z), Vector3(s * 3.6, 10.4 + absf(z) * 0.1, z * 0.95), 0.05, Color("5b4a35"), 4)
	# Station furniture
	Build.box(st, Build.at(0, 0.4, 5.3), Vector3(0.35, 0.8, 0.3), dark)
	Build.box(st, Build.at(1.7, 0.4, 5.2), Vector3(0.5, 0.8, 0.5), iron)
	Build.tube(st, Build.at(-1.9, 0, 0.6), 0.4, 0.3, 1.0, 8, brass)
	Build.tube(st, Build.at(1.9, 0, 0.2), 0.75, 0.75, 1.7, 10, iron); Build.tube(st, Build.at(1.9, 1.7, 0.2), 0.3, 0.22, 2.2, 8, brass)
	Build.box(st, Build.at(1.9, 0.6, 1.0), Vector3(0.6, 0.5, 0.15), Color("ff9a3c"))
	Build.box(st, Build.at(0.9, 0.3, -0.6), Vector3(0.7, 0.6, 0.7), Color("2b2b30"))
	Build.tube(st, Build.at(0, 0, -6.6), 0.35, 0.25, 1.0, 8, iron)
	_node(Build.done(st, body_mat), Vector3.ZERO)
	# Moving parts
	st = Build.begin()
	for i in 8:
		var a := TAU * i / 8; var b := TAU * (i + 1) / 8
		Build.rod(st, Vector3(cos(a), sin(a), 0) * 0.55, Vector3(cos(b), sin(b), 0) * 0.55, 0.05, wood)
		Build.rod(st, Vector3.ZERO, Vector3(cos(a), sin(a), 0) * 0.75, 0.035, brass, 4)
	wheel_n = _node(Build.done(st), Vector3(0, 0.95, 5.55))
	st = Build.begin(); Build.rod(st, Vector3.ZERO, Vector3(0, 0.9, 0), 0.05, brass); Build.blob(st, Vector3(0, 0.95, 0), Vector3.ONE * 0.13, red); lever = _node(Build.done(st), Vector3(1.7, 0.8, 5.2))
	st = Build.begin(); Build.box(st, Build.at(0, 0, 1.4), Vector3(0.15, 4.2, 2.8), red); fin = _node(Build.done(st), Vector3(0, 0.6, 9.2))
	st = Build.begin()
	for s: float in [-1.0, 1.0]: Build.box(st, Build.at(s * 3.0, 0, 0.9), Vector3(3.6, 0.14, 1.9), red)
	tail = _node(Build.done(st), Vector3(0, 0.2, 8.6))
	st = Build.begin()
	for i in 4: Build.box(st, Transform3D(Basis(Vector3(0, 0, 1), TAU * i / 4), Vector3.ZERO) * Build.at(0, 0.9, 0), Vector3(0.45, 1.6, 0.08), brass)
	prop = _node(Build.done(st), Vector3(0, -1.4, 9.3))
	st = Build.begin(); Build.rod(st, Vector3(0, 0, 0.7), Vector3(0, 0, -1.3), 0.16, brass, 8); Build.tube(st, Transform3D(Basis(Vector3(1, 0, 0), -PI / 2), Vector3(0, 0, -1.3)), 0.28, 0.02, 0.6, 4, iron); gun = _node(Build.done(st), Vector3(0, 0.95, -6.6))
	for s: float in [-1.0, 1.0]:
		st = Build.begin()
		Build.rod(st, Vector3(0, 0, 0), Vector3(s * 7.0, 1.0, 0), 0.1, dark)
		_node(Build.done(st), Vector3(s * 2.9, 6.5, -1.5))
		st = Build.begin()
		for i in 6:
			var x0 := s * 7.0 * i / 6.0; var x1 := s * 7.0 * (i + 1) / 6.0; var b0 := -sin(PI * i / 6.0) * 0.9; var b1 := -sin(PI * (i + 1) / 6.0) * 0.9
			Build.quad(st, Vector3(x0, 0.14 * absf(x0), 0), Vector3(x1, 0.14 * absf(x1), 0), Vector3(x1, -5.0 + 0.45 * absf(x1), b1), Vector3(x0, -5.0 + 0.45 * absf(x0), b0), cloth if i % 2 else cloth.darkened(0.06))
		sails.append(_node(Build.done(st), Vector3(s * 2.9, 6.5, -1.5)))
	st = Build.begin(); Build.tube(st, Transform3D(), 0.6, 0.02, 3.2, 8, Color("ffb347")); flame = _node(Build.done(st), Vector3(0, 5.6, 0)); (flame.mesh.surface_get_material(0) as ShaderMaterial).set_shader_parameter("glow", Vector3(1, 0.45, 0.1)); flame.scale = Vector3.ONE * 0.4

func bow() -> Vector3: return to_global(Vector3(0, 1.2, -6.8))
func pull(h: float) -> float: return clampf((h - SPACE) * 0.03, 0.0, 30.0)

func fly(dt: float, islands: Array) -> void:
	var up := 0.0; var target := TOP_SPEED * sail * wind_factor()
	if position.y > SPACE: target *= 0.35                    # thin wind at the edge of space
	speed = move_toward(speed, target, dt * (1.2 if position.y < SPACE else 0.15))
	yaw -= wheel * TURN * dt * clampf(speed / 6.0, 0.15, 1.0)
	if power:
		up = planes * CLIMB * clampf(speed / 9.0, 0.0, 1.0)  # height rudders need forward speed
		if boosting and fuel > 0.0: fuel = maxf(0.0, fuel - dt / 30.0); up += BOOST
	elif position.y < SPACE:
		up = -DROP; heat = minf(1.0, heat + dt * 0.1)
		if heat >= 1.0: power = true                         # hull is as hot as it can take
	if power or position.y >= SPACE: heat = maxf(0.0, heat - dt * 0.05)
	vel.y = move_toward(vel.y, up + pull(position.y), dt * (14.0 if not power else 5.0))
	var f := forward(); vel.x = f.x * speed; vel.z = f.z * speed
	position += vel * dt; bump = maxf(0.0, bump - dt)
	if anchor != null: _swing(dt)
	for i: Island in islands: _collide(i)
	position.y = maxf(position.y, 9.0)
	_pose(dt)
func _swing(dt: float) -> void:
	var o: Vector3 = position - anchor
	if o.length() <= rope: return
	var n := o.normalized(); position = anchor + n * rope
	var v := vel - n * maxf(0.0, vel.dot(n)); vel.y = v.y
	var flat := Vector3(v.x, 0, v.z)
	if flat.length() > 0.5: yaw = lerp_angle(yaw, atan2(-flat.x, -flat.z), minf(1.0, dt * 3.0))
func _collide(i: Island) -> void:
	var l := position - i.position; var a := atan2(l.z, l.x); var d := Vector2(l.x, l.z).length(); var e := i.edge(a) + 4.0
	if d > e or l.y + 17.0 < i.under_at(d / e): return
	var top := i.height_at(l.x, l.z) + 3.2
	if l.y > top: return
	if top - l.y < 2.0: position.y += top - l.y; vel.y = maxf(vel.y, 0.0); return
	var push := minf(e - d, 1.0); position += Vector3(cos(a), 0, sin(a)) * push
	if speed > 3.0 and bump <= 0.0: bump = 1.0
	speed = move_toward(speed, 1.0, 0.4)
func _pose(dt: float) -> void:
	rotation = Vector3(0, yaw, 0)
	fin.rotation.y = -wheel * 0.6; tail.rotation.x = planes * 0.45; wheel_n.rotation.z = -wheel * 5.0; lever.rotation.x = -planes * 0.7
	prop.rotation.z += dt * speed * 1.5
	for s in sails: s.scale.y = 0.08 + 0.92 * sail
	flame.scale = Vector3.ONE * (1.4 + 0.2 * sin(Time.get_ticks_msec() * 0.03)) if boosting and fuel > 0 and power else Vector3.ONE * (0.45 if power else 0.01)
	body_mat.set_shader_parameter("glow", Vector3(1.0, 0.28, 0.05) * heat * 0.8)
