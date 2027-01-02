extends "res://tools/testing/test_case.gd"

func test_layout() -> void:
	var ship: Node3D = preload("res://game/sloop/sloop.tscn").instantiate()
	add_child(ship)
	check(not ship.has_node("RamSpine"),"no external spine")
	var fin: AABB = ship.get_node("Fin").get_aabb()
	var edge: AABB = ship.get_node("RamBlade").get_aabb()
	near(edge.end.y,fin.position.y,0.07,"blade grows from fin")
	var gear: AABB = ship.get_node("HookGear").get_aabb()
	near(gear.get_center().x,0.0,0.001,"centered grapple")
	check(gear.position.z < -9.0 and gear.end.z < -7,"grapple immediately behind stem")
	var mast := ship.get_node_or_null("NestMast") as MeshInstance3D
	check(mast!=null,"lookout mast")
	if mast:
		var bottom := mast.get_aabb().position.y
		near(mast.get_aabb().get_center().z,1,0.01,"center of basket")
		check(bottom < -16 and mast.get_aabb().end.y > -0.5,"continuous centerpost")
	var basket: AABB = ship.get_node("Basket").get_aabb()
	check(basket.size.y<1.5,"no suspension cables")

func test_continuous_taper() -> void:
	var ship: Node3D = preload("res://game/sloop/sloop.tscn").instantiate()
	add_child(ship)
	var blade := ship.get_node("RamBlade") as MeshInstance3D
	check(blade.get_aabb().size.z > 1.8,"broad root flows from the trailing edge")
	var colors: PackedColorArray = blade.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var red := false
	for c: Color in colors:
		if roundi(c.r*4)==LowPoly.Ink.TRIM:
			red = true
	check(red,"fin panel continues into the point")

func test_stern_boiler() -> void:
	var ship: Node3D = preload("res://game/sloop/sloop.tscn").instantiate()
	add_child(ship)
	var boiler: AABB = ship.get_node("BoilerGear").get_aabb()
	var helm: AABB = ship.get_node("WheelGear").get_aabb()
	near(boiler.get_center().x,0,0.04,"boiler on stern centerline")
	check(boiler.position.z > helm.end.z and boiler.end.z < 8,"behind helm and aboard")
	near(ship.get_node("Walk/Boiler").position.z,boiler.get_center().z,0.05,"collision follows boiler")
