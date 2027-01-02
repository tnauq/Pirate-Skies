extends "res://tools/testing/test_case.gd"

func test_battery() -> void:
	var ship: Node3D = preload("res://game/sloop/sloop.tscn").instantiate()
	add_child(ship)
	var hands := Hands.new()
	equal(ship.find_children("*Barrel","MeshInstance3D",false,false).size(),2,"one gun per side")
	for label: String in ["Port","Starboard"]:
		var side := -1 if label=="Port" else 1
		var gun := ship.get_node_or_null(label+"Barrel") as MeshInstance3D
		check(gun != null,"hull cannon")
		if gun == null:
			continue
		check(gun.position.y < -2 and gun.position.x*side>2.4 and gun.position.z==0,"below walk amidships")
		for part: String in ["Periscope","Traverse","Elevation","Johnson","Cylinder"]:
			check(ship.has_node(label+part),part)
		var muzzle := gun.get_node("Muzzle") as Marker3D
		check(muzzle.global_position.y<gun.position.y,"downward rest")
		check(not gun.call("fire"),"empty gun")
		hands.take("plank")
		check(not gun.call("load_ball",hands) and hands.held=="plank","wrong cargo stays in hand")
		hands.put_down()
		hands.take("cannonball")
		check(gun.call("load_ball",hands) and hands.held=="","reload consumes one")
		hands.take("cannonball")
		check(not gun.call("load_ball",hands) and hands.held=="cannonball","no double load")
		hands.put_down()
		check(gun.call("fire") and not gun.call("fire"),"one pull per ball")
		for bearing: int in [30,90,150]:
			for pitch: int in [-85,10]:
				check(gun.call("aim",side*bearing,pitch),"legal pitch")
				near(-muzzle.global_basis.z.y,sin(deg_to_rad(pitch)),0.001,"elevation")
				check((muzzle.global_position.x*side>4.28 or muzzle.global_position.y < -2.2),"below or past walk")
		for bearing: int in [0,180]:
			check(not gun.call("aim",bearing,-45),"blind arcs")

func test_station_demo() -> void:
	const Demo := preload("res://game/sloop/play/gunnery.gd")
	var demo := preload("res://game/sloop/play/gunnery.tscn").instantiate() as Demo
	add_child(demo)
	var start := demo.stores.count("cannonball")
	var gun := demo.gun
	var left := gun.traverse.basis
	var right := gun.elevation.basis
	demo.buttons["Left"].pressed.emit()
	near(gun.bearing,85.0,0.001,"left changes azimuth")
	check(gun.traverse.basis!=left and gun.elevation.basis==right,"independent traverse wheel")
	demo.buttons["Right"].pressed.emit()
	demo.buttons["Up"].pressed.emit()
	near(gun.pitch,-50.0,0.001,"elevation up")
	check(gun.elevation.basis!=right,"elevation handwheel turns")
	demo.buttons["Down"].pressed.emit()
	demo.buttons["Take ball"].pressed.emit()
	demo.buttons["Load"].pressed.emit()
	check(gun.loaded and gun.round_mesh.visible,"round in cylinder")
	var lever := gun.johnson.basis
	demo.buttons["Side"].pressed.emit()
	check(not demo.gun.loaded and gun.loaded,"chambers independent")
	demo.buttons["Side"].pressed.emit()
	demo.buttons["Scope"].pressed.emit()
	near(demo.camera.global_basis.z,gun.muzzle.global_basis.z,0.001,"sight follows bore")
	demo.buttons["Fire"].pressed.emit()
	check(not gun.loaded and not gun.round_mesh.visible and gun.johnson.basis!=lever,"lever fires once")
	equal(demo.stores.count("cannonball"),start-1,"one shot uses one ball")
	equal(demo.balls.size(),1,"one projectile")
	for i: int in 60:
		demo._physics_process(1.0/60)
	equal(demo.hits,1,"round reaches practice target")
	equal(demo.balls.size(),0,"projectile retired")
