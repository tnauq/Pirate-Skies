extends "res://tools/testing/test_case.gd"

func test_every_play_scene_stays_inside_the_budget() -> void:
	var play_scenes: PackedStringArray = _find_play_scenes()
	check(play_scenes.size() > 0, "found some play scenes")
	for path: String in play_scenes:
		var scene: PackedScene = load(path)
		if scene == null:
			check(false, "could load %s" % path)
			continue
		var root: Node = scene.instantiate()
		add_child(root)
		await ticks(2)
		var counts: Dictionary = Budget.count(root)
		check(Budget.within_limits(counts), "%s is inside limits: %s" % [path, counts])
		root.free()

func test_a_scene_that_breaks_each_limit_fails() -> void:
	# Too many triangles
	var bad: Node3D = Node3D.new()
	add_child(bad)
	var mesh_instance: MeshInstance3D = MeshInstance3D.new()
	var array_mesh: ArrayMesh = ArrayMesh.new()
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	var verts: PackedVector3Array = PackedVector3Array()
	for i: int in 60000:
		verts.append(Vector3(float(i), 0.0, 0.0))
		verts.append(Vector3(float(i), 1.0, 0.0))
		verts.append(Vector3(float(i), 0.0, 1.0))
	arrays[Mesh.ARRAY_VERTEX] = verts
	array_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh_instance.mesh = array_mesh
	bad.add_child(mesh_instance)
	var counts: Dictionary = Budget.count(bad)
	check(not Budget.within_limits(counts), "too many triangles fails: %s" % counts)
	bad.free()

	# Too many meshes
	bad = Node3D.new()
	add_child(bad)
	for i: int in 120:
		var mi: MeshInstance3D = MeshInstance3D.new()
		var m: ArrayMesh = ArrayMesh.new()
		var a: Array = []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.UP, Vector3.RIGHT])
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		mi.mesh = m
		bad.add_child(mi)
	counts = Budget.count(bad)
	check(not Budget.within_limits(counts), "too many meshes fails: %s" % counts)
	bad.free()

	# Too many materials
	bad = Node3D.new()
	add_child(bad)
	var mi2: MeshInstance3D = MeshInstance3D.new()
	var m2: ArrayMesh = ArrayMesh.new()
	for s: int in 15:
		var a2: Array = []
		a2.resize(Mesh.ARRAY_MAX)
		a2[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.UP, Vector3.RIGHT])
		var index: int = m2.get_surface_count()
		m2.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a2)
		m2.surface_set_material(index, StandardMaterial3D.new())
	mi2.mesh = m2
	bad.add_child(mi2)
	counts = Budget.count(bad)
	check(not Budget.within_limits(counts), "too many materials fails: %s" % counts)
	bad.free()

	# Too many lights
	bad = Node3D.new()
	add_child(bad)
	for i: int in 10:
		bad.add_child(OmniLight3D.new())
	counts = Budget.count(bad)
	check(not Budget.within_limits(counts), "too many lights fails: %s" % counts)
	bad.free()

	# Too many shadow casters
	bad = Node3D.new()
	add_child(bad)
	for i: int in 50:
		var mi3: MeshInstance3D = MeshInstance3D.new()
		var m3: ArrayMesh = ArrayMesh.new()
		var a3: Array = []
		a3.resize(Mesh.ARRAY_MAX)
		a3[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.UP, Vector3.RIGHT])
		m3.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a3)
		mi3.mesh = m3
		mi3.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		bad.add_child(mi3)
	counts = Budget.count(bad)
	check(not Budget.within_limits(counts), "too many shadow casters fails: %s" % counts)
	bad.free()

func _find_play_scenes() -> PackedStringArray:
	var found: PackedStringArray = []
	var game_dir: DirAccess = DirAccess.open("res://game")
	if game_dir == null:
		return found
	game_dir.list_dir_begin()
	var folder: String = game_dir.get_next()
	while folder != "":
		if game_dir.current_is_dir() and not folder.begins_with("."):
			var play_path: String = "res://game/%s/play/" % folder
			if DirAccess.dir_exists_absolute(play_path):
				var play_dir: DirAccess = DirAccess.open(play_path)
				if play_dir:
					play_dir.list_dir_begin()
					var file: String = play_dir.get_next()
					while file != "":
						if file.ends_with(".tscn"):
							found.append(play_path + file)
						file = play_dir.get_next()
		folder = game_dir.get_next()
	return found
