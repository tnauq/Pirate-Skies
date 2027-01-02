extends "res://tools/testing/test_case.gd"

func test_first_contact() -> void:
	var ship: Node3D = preload("res://game/sloop/sloop.tscn").instantiate()
	add_child(ship)
	var tip := ship.get_node_or_null("RamTip") as Marker3D
	check(tip!=null,"keel spike marker")
	if tip==null:
		return
	var basket := ship.get_node("Basket") as MeshInstance3D
	var bounds := basket.transform*basket.get_aabb()
	var blade := ship.get_node("RamBlade") as MeshInstance3D
	check(tip.position.y < bounds.position.y-2,"point clears basket base")
	check(blade.get_aabb().position.z > bounds.end.z,"spike aft of basket")
	near(blade.get_aabb().position.y,tip.position.y,0.005,"visual and contact point agree")
	for part: Node in ship.get_children():
		if part is MeshInstance3D and part!=blade:
			var box: AABB = part.transform*part.get_aabb()
			check(box.position.y>tip.position.y,"lowest point below "+part.name)
	await get_tree().physics_frame
	var space := ship.get_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.create(tip.position-Vector3.UP,tip.position+Vector3.UP,2)
	ray.collide_with_areas = true
	var hit := space.intersect_ray(ray)
	check(not hit.is_empty(),"spike registers on ship hit layer")
	if not hit.is_empty():
		near(hit.position.y,tip.position.y,0.05,"contact at visible point")

func test_descent() -> void:
	const Demo := preload("res://game/sloop/play/ram_drop.gd")
	var scene := preload("res://game/sloop/play/ram_drop.tscn").instantiate() as Demo
	scene.set_physics_process(false)
	add_child(scene)
	await get_tree().physics_frame
	var spike := scene.diver.spike
	check(spike.blade.mesh.surface_get_material(0)==spike.cool,"starts cold")
	for i: int in 500:
		scene._physics_process(1.0/60)
	check(scene.landed,"direct drop reaches lower hull")
	near(spike.tip.global_position.y,0.0,0.01,"tip stops on deck")
	var basket := scene.diver.get_node("Basket") as MeshInstance3D
	check((basket.global_transform*basket.get_aabb()).position.y>2.0,"basket clears lower deck")
	check(spike.blade.mesh.surface_get_material(0)==spike.hot,"glowing strike")
	equal(scene.below.breaches,3,"one downward hit")
	equal(scene.above.breaches,1,"one recoil breach")
	near(scene.below.pressure,60,0.001,"existing pressure rule")
	scene.reset()
	check(spike.blade.mesh.surface_get_material(0)==spike.cool,"reset cools point")
