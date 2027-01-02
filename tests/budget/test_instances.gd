extends "res://tools/testing/test_case.gd"

func test_active_materials_include_whole_mesh_override_and_overlay() -> void:
	var model := MeshInstance3D.new()
	model.mesh = BoxMesh.new()
	model.material_override = StandardMaterial3D.new()
	model.material_overlay = StandardMaterial3D.new()
	add_child(model)
	equal(Budget.count(model).materials,2,"base override and additional overlay")
	model.mesh.surface_set_material(0,StandardMaterial3D.new())
	model.set_surface_override_material(0,StandardMaterial3D.new())
	equal(Budget.count(model).materials,2,"replaced surface materials do not draw")
	model.material_overlay = model.material_override
	equal(Budget.count(model).materials,1,"shared resource counted once")

func test_multimesh_counts_copies_and_single_batch() -> void:
	var batch := MultiMeshInstance3D.new()
	var instances := MultiMesh.new()
	instances.transform_format = MultiMesh.TRANSFORM_3D
	instances.mesh = BoxMesh.new()
	instances.instance_count = 5000
	batch.multimesh = instances
	batch.material_override = StandardMaterial3D.new()
	add_child(batch)
	var counts := Budget.count(batch)
	equal(counts.meshes,1,"one mesh batch")
	equal(counts.triangles,60000,"instance copies contribute triangles")
	equal(counts.shadow_casters,1,"one casting batch")
	equal(counts.materials,1,"shared material")
	check(not Budget.within_limits(counts),"a single heavy batch breaks the triangle budget")
	instances.visible_instance_count = 2
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	counts = Budget.count(batch)
	equal(counts.triangles,24,"only submitted instances")
	equal(counts.shadow_casters,0,"disabled shadows")
	check(Budget.within_limits(counts),"small batch passes")

func test_every_limit_independently() -> void:
	var values := {"triangles":Budget.LIMIT_TRIANGLES,"meshes":Budget.LIMIT_MESHES,
		"materials":Budget.LIMIT_MATERIALS,"lights":Budget.LIMIT_LIGHTS,
		"shadow_casters":Budget.LIMIT_SHADOW_CASTERS}
	check(Budget.within_limits(values),"inclusive boundaries")
	for key: String in values:
		var over := values.duplicate()
		over[key] += 1
		check(not Budget.within_limits(over),key+" alone fails")
