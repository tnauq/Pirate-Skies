extends "res://tools/testing/test_case.gd"

const WINDMILL := preload("res://game/pieces/mesosphere_4/windmill.gd")
const BELL := preload("res://game/pieces/mesosphere_4/bell_tower.gd")
const BRIDGE := preload("res://game/pieces/mesosphere_4/footbridge.gd")
const SCENE := "res://game/pieces/mesosphere_4/play/pieces.tscn"
const PALETTE := preload("res://game/look/mesosphere.tres")
const SEEDS: PackedInt32Array = [1, 2, 3, 4, 5]
const FIT_M: float = 0.2


func test_play_scene_puts_the_three_pieces_side_by_side() -> void:
	check(ResourceLoader.exists(SCENE), "play/pieces.tscn exists")
	if not ResourceLoader.exists(SCENE):
		return
	var tray: Node = (load(SCENE) as PackedScene).instantiate()
	add_child(tray)
	await ticks(1)
	var meshes: Array[Node] = tray.find_children("*", "MeshInstance3D", true, false)
	equal(meshes.size(), 3, "three pieces on the tray")
	if meshes.size() != 3:
		return
	var xs: Array[float] = []
	for item: Node in meshes:
		xs.append((item as Node3D).global_position.x)
	xs.sort()
	check(xs[1] - xs[0] > 1.0 and xs[2] - xs[1] > 1.0, "side by side, not stacked")


func test_each_piece_has_one_material_under_500_triangles_and_a_close_hit() -> void:
	for seed: int in SEEDS:
		_check_body(WINDMILL.new().build(seed), "windmill seed %d" % seed, true)
		_check_body(BELL.new().build(seed), "bell tower seed %d" % seed, true)
		_check_body(BRIDGE.new().build(seed), "footbridge seed %d" % seed, true)


func test_five_seeds_give_five_versions_and_the_same_seed_repeats() -> void:
	for maker: Script in [WINDMILL, BELL, BRIDGE]:
		var seen: Array[PackedVector3Array] = []
		for seed: int in SEEDS:
			var first: PackedVector3Array = _faces(maker.new().build(seed))
			var again: PackedVector3Array = _faces(maker.new().build(seed))
			equal(again, first, "%s seed %d repeats" % [maker.resource_path.get_file(), seed])
			for earlier: PackedVector3Array in seen:
				check(earlier != first, "%s seed %d is a new version" % [maker.resource_path.get_file(), seed])
			seen.append(first)
		equal(seen.size(), 5, "%s has five versions" % maker.resource_path.get_file())


func _check_body(body: StaticBody3D, label: String, solid: bool) -> void:
	add_child(body)
	var visuals: Array[Node] = body.find_children("*", "MeshInstance3D", true, false)
	check(visuals.size() == 1, "%s has one mesh" % label)
	if visuals.is_empty():
		return
	var mesh: Mesh = (visuals[0] as MeshInstance3D).mesh
	check(mesh != null, "%s mesh is built" % label)
	if mesh == null:
		return
	equal(mesh.get_surface_count(), 1, "%s one surface" % label)
	equal(mesh.surface_get_material(0), PALETTE, "%s mesosphere material" % label)
	var faces: PackedVector3Array = mesh.get_faces()
	check(faces.size() >= 3 and faces.size() < 1500, "%s under 500 triangles, got %d" % [label, faces.size() / 3])
	var hit: CollisionShape3D = body.find_child("Hit", true, false) as CollisionShape3D
	check(hit != null and hit.shape is ConcavePolygonShape3D, "%s has a Hit shape" % label)
	if hit != null and hit.shape is ConcavePolygonShape3D:
		_fits(faces, (hit.shape as ConcavePolygonShape3D).get_faces(), label)
	var hook: Node3D = body.find_child("Hook", true, false) as Node3D
	if solid:
		check(hook != null, "%s marks a hook hold" % label)
	if hook != null:
		check(_in_bounds(hook.position, faces), "%s hook sits on the mesh" % label)


func _fits(visual: PackedVector3Array, hit: PackedVector3Array, label: String) -> void:
	var box := _box(visual)
	for p: Vector3 in hit:
		check(box.grow(FIT_M).has_point(p), "%s collision stays within 20 cm" % label)


func _in_bounds(point: Vector3, faces: PackedVector3Array) -> bool:
	return _box(faces).grow(FIT_M).has_point(point)


func _box(points: PackedVector3Array) -> AABB:
	var box := AABB()
	if points.is_empty():
		return box
	box = AABB(points[0], Vector3.ZERO)
	for p: Vector3 in points:
		box = box.expand(p)
	return box


func _faces(body: StaticBody3D) -> PackedVector3Array:
	var visuals: Array[Node] = body.find_children("*", "MeshInstance3D", true, false)
	if visuals.is_empty() or (visuals[0] as MeshInstance3D).mesh == null:
		return PackedVector3Array()
	return (visuals[0] as MeshInstance3D).mesh.get_faces()
