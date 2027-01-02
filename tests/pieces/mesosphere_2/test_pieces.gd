extends "res://tools/testing/test_case.gd"

const SCENE := "res://game/pieces/mesosphere_2/play/pieces.tscn"

func test_three_pieces_side_by_side() -> void:
	check(ResourceLoader.exists(SCENE), "play scene exists")
	if not ResourceLoader.exists(SCENE):
		return
	var tray: Node = (load(SCENE) as PackedScene).instantiate()
	add_child(tray)
	var pieces: Array[StaticBody3D] = []
	for child: Node in tray.get_children():
		if child is StaticBody3D:
			pieces.append(child)
	equal(pieces.size(), 3, "three pieces")
	for piece: StaticBody3D in pieces:
		var mesh_node: MeshInstance3D = piece.get_node("MeshInstance3D") as MeshInstance3D
		var mesh: Mesh = mesh_node.mesh
		equal(mesh.get_surface_count(), 1, piece.name + " one surface")
		var faces: PackedVector3Array = mesh.get_faces()
		check(faces.size() / 3 < 500, piece.name + " under 500 triangles")
		var hit: CollisionShape3D = piece.get_node("Hit") as CollisionShape3D
		var shape: ConcavePolygonShape3D = hit.shape as ConcavePolygonShape3D
		equal(shape.get_faces().size(), faces.size(), "collision matches")
		var visual_aabb: AABB = mesh.get_aabb()
		check(visual_aabb.size.length() > 0, "has size")
		check(piece.has_node("Hook"), piece.name + " has hook spot")

func test_seeds_vary_and_stable() -> void:
	var factory: GDScript = load("res://game/pieces/mesosphere_2/pieces.gd") as GDScript
	if factory == null:
		check(false, "no factory")
		return
	var rng := RandomNumberGenerator.new()
	var seen: Dictionary = {}
	for seed: int in [1, 2, 3, 4, 5]:
		rng.seed = seed
		var house: StaticBody3D = MesoPieces.house(rng)
		var stall: StaticBody3D = MesoPieces.stall(rng)
		var lamp: StaticBody3D = MesoPieces.lamp(rng)
		for p: StaticBody3D in [house, stall, lamp]:
			var mesh_node: MeshInstance3D = p.get_node("MeshInstance3D") as MeshInstance3D
			var mesh: Mesh = mesh_node.mesh
			var faces: PackedVector3Array = mesh.get_faces()
			check(faces.size() / 3 < 500, "seed %d under budget" % seed)
			equal(mesh.get_surface_count(), 1, "one material")
			check(p.has_node("Hook"), "hook")
		seen[str(seed)] = house.get_node("MeshInstance3D").mesh.get_faces()
	rng.seed = 3
	var again: StaticBody3D = MesoPieces.house(rng)
	equal(again.get_node("MeshInstance3D").mesh.get_faces(), seen["3"], "same seed same house")
	check(seen["1"] != seen["2"], "seeds differ")
