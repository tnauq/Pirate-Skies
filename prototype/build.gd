class_name Build
# Mesh helpers: everything in the game is drawn from code, with colour stored per vertex.
static var toon: Shader = preload("res://toon.gdshader")

static func mat(sway := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = toon; m.set_shader_parameter("sway", sway); return m
static func begin() -> SurfaceTool:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(-1); return st
static func done(st: SurfaceTool, m: Material = null) -> ArrayMesh:
	st.generate_normals(); st.set_material(m if m else mat()); return st.commit()
static func quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	st.set_color(col)
	for p in [a, b, c, a, c, d]: st.add_vertex(p)
static func box(st: SurfaceTool, t: Transform3D, s: Vector3, col: Color) -> void:
	var h := s * 0.5; var p := []
	for i in 8: p.append(t * Vector3(h.x if i & 1 else -h.x, h.y if i & 2 else -h.y, h.z if i & 4 else -h.z))
	for f in [[0,1,3,2],[5,4,6,7],[4,0,2,6],[1,5,7,3],[2,3,7,6],[4,5,1,0]]:
		quad(st, p[f[0]], p[f[1]], p[f[2]], p[f[3]], col)
static func at(x: float, y: float, z: float) -> Transform3D: return Transform3D(Basis(), Vector3(x, y, z))
## Tapered tube along local Y from y=0 to y=len.
static func tube(st: SurfaceTool, t: Transform3D, r0: float, r1: float, length: float, n: int, col: Color) -> void:
	for i in n:
		var a := TAU * i / n; var b := TAU * (i + 1) / n
		var p0 := t * Vector3(cos(a) * r0, 0, sin(a) * r0); var p1 := t * Vector3(cos(b) * r0, 0, sin(b) * r0)
		var q0 := t * Vector3(cos(a) * r1, length, sin(a) * r1); var q1 := t * Vector3(cos(b) * r1, length, sin(b) * r1)
		quad(st, p0, q0, q1, p1, col)
		st.set_color(col)
		for v in [q0, t * Vector3(0, length, 0), q1, p0, p1, t.origin]: st.add_vertex(v)
static func rod(st: SurfaceTool, a: Vector3, b: Vector3, r: float, col: Color, n := 6) -> void:
	tube(st, Transform3D(Basis(Quaternion(Vector3.UP, (b - a).normalized())), a), r, r, a.distance_to(b), n, col)
static func blob(st: SurfaceTool, c: Vector3, r: Vector3, col: Color, rough := 0.0, n := 8, seed := 0) -> void:
	var rings := maxi(4, n / 2 + 1)
	var pt := func(i: int, j: int) -> Vector3:
		var v := PI * i / rings; var u := TAU * (j % n) / n
		var k := 1.0 + rough * (fposmod(sin(float(i * 37 + (j % n) * 91 + seed * 17)) * 4375.5, 1.0) - 0.5) if i > 0 and i < rings else 1.0
		return c + Vector3(sin(v) * cos(u) * r.x, cos(v) * r.y, sin(v) * sin(u) * r.z) * k
	for i in rings:
		for j in n:
			quad(st, pt.call(i, j), pt.call(i, j + 1), pt.call(i + 1, j + 1), pt.call(i + 1, j), col.darkened(0.12 * i / rings))
