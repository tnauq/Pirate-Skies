class_name Island
extends StaticBody3D
# One floating island, always the same for a given seed.
var kind: String; var radius: float; var depth: float; var sd: int
var noise := FastNoiseLite.new(); var chest: Node3D
const PAL := {
	"cloud": [Color("8fc65a"), Color("b9d873"), Color("d9cfae"), Color("a9a08f")],
	"jungle": [Color("3f8f4a"), Color("5fae4e"), Color("7a6a4c"), Color("5d5648")],
	"lava": [Color("4a3b3f"), Color("5d474a"), Color("3a2f35"), Color("2c2429")]}

func setup(k: String, r: float, s: int) -> Island:
	kind = k; radius = r; sd = s; depth = r * (0.9 if k != "lava" else 1.1)
	noise.seed = s; noise.frequency = 0.018; noise.fractal_octaves = 3
	return self
func edge(a: float) -> float: return radius * (1.0 + 0.3 * noise.get_noise_2d(cos(a) * 60.0, sin(a) * 60.0))
func height_at(x: float, z: float) -> float:
	var e := edge(atan2(z, x)); var t := clampf(Vector2(x, z).length() / e, 0.0, 1.0)
	var hill := (noise.get_noise_2d(x + 300.0, z) + 0.25) * radius * (0.32 if kind == "jungle" else 0.18)
	return hill * smoothstep(1.0, 0.55, t) * (smoothstep(0.3, 0.6, t) if kind == "jungle" else smoothstep(0.05, 0.4, t)) - 2.5 * smoothstep(0.85, 1.0, t)
func under_at(t: float) -> float: return -2.5 - depth * pow(1.0 - clampf(t, 0.0, 1.0), 0.65)

func _ready() -> void:
	var st := Build.begin(); var c: Array = PAL[kind]; const N := 40; const R := 14
	var top := func(i: int, j: int) -> Vector3:
		var a := TAU * (j % N) / N; var d := edge(a) * i / R
		return Vector3(cos(a) * d, height_at(cos(a) * d, sin(a) * d) if i else height_at(0.01, 0), sin(a) * d)
	var bot := func(i: int, j: int) -> Vector3:
		var a := TAU * (j % N) / N; var t := float(i) / 6.0; var wob := 1.0 + 0.35 * noise.get_noise_3d(cos(a) * 70, i * 30.0, sin(a) * 70)
		return Vector3(cos(a) * edge(a) * t * (wob if i < 6 else 1.0), under_at(t) * (wob if i < 6 else 1.0), sin(a) * edge(a) * t)
	for j in N:
		for i in R:
			var p0: Vector3 = top.call(i, j); var p1: Vector3 = top.call(i, j + 1); var p2: Vector3 = top.call(i + 1, j + 1); var p3: Vector3 = top.call(i + 1, j)
			var nrm := (p2 - p0).cross(p3 - p1).normalized()
			var col: Color = c[2] if absf(nrm.y) < 0.72 or i == R - 1 else (c[0] as Color).lerp(c[1], clampf(noise.get_noise_2d(p0.x * 2, p0.z * 2) + 0.5, 0, 1))
			Build.quad(st, p0, p1, p2, p3, col)
		for i in 6: Build.quad(st, bot.call(i, j), bot.call(i, j + 1), bot.call(i + 1, j + 1), bot.call(i + 1, j), (c[3] as Color).lightened(0.06 * i))
	var rng := RandomNumberGenerator.new(); rng.seed = sd
	if kind == "jungle": _ruin(st)
	elif kind == "cloud" and radius > 60: _castle(st)
	elif kind == "lava":
		for n in 9:
			var a := rng.randf() * TAU; var d := rng.randf_range(0.3, 0.75) * radius
			Build.tube(st, Transform3D(Basis(Vector3(1, 0, 0), rng.randf_range(-0.3, 0.3)), Vector3(cos(a) * d, height_at(cos(a) * d, sin(a) * d) - 1, sin(a) * d)), rng.randf_range(2, 5), 0.2, rng.randf_range(9, 26), 6, c[2])
	var mesh := Build.done(st); var mi := MeshInstance3D.new(); mi.mesh = mesh; add_child(mi)
	var shape := mesh.create_trimesh_shape(); shape.backface_collision = true
	var cs := CollisionShape3D.new(); cs.shape = shape; add_child(cs)
	if kind != "lava": _plants(rng)
	if kind == "jungle": _waterfalls(rng)
	if kind == "cloud": _puffs(rng)
	_chest(rng)

func _ground(x: float, z: float) -> Vector3: return Vector3(x, height_at(x, z), z)
func _scatter(mesh: Mesh, n: int, rng: RandomNumberGenerator, lo: float, hi: float, s0: float, s1: float, shadow := true) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = n
	for i in n:
		var a := rng.randf() * TAU; var d := edge(a) * rng.randf_range(lo, hi); var s := rng.randf_range(s0, s1)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), _ground(cos(a) * d, sin(a) * d) - Vector3(0, 0.15, 0)))
	var m := MultiMeshInstance3D.new(); m.multimesh = mm; add_child(m)
	if not shadow: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.visibility_range_end = 140.0
func _plants(rng: RandomNumberGenerator) -> void:
	var jungle := kind == "jungle"; var st := Build.begin()
	if jungle:
		Build.tube(st, Transform3D(), 0.45, 0.25, 7.5, 6, Color("6d5337"))
		for i in 7:
			var a := TAU * i / 7.0; var o := Vector3(cos(a), 0, sin(a)); var s := Vector3(-sin(a), 0, cos(a))
			var p := Vector3(0, 7.4, 0); var q := p + o * 2.4 + Vector3(0, 0.9, 0); var e := p + o * 4.8 - Vector3(0, 1.1, 0)
			Build.quad(st, p - s * 0.2, q - s * 0.8, q + s * 0.8, p + s * 0.2, Color("4fa348")); Build.quad(st, q - s * 0.8, e, e, q + s * 0.8, Color("3d8a43"))
	else:
		Build.tube(st, Transform3D(), 0.35, 0.2, 3.0, 6, Color("7b5b3d"))
		Build.blob(st, Vector3(0, 4.2, 0), Vector3(2.2, 1.8, 2.2), Color("6fae4a"), 0.25, 8, 1)
		Build.blob(st, Vector3(1.0, 5.3, 0.4), Vector3(1.4, 1.2, 1.4), Color("8cc455"), 0.25, 7, 2)
	_scatter(Build.done(st, Build.mat(0.012)), int(radius * (0.9 if jungle else 0.35)), rng, 0.42, 0.88, 0.8, 1.6)
	var g := Build.begin()
	for i in 5:
		var a := TAU * i / 5.0; var o := Vector3(cos(a), 0, sin(a)) * 0.25; var s := Vector3(-sin(a), 0, cos(a)) * 0.07
		Build.quad(g, o - s, o * 1.9 + Vector3(0, 0.75, 0), o * 1.9 + Vector3(0, 0.75, 0), o + s, Color("a8d66a") if not jungle else Color("6cbf55"))
	_scatter(Build.done(g, Build.mat(0.12)), int(radius * 16), rng, 0.05, 0.92, 0.7, 1.5, false)
func _ruin(st: SurfaceTool) -> void:
	var y := height_at(0.01, 0) - 1.0; var s := Color("a79c7f")
	for i in 5: Build.box(st, Build.at(0, y + 2 + i * 4.0, 0), Vector3(26 - i * 5, 4, 26 - i * 5), s.darkened(0.07 * (i % 2)))
	for i in 40: Build.box(st, Build.at(0, y + 0.25 + i * 0.5, 15.2 - i * 0.33), Vector3(5, 0.5, 1.6), s.lightened(0.1))
	for x in [-9.0, 9.0]:
		Build.tube(st, Build.at(x, y, 19), 1.4, 1.1, 11.0 if x > 0 else 5.5, 8, s)
func _castle(st: SurfaceTool) -> void:
	var y := height_at(0.01, 0) - 2.0; var s := Color("e4dcc8"); var roof := Color("c4563f")
	Build.box(st, Build.at(0, y + 7, 0), Vector3(16, 14, 12), s)
	for p: Vector2 in [Vector2(-9, -7), Vector2(9, -7), Vector2(-9, 7), Vector2(9, 7)]:
		var h := 19.0 + p.x * 0.3 + p.y * 0.2
		Build.tube(st, Build.at(p.x, y, p.y), 3.0, 2.7, h, 10, s.darkened(0.05)); Build.tube(st, Build.at(p.x, y + h, p.y), 3.8, 0.05, 7, 10, roof)
	Build.box(st, Build.at(0, y + 4.2, 6.1), Vector3(4, 5, 0.4), Color("6d4a30"))
	Build.tube(st, Build.at(0, y + 14, 0), 3.4, 3.0, 12, 10, s); Build.tube(st, Build.at(0, y + 26, 0), 4.3, 0.05, 9, 10, roof)
func _waterfalls(rng: RandomNumberGenerator) -> void:
	var m := ShaderMaterial.new(); m.shader = preload("res://fall.gdshader")
	for i in 3:
		var a := rng.randf() * TAU; var e := edge(a); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var s := Vector3(-sin(a), 0, cos(a)) * rng.randf_range(2.5, 5.0); var o := Vector3(cos(a), 0, sin(a)); var prev := o * (e - 5) + Vector3(0, 0.2, 0)
		for k in 9:
			var t := (k + 1) / 9.0; var p := o * (e + 1.2 + 5.0 * sqrt(t)) + Vector3(0, -2.0 - 80.0 * t * t, 0)
			for q in [[prev - s, 0, k], [prev + s, 1, k], [p + s, 1, k + 1], [prev - s, 0, k], [p + s, 1, k + 1], [p - s, 0, k + 1]]:
				st.set_uv(Vector2(q[1], q[2] / 9.0)); st.add_vertex(q[0])
			prev = p
		st.set_material(m); var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
func _puffs(rng: RandomNumberGenerator) -> void:
	var st := Build.begin()
	for i in 22:
		var a := TAU * i / 22.0 + rng.randf() * 0.2; var e := edge(a) * rng.randf_range(0.8, 1.12); var r := rng.randf_range(0.14, 0.26) * radius
		Build.blob(st, Vector3(cos(a) * e, -7 - r * 0.7, sin(a) * e), Vector3(r * 1.4, r * 0.75, r * 1.4), Color("fbfaf5"), 0.12, 10, i)
	var mi := MeshInstance3D.new(); mi.mesh = Build.done(st); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
func _chest(rng: RandomNumberGenerator) -> void:
	var a := rng.randf() * TAU; var d := radius * 0.62; chest = Node3D.new(); chest.position = _ground(cos(a) * d, sin(a) * d)
	var st := Build.begin()
	Build.box(st, Build.at(0, 0.45, 0), Vector3(1.4, 0.8, 0.9), Color("8a5a30")); Build.box(st, Build.at(0, 0.98, 0), Vector3(1.46, 0.3, 0.96), Color("a56c39"))
	Build.box(st, Build.at(0, 0.8, 0.48), Vector3(0.3, 0.35, 0.1), Color("f2c14e"))
	var mi := MeshInstance3D.new(); mi.mesh = Build.done(st); chest.add_child(mi)
	# A soft light column makes loot visible from the air.
	var b := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.7; cy.bottom_radius = 0.7; cy.height = 60; cy.radial_segments = 8; b.mesh = cy; b.position.y = 30
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(1, 0.86, 0.45, 0.28); b.material_override = m
	b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; chest.add_child(b); add_child(chest)
