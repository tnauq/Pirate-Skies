extends "res://tools/testing/test_case.gd"

const SCENE := "res://game/look/play/samples.tscn"

func test_four_distinct_sets_of_three() -> void:
	check(ResourceLoader.exists(SCENE), "gallery exists")
	if not ResourceLoader.exists(SCENE):
		return
	var gallery: Node = (load(SCENE) as PackedScene).instantiate()
	add_child(gallery)
	var counts: Dictionary = {}
	var colors: Dictionary = {}
	for item: MeshInstance3D in gallery.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = item.mesh
		equal(mesh.get_surface_count(), 1, item.name)
		var mat: ShaderMaterial = mesh.surface_get_material(0) as ShaderMaterial
		check(mat != null and mat.shader != null, "toon material")
		counts[mat] = counts.get(mat, 0) + 1
		colors[mat.get_shader_parameter("base")] = true
		var faces: PackedVector3Array = mesh.get_faces()
		check(faces.size() > 0 and faces.size() < 1500, "%s budget" % item.name)
		var hit: CollisionShape3D = item.get_parent().get_node("Hit")
		var shape: ConcavePolygonShape3D = hit.shape
		equal(shape.get_faces(), faces, "same collision triangles")
		var normals: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
		for i: int in range(0, faces.size(), 3):
			var normal: Vector3 = (faces[i+2]-faces[i]).cross(faces[i+1]-faces[i]).normalized()
			for j: int in 3:
				check(normal.dot(normals[i+j]) > 0.999, "flat clockwise triangle")
	equal(colors.size(), 4, "four different palettes")
	equal(counts.size(), 4, "four sets")
	for n: int in counts.values():
		equal(n, 3, "three per set")
