extends "res://tools/testing/test_case.gd"

func test_cover_and_combat() -> void:
	var guard := SailorBrain.new([Vector2.ZERO,Vector2(1,0)])
	var walls: Array[Rect2] = [Rect2(-4,-5,8,1)]
	for i: int in 180:
		guard.step(Vector2(0,-8),walls,1.0/60)
	check(not guard.alert,"no sight through stone")
	walls.clear()
	var shots := 0
	for i: int in 118:
		shots += int(guard.step(Vector2(0,-8),walls,1.0/60)=="pistol")
	check(guard.alert and shots>0,"detect and shoot within two seconds")
	var cuts := 0
	for i: int in 180:
		cuts += int(guard.step(guard.pos+Vector2.RIGHT,walls,1.0/60)=="cutlass")
	check(cuts>0,"switch to blade")
	for i: int in 480:
		guard.step(Vector2(90,90),walls,1.0/60)
	check(not guard.alert,"break pursuit")

func test_moving_deck() -> void:
	var guard := SailorBrain.new([Vector2.ZERO,Vector2(0,4)])
	guard.bounds = Rect2(-2.7,-6,5.4,12)
	for i: int in 3600:
		var deck := Transform3D(Basis(Vector3.UP,i*0.01),Vector3(i*0.2,40+i*0.02,20))
		guard.step(Vector2(10,4),[],1.0/60)
		var local := deck.affine_inverse()*guard.world(deck)
		if absf(local.x)>2.71 or absf(local.z)>6.01 or absf(local.y)>0.005:
			check(absf(local.y)<0.005 and absf(local.x)<=2.71 and absf(local.z)<=6.01,"left deck")
			return
	check(guard.pos.x>2,"chased to rail")

func test_three_in_scene() -> void:
	var arena := preload("res://game/fighters/play/fighters.tscn").instantiate()
	add_child(arena)
	equal(arena.get("squad").size(),3,"yard patrol")
	arena.set("deck",true)
	arena.call("_reset")
	for i: int in 180:
		arena.call("_physics_process",1.0/60)
	var frame: Node3D = arena.get("frame")
	for guard: Node3D in arena.get("squad"):
		check(guard.global_position.distance_to(guard.get("brain").world(frame.global_transform))<0.002,"no deck slide")
