extends "res://tools/testing/test_case.gd"

func test_fin() -> void:
	var ship: Node3D = preload("res://game/sloop/sloop.tscn").instantiate()
	add_child(ship)
	for label: String in ["Fin","Ladder","Basket","Hatch","Lookout/Floor"]:
		check(ship.has_node(label),label+" present")
	for side: String in ["Port","Starboard"]:
		var a: MeshInstance3D = ship.get_node(side+"Traverse")
		var b: MeshInstance3D = ship.get_node(side+"Elevation")
		check(absf(a.basis.x.dot(b.basis.x))<0.001,"wheel axles perpendicular")
		check(a.position.distance_to(b.position)<0.60,"compact handwheels")
func blocks(ship: Node3D, eye: Vector3, target: Vector3) -> bool:
	for child: Node in ship.get_children():
		if child is MeshInstance3D and child.visible:
			var vertices: PackedVector3Array = child.global_transform*child.mesh.get_faces()
			for i: int in range(0,vertices.size(),3):
				if Geometry3D.segment_intersects_triangle(eye,target,vertices[i],vertices[i+1],vertices[i+2])!=null:
					return true
	return false

func test_lookout_route() -> void:
	const View := preload("res://game/sloop/play/lookout.gd")
	var demo := preload("res://game/sloop/play/lookout.tscn").instantiate() as View
	add_child(demo)
	check(not blocks(demo.ship,demo.camera.position,View.MARK),"clear sightline at the edge")
	demo.select_view("Ladder")
	demo._physics_process(View.CLIMB_SECONDS*0.5)
	check(demo.ship.get_node("Hatch").rotation.x>1.5,"lid open during climb")
	check(demo.camera.position.y < -3.4,"camera enters fin")
	demo._physics_process(View.CLIMB_SECONDS*0.5)
	check(demo.low and demo.camera.position.y < -10,"at lookout")
	var eye := demo.camera.position
	check(not blocks(demo.ship,eye,View.MARK),"same target visible from nest")
	check(not blocks(demo.ship,eye,eye+Vector3.DOWN*20),"vertical sightline through pane")
	demo.select_view("Ladder")
	demo._physics_process(View.CLIMB_SECONDS)
	check(not demo.low and demo.camera.position.y>1,"return to deck")
	check(is_zero_approx(demo.ship.get_node("Hatch").rotation.x),"lid closes")

func test_matched_outline() -> void:
	var ship: Node3D = preload("res://game/sloop/sloop.tscn").instantiate()
	add_child(ship)
	for label: String in ["Steps","Gallery","Catwalk","Lookout/Ramp1","Lookout/Landing-1"]:
		check(not ship.has_node(label),"removed "+label)
	var sail: AABB = ship.get_node("Sail").get_aabb()
	var fin: AABB = ship.get_node("Fin").get_aabb()
	near(sail.size.y,fin.size.y,0.2,"matching height")
	near(sail.size.z,fin.size.z,0.2,"matching root span")
	near(fin.size.y,10.2,0.15,"full-size lower fin")
	var basket := ship.get_node("Basket") as MeshInstance3D
	var floor_node := ship.get_node("Lookout/Floor") as CollisionShape3D
	near(basket.scale,Vector3.ONE,0.0001,"unscaled basket")
	near((floor_node.shape as CylinderShape3D).radius,1.58,0.0001,"original radius")
	near(floor_node.global_position.y+0.07,fin.position.y-2.64,0.1,"clearance below tip")
	await get_tree().physics_frame
	var space := ship.get_world_3d().direct_space_state
	for side: int in [-1,1]:
		for z: int in range(-6,7):
			var a := Vector3(3.65*side,0.5,z)
			check(space.intersect_ray(PhysicsRayQueryParameters3D.create(a,a+Vector3.DOWN*3,1)).is_empty(),"no residual catwalk collision")
