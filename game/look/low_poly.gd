class_name LowPoly
extends RefCounted
## Add convex faces in clockwise order viewed from outside. One builder per static piece.
enum Ink { BASE, DARK, TRIM, LIGHT, GLOW }
var _mesh := SurfaceTool.new()

func _init() -> void:
	_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)

func face(corners: PackedVector3Array, ink: Ink = Ink.BASE) -> void:
	assert(corners.size() >= 3)
	for i: int in range(1, corners.size() - 1):
		var a := corners[0]
		var b := corners[i]
		var c := corners[i+1]
		var n := (c-a).cross(b-a).normalized()
		if n.is_zero_approx():
			continue
		_mesh.set_normal(n)
		_mesh.set_color(Color(ink / 4.0, 0, 0))
		for v: Vector3 in [a,b,c]:
			_mesh.add_vertex(v)

## Join equal length rings. Start each at +X and step toward +Z.
func band(bottom: PackedVector3Array, top: PackedVector3Array, ink: Ink) -> void:
	assert(bottom.size() == top.size())
	for i: int in top.size():
		face([bottom[i-1], bottom[i], top[i], top[i-1]], ink)

func build(material: Material) -> StaticBody3D:
	var body := StaticBody3D.new()
	var visual := MeshInstance3D.new()
	_mesh.set_material(material)
	visual.mesh = _mesh.commit()
	body.add_child(visual)
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(visual.mesh.get_faces())
	var hit := CollisionShape3D.new()
	hit.name = "Hit"
	hit.shape = shape
	body.add_child(hit)
	return body
