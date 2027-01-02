extends "res://tools/testing/test_case.gd"

func test_fast_turn_and_release() -> void:
	var rope := BowHook.new()
	var rock := HookTarget.new()
	rock.hold = Vector3(50,0,0)
	var bow := Vector3.ZERO
	var speed := Vector3.BACK*12
	check(rope.fire(bow,rock),"rock in reach")
	for tick: int in 599:
		speed = rope.solve(bow,speed,1.0/60)
		bow += speed/60
		if speed.z <= 0:
			print("Quarter turn after %d ticks" % (tick+1))
			break
	check(speed.z <= 0 and speed.x > 11,"quarter turn under ten seconds")
	near(bow.distance_to(rock.hold),50,0.01,"no accumulating stretch")
	rope.release()
	equal(rope.solve(bow,speed,0.1),speed,"speed on release")

func test_ship_and_cut() -> void:
	var rope := BowHook.new()
	var rival := HookTarget.new()
	rival.hold = Vector3(30,0,0)
	rival.mass = 3
	rival.velocity = Vector3.RIGHT*4
	var hits: Array[HookTarget] = []
	rope.struck.connect(func(target: HookTarget) -> void: hits.append(target))
	check(rope.fire(Vector3.ZERO,rival,1),"hit ship")
	equal(hits.size(),1,"crew notification")
	var v := rope.solve(Vector3.ZERO,Vector3.ZERO,0.1)
	near(v.x,3,0.001,"light ship pulls harder")
	near(rival.velocity.x,3,0.001,"heavy ship reacts")
	rope.cut()
	equal(rope.solve(Vector3.ZERO,v,0.1),v,"cut keeps speed")

func test_range_and_slack() -> void:
	var rope := BowHook.new()
	var rock := HookTarget.new()
	rock.hold = Vector3(100,100,0)
	check(not rope.fire(Vector3.ZERO,rock),"diagonal out of reach")
	rock.hold = Vector3.RIGHT*80
	check(rope.fire(Vector3.ZERO,rock),"attached")
	equal(rope.solve(Vector3.RIGHT*10,Vector3.LEFT,0.1),Vector3.LEFT,"slack")

func test_course() -> void:
	var course := preload("res://game/hook/play/bow_swing.tscn").instantiate()
	add_child(course)
	course.set_physics_process(false)
	await get_tree().physics_frame
	var mount: Node = course.get("mount")
	var rope: BowHook = mount.get("rope")
	var ship: ShipState = course.get("ship")
	course.call("_fire")
	course.call("_physics_process",1.0/60)
	check(rope.target != null,"ray from bow hits spire")
	for tick: int in 598:
		course.call("_physics_process",1.0/60)
		if absf(ship.heading) >= PI/2:
			print("Live quarter turn %d ticks at %.2f m/s" % [tick+2,ship.speed])
			break
	check(absf(ship.heading)>=PI/2 and ship.speed>1,"flight course quarter turn")
	var velocity: Vector3 = mount.get("momentum")
	var before := ship.position
	course.call("_fire")
	course.call("_physics_process",1.0/60)
	check(((ship.position-before)*60-velocity).length()<0.01,"release keeps velocity")

func test_rival() -> void:
	var course := preload("res://game/hook/play/bow_swing.tscn").instantiate()
	add_child(course)
	course.set_physics_process(false)
	await get_tree().physics_frame
	var mount: Node = course.get("mount")
	var rival: Node3D = mount.get("rival")
	var notices: Array[Node3D] = []
	mount.connect("crew_alert", func(body: Node3D,_point: Vector3) -> void: notices.append(body))
	var camera: Camera3D = course.get_node("Sloop/Helm")
	var origin: Vector3 = course.get_node("Sloop").to_global(Vector3(0,1,-9.6))
	camera.global_basis = Basis.looking_at(rival.global_position-Vector3.UP-origin)
	course.call("_fire")
	course.call("_physics_process",1.0/60)
	equal(notices.size(),1,"crew receives actual ray hit")
	check(rival.get_meta("hooked",false),"rival hooked")
	mount.call("detach",true)
	check(not rival.get_meta("hooked",false),"crew freed")

func test_overstretch_recovery() -> void:
	var rope := BowHook.new()
	var rock := HookTarget.new()
	rock.hold = Vector3.RIGHT*10
	check(rope.fire(Vector3.ZERO,rock),"attached")
	var start := Vector3.LEFT*0.1
	var velocity := rope.solve(start,Vector3.RIGHT*0.5,0.1)
	near((start+velocity*0.1).distance_to(rock.hold),10,0.001,"do not count inward motion twice")
