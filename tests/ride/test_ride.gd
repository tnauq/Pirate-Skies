extends "res://tools/testing/test_case.gd"

func test_release_and_cut() -> void:
	for cut: bool in [false,true]:
		var ride := LineRider.new()
		var hook := BowHook.new()
		var anchor := HookTarget.new()
		anchor.hold = Vector3(0,12,-12)
		hook.fire(Vector3.ZERO,anchor)
		check(ride.clip(hook,Vector3.ZERO,Vector3.FORWARD*4),"clip on")
		for i: int in 60:
			ride.step(1.0/60)
		var momentum := ride.velocity
		check(momentum.length()>5,"gained swing speed")
		if cut:
			hook.cut()
		else:
			ride.release()
		check(not ride.attached(),"free")
		near(ride.velocity,momentum,.0001,"retains momentum")
		ride.step(1.0/60)
		near(ride.velocity,momentum+Vector3.DOWN*9.8/60,.001,"gravity only")

func test_timing() -> void:
	var places: Array[float] = []
	for tick: int in [45,100,155]:
		var ride := LineRider.new()
		var hook := BowHook.new()
		var anchor := HookTarget.new()
		anchor.hold = Vector3(0,12,-12)
		hook.fire(Vector3.ZERO,anchor)
		ride.clip(hook,Vector3.ZERO,Vector3.FORWARD*4)
		for i: int in 420:
			if i==tick:
				ride.release()
			ride.step(1.0/60)
			if not ride.attached() and ride.board(Transform3D(Basis.IDENTITY,Vector3.DOWN*10),Vector3.ZERO,1.0/60,Vector2(80,80)):
				break
		check(ride.landed,"made island")
		for z: float in places:
			check(absf(z-ride.feet.z)>=3,"release spacing %s versus %s"%[z,ride.feet.z])
		places.append(ride.feet.z)
	print("Landing Z ",places)

func test_moving_deck() -> void:
	var ride := LineRider.new()
	ride.feet = Vector3(-3.05,.01,0)
	ride.velocity = Vector3(0,-2,0)
	ride.step(1.0/60)
	check(ride.board(Transform3D.IDENTITY,Vector3.RIGHT*12,1.0/60),"land on crossing deck")
	near(ride.velocity,Vector3.RIGHT*12,.001,"carried along")

func test_boarding_course() -> void:
	var course := preload("res://game/ride/play/boarding.tscn").instantiate()
	add_child(course)
	for moving: bool in [true,false]:
		course.moving = moving
		course.reset()
		course.buttons[0].pressed.emit()
		for i: int in 215:
			if i==120:
				course.buttons[0 if moving else 1].pressed.emit()
			course._physics_process(1.0/60)
		check(course.rider.landed,"release or cut lands on selected target")
		near(course.eye.rotation.x,-.31,.001,"steady horizon")
		if moving:
			near(course.rider.feet,course.ship.transform*course.rider.local_feet,.001,"stays aboard")
